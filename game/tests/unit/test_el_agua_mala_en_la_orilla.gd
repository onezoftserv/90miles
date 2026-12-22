extends GutTest
## el-agua-mala-en-la-orilla (creatures-ai "Drift trap in the wind", "Drift trap on the sand"), with
## exactly 1 player, offline: the trade wind carries the man o' war to the lee, further from home than
## it wanders by itself; the tide leaves it on the sand, where it lies still and stings a bare foot but
## not tire sandals; and the next tide takes it off.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"aguaviva") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _brisa() -> WeatherData:
	return GameState.content.get_entry(&"weather", &"brisa") as WeatherData


# Dries (or floods) the ground under `creature` and round it, as the tide does.
func _tide(creature: Creature, kind: DataEnums.Terrain) -> void:
	var cell: Vector2i = CreatureNav.cell_of(creature.position)
	rig.world.terrain.fill_rect(Rect2i(cell - Vector2i(2, 2), Vector2i(5, 5)), kind)


func test_the_trade_wind_carries_it_to_the_lee() -> void:
	var wind: Vector2 = _brisa().unsteered_drift.normalized()
	assert_false(wind.is_zero_approx())
	var calm := rig.creature(&"aguaviva", Vector2i(8, 10))
	var home: Vector2 = calm.position
	rig.world.weather_override = _brisa()
	rig.run(12.0)
	assert_gt((calm.position - home).dot(wind), 2.0 * CreatureNav.TILE, "downwind")
	assert_true(rig.world.in_water(calm.position), "the wind alone never puts it ashore")


func test_it_goes_no_further_than_twice_its_leash() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(8, 10))
	rig.world.weather_override = _brisa()
	for step: int in 120:
		rig.run(0.5)
		assert_lt(jelly.position.distance_to(jelly.nest), (data.leash_tiles * DriftTrap.WIND_LEASH + 1.5) * CreatureNav.TILE)


func test_solo_left_on_the_sand_it_lies_still_and_stings_a_bare_foot() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(8, 10))
	_tide(jelly, DataEnums.Terrain.BEACH)
	var at: Vector2 = jelly.position
	rig.run(3.0)
	assert_eq(jelly.brain.state_name(), &"BEACHED")
	assert_eq(jelly.position, at)
	var body := rig.player(CreatureNav.cell_of(at))
	body.global_position = at
	var health: float = body.meters.health
	rig.run(0.2)
	assert_eq((jelly.brain as DriftTrap).stings, 1)
	assert_eq(body.meters.health, health - data.damage)
	assert_true(body.meters.has_status(DataEnums.Status.STUNG))
	rig.run(2.0)
	assert_eq((jelly.brain as DriftTrap).stings, 1, "time to step off")


func test_solo_tire_sandals_step_on_it() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(8, 10))
	_tide(jelly, DataEnums.Terrain.BEACH)
	var body := rig.player(Vector2i(2, 2))
	body.inventory.add(&"sandals", 1)
	for slot: InventorySlot in body.inventory.slots:
		if slot.item_id == &"sandals":
			slot.worn = true
	body.global_position = jelly.position
	rig.run(1.0)
	assert_eq((jelly.brain as DriftTrap).stings, 0)


func test_the_next_tide_takes_it_off() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(8, 10))
	_tide(jelly, DataEnums.Terrain.BEACH)
	rig.run(1.0)
	_tide(jelly, DataEnums.Terrain.SHALLOWS)
	var at: Vector2 = jelly.position
	rig.run(4.0)
	assert_eq(jelly.brain.state_name(), &"DRIFT")
	assert_ne(jelly.position, at)


func test_it_has_a_look_of_its_own_on_the_sand() -> void:
	assert_true(data.sprite_frames.has_animation(&"beached"))


func test_solo_the_falling_tide_leaves_it_where_it_lies() -> void:
	WeatherManager.stop()
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var island := (load("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
	add_child_autofree(island)
	session.terrain = island.terrain
	session.climate.time_of_day_s = 10.0
	island.furnish(session)
	var keeper := TideKeeper.of(session)
	var spawner := session.get_node(^"Creatures") as CreatureSpawner
	keeper.step()
	var jelly := Creature.make(data)
	jelly.position = CreatureNav.center_of(keeper.band[0])
	jelly.nest = jelly.position
	jelly.world = spawner.world
	session.entities.add_child(jelly)
	assert_true(spawner.creatures().has(jelly))
	var at: Vector2 = jelly.position
	session.climate.time_of_day_s = 100.0
	keeper.step()
	assert_eq(jelly.position, at, "not put back in the water")
	jelly.advance(0.1)
	assert_eq(jelly.brain.state_name(), &"BEACHED")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
