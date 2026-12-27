extends GutTest
## bengala, with exactly 1 player, offline (no hosting, no port, no second peer): the flare as data;
## where a throw lands (along the facing, on dry ground, worked out by the host); a thrown flare
## leaves the hand, burns its time and goes; a patrol boat in sight goes to look at it once, breaks
## its lock for it, and spots nobody while it burns; fog and a patrol with no eye for flares ignore
## it. The keeper and the boat are stepped by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FOG: WeatherData = preload("res://tests/fixtures/content/weather/fog_test.tres")
const NIGHT := DataEnums.DayPhase.NIGHT
const T := DataEnums.Terrain
const TILE: float = 16.0
const STEP_S: float = 0.1

var session: CoopSession
var me: PlayerBody
var keeper: LightKeeper
var grid: GridTerrain
var flare: ItemData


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
	# A beach 20 tiles wide and 10 deep on deep water; the player stands at (5, 5).
	grid = GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(0, 0, 20, 10), T.BEACH)
	session.terrain = grid
	me.terrain = grid
	me.position = Vector2(5.5, 5.5) * TILE
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	flare = GameState.content.get_entry(&"items", &"flare") as ItemData


func after_each() -> void:
	NetManager.leave()


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _decoys() -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(session):
		if spot.decoy:
			found.append(spot)
	return found


# --- data and the throw ---------------------------------------------------------------------------

func test_the_flare_is_data_thrown_once() -> void:
	assert_not_null(flare)
	assert_eq(flare.durability, 0, "one use")
	assert_eq(flare.throw_mode, ItemData.ThrowMode.CONSUMED)
	assert_eq(flare.uses.size(), 1)
	var use: ItemUseData = flare.uses[0]
	assert_eq(use.action, ItemUseData.UseAction.THROW)
	assert_true(use.spends_use)
	assert_eq(use.effects[0].kind, EffectData.Kind.DECOY)
	assert_gt(use.effects[0].radius_tiles, 0.0, "how far it flies is on the item")
	assert_gt(use.effects[0].duration_s, 0.0, "and how long it burns")
	assert_true(EffectApplier.INTERPRETED.has(EffectData.Kind.DECOY))
	assert_not_null(FlareTuning.standard().light)
	var buried: Array[StringName] = []
	for row: BuriedLoot in BuriedCacheTable.standard().loot:
		buried.append(row.item_id)
	assert_true(buried.has(&"flare"), "a buried cache may hold one")
	assert_gt((GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol.decoy_sight_tiles, 0.0)


func test_the_landing_is_the_farthest_dry_point_along_the_facing() -> void:
	var from := Vector2(5.5, 5.5) * TILE
	assert_eq(FlareThrow.landing(from, Vector2.RIGHT, 7.0, grid), from + Vector2(7.0 * TILE, 0.0), "the whole throw over dry ground")
	var near_edge := Vector2(17.5, 5.5) * TILE
	var short: Vector2 = FlareThrow.landing(near_edge, Vector2.RIGHT, 7.0, grid)
	assert_lt(short.x, 20.0 * TILE, "it lands on the last dry point, not in the sea")
	assert_gte(short.x, 19.5 * TILE)
	assert_eq(FlareThrow.landing(from, Vector2.ZERO, 7.0, grid), from, "no facing: at the feet")
	var at_shore := Vector2(19.5, 5.5) * TILE
	assert_almost_eq(FlareThrow.landing(at_shore, Vector2.RIGHT, 7.0, grid).x, 19.75 * TILE, 0.01, "only sea ahead: the last dry sample")
	var swimming := Vector2(25.5, 5.5) * TILE
	assert_eq(FlareThrow.landing(swimming, Vector2.RIGHT, 7.0, grid), FlareThrow.NO_SPOT, "thrown from the water into the water it is lost")
	assert_eq(FlareThrow.landing(swimming, Vector2.LEFT, 7.0, grid), swimming + Vector2(-7.0 * TILE, 0.0), "from the water onto the beach it lands")
	# A gap of water in the way does not stop it: it flies.
	grid.fill_rect(Rect2i(8, 0, 2, 10), T.SHALLOWS)
	assert_eq(FlareThrow.landing(from, Vector2.RIGHT, 7.0, grid), from + Vector2(7.0 * TILE, 0.0))


func test_solo_a_thrown_flare_leaves_the_hand_burns_and_goes() -> void:
	me.inventory.add(&"flare", 1)
	keeper.set_facing(me, Vector2.RIGHT)
	var effect: EffectData = flare.uses[0].effects[0]
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"flare"), 0, 0), "Tirar")
	assert_eq(me.inventory.count_id(&"flare"), 0, "one use")
	var burning := _decoys()
	assert_eq(burning.size(), 1)
	assert_eq(burning[0].global_position, me.global_position + Vector2(effect.radius_tiles * TILE, 0.0), "where the host says it lands")
	assert_eq(burning[0].source, LightSpot.Source.FLARE)
	assert_almost_eq(keeper.flares_left_s()[0], effect.duration_s, 0.001)
	for i: int in roundi((effect.duration_s - 1.0) / STEP_S):
		keeper.step(STEP_S)
	assert_eq(_decoys().size(), 1, "still burning")
	for i: int in 12:
		keeper.step(STEP_S)
	await wait_process_frames(2)
	assert_eq(_decoys().size(), 0, "burnt out")


func test_solo_the_host_faces_where_the_body_last_moved() -> void:
	assert_eq(keeper.facing_of(me), Vector2.DOWN, "before it ever moved")
	me.own_step = Vector2(-40.0, 0.0)
	keeper.step(0.0)
	me.own_step = Vector2.ZERO
	keeper.step(0.0)
	assert_eq(keeper.facing_of(me), Vector2.LEFT, "standing still keeps the facing")
	var spot: Vector2 = keeper.throw_flare(me, 3.0, 10.0)
	assert_eq(spot, me.position + Vector2(-3.0 * TILE, 0.0))


func test_solo_a_squall_burns_a_flare_out_fast_and_no_more_than_the_limit_burn() -> void:
	var limit: int = FlareTuning.standard().max_burning
	for i: int in limit:
		assert_ne(keeper.throw_flare(me, 2.0, 30.0), FlareThrow.NO_SPOT)
	assert_eq(keeper.throw_flare(me, 2.0, 30.0), FlareThrow.NO_SPOT, "one too many is refused")
	session.climate.weather_id = &"squall"
	for i: int in roundi(30.0 / FlareTuning.standard().wet_burn_mult / STEP_S) + 1:
		keeper.step(STEP_S)
	assert_eq(keeper.flares_left_s().size(), 0)


# --- the patrol ---------------------------------------------------------------------------------------

var world: CreatureWorld
var root: Node2D
var boat: Creature
var brain: PatrolRoute
var patrol: PatrolData
var watch: PatrolWatch


func _patrol_world() -> void:
	var island := SmallIsland.make(SmallIsland.PLAIN)
	world = CreatureWorld.new()
	world.terrain = island.terrain
	world.nav = CreatureNav.build(island.terrain, island.size)
	world.phase = NIGHT
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	root = Node2D.new()
	add_child_autofree(root)
	world.pickups = root
	watch = PatrolWatch.new()
	watch.world = world
	boat = Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.world = world
	root.add_child(boat)
	watch.boats.append(boat)
	brain = boat.brain as PatrolRoute
	patrol = boat.data.patrol
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)


func _flare_at(cell: Vector2) -> LightSpot:
	var spot := LightSpot.new()
	spot.source = LightSpot.Source.FLARE
	spot.use_kind(FlareTuning.standard().light)
	spot.decoy = true
	spot.position = (cell + Vector2(0.5, 0.5)) * TILE
	root.add_child(spot)
	return spot


func _body_at(cell: Vector2) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	body.global_position = (cell + Vector2(0.5, 0.5)) * TILE
	return body


func test_which_flare_a_boat_goes_for() -> void:
	_patrol_world()
	var senses: Array[DataEnums.Sense] = []
	var seen: Dictionary[int, bool] = {}
	var far := _flare_at(Vector2(19.0, 20.0))
	var at: Vector2 = boat.position
	assert_true(DecoyRules.sees(patrol, at, at + Vector2(patrol.decoy_sight_tiles * TILE, 0.0), senses))
	assert_false(DecoyRules.sees(patrol, at, at + Vector2((patrol.decoy_sight_tiles + 0.5) * TILE, 0.0), senses))
	assert_false(DecoyRules.sees(patrol, at, at, [DataEnums.Sense.SIGHT] as Array[DataEnums.Sense]), "fog hides it")
	var blind := patrol.duplicate() as PatrolData
	blind.decoy_sight_tiles = 0.0
	assert_false(DecoyRules.sees(blind, at, at, senses), "a patrol with no eye for flares")
	far.global_position = at + Vector2(6.0 * TILE, 0.0)
	var near := _flare_at(Vector2.ZERO)
	near.global_position = at + Vector2(3.0 * TILE, 0.0)
	var spots: Array[LightSpot] = [far, near]
	assert_eq(DecoyRules.pick(spots, patrol, at, senses, seen), near, "the nearest")
	seen[near.get_instance_id()] = true
	assert_eq(DecoyRules.pick(spots, patrol, at, senses, seen), far, "each flare once")
	assert_true(DecoyRules.holds(spots, seen))
	assert_false(DecoyRules.holds([far] as Array[LightSpot], seen), "the one it went for is out")


func test_solo_a_boat_on_its_lap_goes_to_look_at_the_flare() -> void:
	_patrol_world()
	watch_signals(boat)
	var spot := _flare_at(Vector2(19.0, 20.0))
	boat.advance(STEP_S)
	assert_true(brain.alerting(), "the flare stops the boat")
	assert_eq(boat.state_name(), &"ALERT_SEARCH", "no squad can land in this bare world: it searches there")
	assert_signal_emitted_with_parameters(boat, "patrol_alerted", [&"flare", spot.global_position])
	assert_true(brain.decoyed())
	var serial: int = boat.alert_serial
	for i: int in 20:
		boat.advance(STEP_S)
	assert_eq(boat.alert_serial, serial, "one alert for one flare")


func test_solo_a_boat_spots_nobody_while_its_flare_burns_and_does_again_after() -> void:
	_patrol_world()
	var body := _body_at(Vector2(19.0, 19.0))
	var spot := _flare_at(Vector2(20.0, 21.0))
	boat.advance(STEP_S)
	assert_eq(boat.state_name(), &"ALERT_SEARCH")
	brain.spot(body, &"sight")
	assert_eq(boat.state_name(), &"ALERT_SEARCH", "it looks at the flare, not at the player")
	assert_null(brain.locked)
	spot.remove_from_group(LightSpot.GROUP)
	spot.queue_free()
	assert_false(brain.decoyed(), "the flare is out")
	brain.spot(body, &"sight")
	assert_eq(boat.state_name(), &"ALERT_LOCK", "and the boat sees again")
	assert_eq(brain.locked, body)


# lo-que-dice-la-regla: "every spot is dropped" while the boat looks at a flare, the swimmer's too.
func test_solo_a_boat_does_not_see_who_swims_while_its_flare_burns() -> void:
	_patrol_world()
	var body := _body_at(Vector2.ZERO)
	var spot := _flare_at(Vector2(20.0, 21.0))
	boat.advance(STEP_S)
	assert_eq(boat.state_name(), &"ALERT_SEARCH", "the flare first")
	body.global_position = boat.position + Vector2(3.0 * TILE, 0.0)
	body.movement_state = MovementStep.Move.SWIM
	var serial: int = boat.alert_serial
	for i: int in 5:
		boat.advance(STEP_S)
	assert_eq(boat.alert_serial, serial, "no alert for a swimmer")
	assert_null(brain.locked)
	spot.remove_from_group(LightSpot.GROUP)
	spot.queue_free()
	body.global_position = boat.position + Vector2(3.0 * TILE, 0.0)
	boat.advance(STEP_S)
	assert_eq(boat.alert_serial, serial + 1, "the flare is out, and the swimmer is seen")
	assert_eq(brain.brought_by, &"water")


func test_solo_a_flare_breaks_a_lock() -> void:
	_patrol_world()
	var body := _body_at(Vector2(19.0, 19.0))
	brain.spot(body, &"sight")
	assert_eq(boat.state_name(), &"ALERT_LOCK")
	var spot := _flare_at(Vector2(20.0, 21.0))
	boat.advance(STEP_S)
	assert_null(brain.locked, "the light leaves the player")
	assert_eq(boat.state_name(), &"ALERT_SEARCH")
	assert_true(brain.decoyed())
	assert_true(is_instance_valid(spot))


func test_solo_fog_and_a_boat_out_of_sight_ignore_a_flare() -> void:
	_patrol_world()
	world.weather_override = FOG
	_flare_at(Vector2(19.0, 20.0))
	for i: int in 10:
		boat.advance(STEP_S)
	assert_eq(boat.state_name(), &"LAP", "fog hides the flare")
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	brain.set_clock(0.0)
	boat.advance(0.0)
	assert_eq(boat.state_name(), &"HORIZON")
	for i: int in 10:
		boat.advance(STEP_S)
	assert_eq(boat.state_name(), &"HORIZON", "a boat not yet in sight is not drawn")
