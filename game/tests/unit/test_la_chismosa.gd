extends GutTest
## la-chismosa, with exactly 1 player, offline (no hosting, no port, no second peer): the lamp, the
## torch and the bidón as data; a lamp in hand is lit at night and burns its fuel down to a dry
## lamp; the bidón fills it and soaks a torch; a lamp set down keeps its fuel and burns where it
## lies; a raft with the farol is a light; the night raid's crabs keep out of lamp light by data;
## the patrol makes out a player in lamp light from farther by data; and the night's darkness on
## the screen. The keeper is stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const NIGHT := DataEnums.DayPhase.NIGHT
const DAY := DataEnums.DayPhase.DAY
const TILE: float = 16.0
const STEP_S: float = 0.5

var session: CoopSession
var me: PlayerBody
var keeper: LightKeeper
var tuning: LightTuning = LightTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.phase_override = NIGHT


func after_each() -> void:
	NetManager.leave()


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _in_hand(item_id: StringName) -> int:
	me.inventory.add(item_id, 1)
	me.held_slot = _slot_of(item_id)
	return me.held_slot


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		keeper.step(STEP_S)


func _spots(source: LightSpot.Source) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == source:
			found.append(spot)
	return found


func _lamps_lying(item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


# --- data -------------------------------------------------------------------------------------

func test_the_lights_are_data() -> void:
	var lamp := tuning.kind_of(&"chismosa")
	var torch := tuning.kind_of(&"torch")
	assert_not_null(lamp)
	assert_not_null(torch)
	assert_null(tuning.kind_of(&"chismosa_seca"), "a dry lamp is no light")
	assert_null(tuning.kind_of(&"driftwood"))
	assert_gt(torch.light_radius_tiles, lamp.light_radius_tiles, "the torch is brighter")
	assert_gt(torch.seen_tiles, lamp.seen_tiles, "and shows from farther")
	assert_lt(torch.fuel_unit_s, lamp.fuel_unit_s, "and burns faster")
	assert_eq(tuning.lit_phases, [NIGHT] as Array[DataEnums.DayPhase])
	for id: StringName in [&"bidon", &"chismosa", &"chismosa_seca", &"torch"]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		assert_not_null(item, String(id))
		assert_false(item.name_es.is_empty() or item.name_en.is_empty() or item.description_es.is_empty() or item.description_en.is_empty(), "%s is named and described in both languages" % id)
		assert_not_null(item.sprite, "%s has an icon" % id)
	var drum := GameState.content.get_entry(&"items", &"bidon") as ItemData
	assert_true(drum.tags.has(DataEnums.ItemTag.FUEL))
	assert_eq(drum.durability, 4, "four fills")
	assert_eq((GameState.content.get_entry(&"items", &"chismosa") as ItemData).remainder_item_id, &"chismosa_seca")
	for id: StringName in [&"chismosa", &"torch", &"raft_farol"]:
		assert_not_null(GameState.content.get_entry(&"recipes", id) as RecipeData, "recipe %s" % id)
	assert_eq((GameState.content.get_entry(&"recipes", &"raft_farol") as RecipeData).output_kind, RecipeData.OutputKind.VESSEL_UPGRADE)
	var buried: Array[StringName] = []
	for row: BuriedLoot in BuriedCacheTable.standard().loot:
		buried.append(row.item_id)
	assert_true(buried.has(&"bidon") and buried.has(&"chismosa_seca"), "a buried cache may hold them")


# --- in hand ------------------------------------------------------------------------------------

func test_solo_a_lamp_in_hand_is_lit_at_night_and_not_by_day() -> void:
	_in_hand(&"chismosa")
	keeper.step(0.0)
	var lit := _spots(LightSpot.Source.CARRIED)
	assert_eq(lit.size(), 1, "one carried light")
	assert_eq(lit[0].carrier, me)
	assert_eq(lit[0].light_radius_tiles, tuning.kind_of(&"chismosa").light_radius_tiles)
	assert_true(LightSpot.carried_by(me))
	keeper.phase_override = DAY
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.CARRIED).size(), 0, "by day it is not lit")
	_run(200.0)
	assert_eq(me.inventory.slots[me.held_slot].uses_left, 6, "and burns nothing")


func test_solo_a_lamp_not_in_hand_or_in_the_water_is_not_lit() -> void:
	me.inventory.add(&"chismosa", 1)
	me.held_slot = -1
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.CARRIED).size(), 0, "in the bag")
	me.held_slot = _slot_of(&"chismosa")
	me.movement_state = MovementStep.Move.SWIM
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.CARRIED).size(), 0, "swimming")
	me.movement_state = MovementStep.Move.WALK
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.CARRIED).size(), 1)


func test_solo_the_lamp_burns_one_unit_at_a_time_and_ends_dry() -> void:
	var slot: int = _in_hand(&"chismosa")
	var unit: float = tuning.kind_of(&"chismosa").fuel_unit_s
	_run(unit - 1.0)
	assert_eq(me.inventory.slots[slot].uses_left, 6)
	_run(1.0)
	assert_eq(me.inventory.slots[slot].uses_left, 5, "one unit after %s s" % unit)
	_run(unit * 5.0)
	assert_eq(me.inventory.count_id(&"chismosa"), 0, "burnt dry")
	assert_eq(me.inventory.count_id(&"chismosa_seca"), 1, "the dry lamp is left")
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.CARRIED).size(), 0, "and gives no light")


func test_solo_a_squall_burns_fuel_faster() -> void:
	var slot: int = _in_hand(&"torch")
	var kind := tuning.kind_of(&"torch")
	session.climate.weather_id = &"squall"
	_run(kind.fuel_unit_s / kind.wet_burn_mult)
	assert_eq(me.inventory.slots[slot].uses_left, 3, "a unit in a third of the time")


# --- the bidón ----------------------------------------------------------------------------------

func test_solo_the_bidon_fills_a_dry_lamp_and_burns_down() -> void:
	me.inventory.add(&"bidon", 1)
	var drum: int = _slot_of(&"bidon")
	assert_eq(ItemUser.check(me, drum, 0), ItemUser.Reason.CONDITION, "nothing to fill")
	me.inventory.add(&"chismosa_seca", 1)
	assert_true(session.use_for(CoopSession.HOST_ID, drum, 0, 0))
	assert_eq(me.inventory.count_id(&"chismosa_seca"), 0)
	assert_eq(me.inventory.count_id(&"chismosa"), 1, "a full lamp")
	assert_eq(me.inventory.slots[_slot_of(&"chismosa")].uses_left, 6)
	assert_eq(me.inventory.slots[drum].uses_left, 3, "the drum has one fill less")
	for i: int in 3:
		me.inventory.remove_id(&"chismosa", 1)
		me.inventory.add(&"chismosa_seca", 1)
		assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"bidon"), 0, 0))
	assert_eq(me.inventory.count_id(&"bidon"), 0, "four fills and the drum is gone")


func test_solo_the_bidon_soaks_a_torch_with_no_bench() -> void:
	me.inventory.add(&"bidon", 1)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"cloth", 1)
	var drum: int = _slot_of(&"bidon")
	assert_eq(ItemUser.check(me, drum, 1), ItemUser.Reason.OK)
	assert_true(session.use_for(CoopSession.HOST_ID, drum, 1, 0))
	assert_eq(me.inventory.count_id(&"torch"), 1)
	assert_eq(me.inventory.count_id(&"driftwood") + me.inventory.count_id(&"cloth"), 0)


# --- set down -----------------------------------------------------------------------------------

func test_solo_a_lamp_set_down_keeps_its_fuel_burns_and_is_left_dry() -> void:
	var slot: int = _in_hand(&"chismosa")
	var unit: float = tuning.kind_of(&"chismosa").fuel_unit_s
	_run(unit * 2.0)
	assert_eq(me.inventory.slots[slot].uses_left, 4)
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "Poner")
	assert_eq(me.inventory.count_id(&"chismosa"), 0, "out of the hand")
	var lying := _lamps_lying(&"chismosa")
	assert_eq(lying.size(), 1)
	assert_eq(lying[0].position, me.position, "where the player stands")
	assert_eq(lying[0].uses_left, 4, "with the fuel it had")
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.CARRIED).size(), 0)
	assert_eq(_spots(LightSpot.Source.GROUND).size(), 1, "lit where it lies")
	_run(unit)
	assert_eq(lying[0].uses_left, 3, "it burns there")
	keeper.phase_override = DAY
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.GROUND).size(), 0, "not by day")
	keeper.phase_override = NIGHT
	_run(unit * 3.0)
	await wait_process_frames(2)
	assert_eq(_lamps_lying(&"chismosa").size(), 0, "burnt dry")
	assert_eq(_lamps_lying(&"chismosa_seca").size(), 1, "the dry lamp lies there")
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.GROUND).size(), 0)


func test_solo_a_lamp_picked_back_up_has_the_fuel_left() -> void:
	var slot: int = _in_hand(&"chismosa")
	_run(tuning.kind_of(&"chismosa").fuel_unit_s)
	session.use_for(CoopSession.HOST_ID, slot, 0, 0)
	var lying := _lamps_lying(&"chismosa")
	assert_eq(lying.size(), 1)
	if lying.is_empty():
		return
	lying[0].interactable.use(me)
	assert_eq(me.inventory.count_id(&"chismosa"), 1)
	assert_eq(me.inventory.slots[_slot_of(&"chismosa")].uses_left, 5)


func test_solo_a_lamp_is_not_set_down_in_the_water() -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = DataEnums.Terrain.SHALLOWS
	me.terrain = grid
	var slot: int = _in_hand(&"chismosa")
	session.use_for(CoopSession.HOST_ID, slot, 0, 0)
	assert_eq(me.inventory.count_id(&"chismosa"), 1, "still in hand")
	assert_eq(_lamps_lying(&"chismosa").size(), 0)


# --- the raft's lamp ------------------------------------------------------------------------------

func test_solo_a_beached_raft_with_the_farol_is_a_light_at_night() -> void:
	var script := GDScript.new()
	script.source_code = "extends Node2D\nvar fittings: Array[StringName] = [&\"raft_farol\"]\n"
	script.reload()
	var raft := Node2D.new()
	raft.set_script(script)
	raft.position = Vector2(200.0, 80.0)
	session.add_child(raft)
	raft.add_to_group(PlayerBody.STRUCTURE_GROUP)
	keeper.step(0.0)
	var lit := _spots(LightSpot.Source.RAFT)
	assert_eq(lit.size(), 1)
	assert_eq(lit[0].global_position, raft.global_position)
	assert_eq(lit[0].crab_radius_tiles, 0.0, "the raft is already out of the crabs' reach")
	raft.set(&"fittings", [] as Array[StringName])
	keeper.step(0.0)
	assert_eq(_spots(LightSpot.Source.RAFT).size(), 0, "no farol, no light")


# --- the raid -------------------------------------------------------------------------------------

func _lamp_at(rig: CreatureRig, cell: Vector2i, id: StringName = &"chismosa") -> LightSpot:
	var spot := LightSpot.new()
	spot.use_kind(tuning.kind_of(id))
	spot.position = CreatureRig.center(cell)
	rig.root.add_child(spot)
	return spot


func test_solo_the_raids_crabs_keep_out_of_lamp_light() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = NIGHT
	var body := rig.player(Vector2i(3, 18))
	body.inventory.add(&"coco", 2)
	var lamp := _lamp_at(rig, Vector2i(3, 18))
	var reach: float = lamp.crab_radius_tiles * TILE
	var crab := rig.creature(&"raid_crab", Vector2i(3, 5))
	(crab.brain as NightRaid).release()
	for step: int in 500:
		rig.run(CreatureRig.STEP_S)
		assert_gte(crab.position.distance_to(lamp.position), reach - 0.5, "outside the lamp's radius")
	assert_eq(body.meters.health, 100.0, "never bitten")
	assert_eq(body.inventory.count_id(&"coco"), 2, "never robbed")
	assert_true(rig.world.is_sheltered(body))


func test_solo_a_raider_caught_in_new_lamp_light_leaves_it_and_food_in_it_is_safe() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = NIGHT
	rig.pickup(&"coco", 1, Vector2i(2, 16))
	var crab := rig.creature(&"raid_crab", Vector2i(3, 15))
	(crab.brain as NightRaid).release()
	var lamp := _lamp_at(rig, Vector2i(3, 16), &"torch")
	rig.run(4.0)
	assert_gte(crab.position.distance_to(lamp.position), lamp.crab_radius_tiles * TILE - 0.5)
	assert_true(crab.carried.is_empty(), "the food in the light is not taken")


func test_solo_the_raid_ignores_lamps_when_its_data_says_so() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = NIGHT
	rig.world.threat = rig.world.threat.duplicate() as ThreatTuning
	rig.world.threat.lights_hold_raiders = false
	var body := rig.player(Vector2i(3, 18))
	_lamp_at(rig, Vector2i(3, 18))
	var crab := rig.creature(&"raid_crab", Vector2i(3, 8))
	(crab.brain as NightRaid).release()
	rig.run(30.0)
	assert_lt(body.meters.health, 100.0, "bitten in the lamp's light")
	assert_false(rig.world.is_sheltered(body))


# --- the patrol's light term ------------------------------------------------------------------------

func test_the_light_term_is_the_lamps_reach_times_the_patrols_factor_in_the_dark() -> void:
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var senses: Array[DataEnums.Sense] = []
	assert_eq(patrol.light_sight_factor, 1.0)
	assert_eq(patrol.soldier_light_sight_factor, 0.75)
	assert_eq(LightSight.reach_tiles(patrol, patrol.light_sight_factor, 11.0, NIGHT, senses), 11.0)
	assert_eq(LightSight.reach_tiles(patrol, patrol.soldier_light_sight_factor, 16.0, NIGHT, senses), 12.0)
	assert_eq(LightSight.reach_tiles(patrol, 1.0, 11.0, DAY, senses), LightSight.NO_REACH, "only in the dark")
	assert_eq(LightSight.reach_tiles(patrol, 1.0, 11.0, NIGHT, [DataEnums.Sense.SIGHT] as Array[DataEnums.Sense]), LightSight.NO_REACH, "fog blinds it")
	assert_eq(LightSight.reach_tiles(patrol, 0.0, 11.0, NIGHT, senses), LightSight.NO_REACH, "a patrol with no factor ignores lamps")
	assert_eq(LightSight.reach_tiles(patrol, 1.0, 0.0, NIGHT, senses), LightSight.NO_REACH, "no light, no term")
	assert_true(LightSight.boat_sees(patrol, Vector2.ZERO, Vector2(11.0 * TILE, 0.0), 11.0, NIGHT, senses))
	assert_false(LightSight.boat_sees(patrol, Vector2.ZERO, Vector2(11.5 * TILE, 0.0), 11.0, NIGHT, senses))
	assert_true(LightSight.soldier_sees(patrol, Vector2.ZERO, Vector2(8.0 * TILE, 0.0), 11.0, NIGHT, senses))
	assert_false(LightSight.soldier_sees(patrol, Vector2.ZERO, Vector2(8.5 * TILE, 0.0), 11.0, NIGHT, senses))


# A boat on its lap, a lone player out of its beam: unseen in the dark, spotted holding a lamp.
func test_solo_a_player_in_lamp_light_is_spotted_without_the_beam() -> void:
	var island := SmallIsland.make(SmallIsland.PLAIN)
	var world := CreatureWorld.new()
	world.terrain = island.terrain
	world.nav = CreatureNav.build(island.terrain, island.size)
	world.phase = NIGHT
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	var root := Node2D.new()
	add_child_autofree(root)
	world.pickups = root
	var watch := PatrolWatch.new()
	watch.world = world
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.world = world
	root.add_child(boat)
	watch.boats.append(boat)
	var brain := boat.brain as PatrolRoute
	var patrol := boat.data.patrol
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	assert_eq(boat.state_name(), &"LAP")
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	# 8 tiles from the boat, on the side its beam does not point.
	var away: Vector2 = -Vector2.from_angle(deg_to_rad(boat.beam))
	body.global_position = boat.position + away * 8.0 * TILE
	assert_false(brain.lights(body.global_position), "out of the beam")
	for i: int in 40:
		watch.step(0.1)
	assert_eq(body.spot_meter.value, 0.0, "in the dark, nobody sees them")
	assert_eq(boat.state_name(), &"LAP")
	var lamp := LightSpot.new()
	lamp.use_kind(tuning.kind_of(&"chismosa"))
	lamp.source = LightSpot.Source.CARRIED
	lamp.carrier = body
	lamp.position = body.global_position
	add_child_autofree(lamp)
	watch.step(1.0)
	assert_almost_eq(body.spot_meter.value, patrol.spot_fill_per_s, 0.001, "the meter fills in lamp light")
	body.stealth_state = MovementStep.Stealth.HIDDEN
	watch.step(0.5)
	assert_almost_eq(body.spot_meter.value, patrol.spot_fill_per_s * 1.5, 0.001, "nobody hides with a lit lamp in hand")
	watch.step(1.0)
	assert_true(brain.alerting(), "spotted by their own light")
	# Farther than the lamp shows, nothing.
	body.spot_meter.clear()
	body.global_position = boat.position + away * 12.0 * TILE
	lamp.position = body.global_position
	var before: float = body.spot_meter.value
	watch.step(1.0)
	assert_eq(body.spot_meter.value, before, "beyond the lamp's reach")


# --- darkness (drawing only) --------------------------------------------------------------------------

func test_the_dark_is_clear_in_a_light_and_comes_on_in_steps_at_its_edge() -> void:
	var lights: Array[Vector3] = [Vector3(0.0, 0.0, 64.0)]
	assert_eq(NightDarkness.shade_at(Vector2(10.0, 0.0), lights, 24.0, 3), 0.0, "clear well inside")
	assert_eq(NightDarkness.shade_at(Vector2(100.0, 0.0), lights, 24.0, 3), 1.0, "dark outside")
	var edge: float = NightDarkness.shade_at(Vector2(56.0, 0.0), lights, 24.0, 3)
	assert_almost_eq(edge, 2.0 / 3.0, 0.001, "a hard step at the edge")
	assert_eq(NightDarkness.shade_at(Vector2(100.0, 0.0), [] as Array[Vector3], 24.0, 3), 1.0)
	assert_eq(tuning.dark_phases, [NIGHT] as Array[DataEnums.DayPhase])
	assert_gt(tuning.darkness, 0.0)
	assert_lt(tuning.darkness, 1.0, "never pitch black")


func test_solo_the_clear_places_are_the_player_the_fires_and_the_lights() -> void:
	var dark := NightDarkness.make(session)
	add_child_autofree(dark)
	var alone := dark.world_lights(me)
	assert_eq(alone.size(), 1)
	assert_eq(alone[0], Vector3(me.global_position.x, me.global_position.y, tuning.night_sight_tiles * TILE))
	_in_hand(&"chismosa")
	keeper.step(0.0)
	var with_lamp := dark.world_lights(me)
	assert_eq(with_lamp.size(), 2)
	assert_eq(with_lamp[1].z, tuning.kind_of(&"chismosa").light_radius_tiles * TILE)
	assert_gt(with_lamp[1].z, alone[0].z, "the lamp shows more than bare eyes")
	# The host's rules never ask what a player sees: a pick-up in the dark is still taken.
	var far := session.spawn_pickup(&"coco", 1, me.position + Vector2(200.0, 0.0))
	far.interactable.use(me)
	assert_eq(me.inventory.count_id(&"coco"), 1)
