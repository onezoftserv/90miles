extends GutTest
## la-candela-del-farallon (escape-routes "The cliff fire calls the fishing boat"; guardacostas-stealth
## "The guard sees the cliff fire"; content-data "The beacon condition", "The cliff fire's data"): the
## condition kind and the tuning, the cliff fire's keeper stood by hand in a started solo session over a
## small ground of cliff and rock cells and stepped by the test, the fishing boat's rules, the refusal
## an either-or rule reads, the content check's fixtures, the rocky key's ground and its hint.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const K := ConditionData.Kind
const T := DataEnums.Terrain
const PHASE := DataEnums.DayPhase
const FLAG: StringName = &"candela_farallon_vista"
const ROCK_CHAIN: StringName = &"rock_colony"
const QUARRY: StringName = &"cantera"
const TILE: float = 16.0
const STEP_S: float = 0.1
## The test ground: a strip of cliff tops (x 10 to 12) on a field of bare rock, 16 by 8 cells.
const SIZE := Vector2i(16, 8)
const CLIFF_CELL := Vector2i(11, 3)
const OTHER_CLIFF_CELL := Vector2i(11, 5)
const ROCK_CELL := Vector2i(3, 3)

var session: CoopSession
var me: PlayerBody
var ground: GridTerrain


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# Bare rock with a strip of cliff tops when `cliffs`, else bare rock only.
static func _ground(cliffs: bool = true) -> GridTerrain:
	var made := GridTerrain.new()
	made.fill_rect(Rect2i(Vector2i.ZERO, SIZE), T.ROCK)
	if cliffs:
		made.fill_rect(Rect2i(Vector2i(10, 0), Vector2i(3, SIZE.y)), T.CLIFF)
	return made


# A started solo session at night, the lone player's input and frames off, standing on ROCK_CELL.
func _session() -> CoopSession:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.climate.phase = PHASE.NIGHT
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	me.global_position = _at(ROCK_CELL)
	return session


# The keeper over `of_ground` in a fresh solo session, its frames off (the test steps it).
func _keeper(of_ground: GridTerrain = null) -> CandelaKeeper:
	_session()
	ground = of_ground if of_ground != null else _ground()
	var keeper := CandelaKeeper.furnish(session, ground)
	if keeper != null:
		keeper.set_physics_process(false)
	return keeper


static func _at(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


# A camp fire on `cell` of the session, lit, its own frames off (it burns as long as the test needs).
func _fire(cell: Vector2i) -> Node2D:
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = _at(cell)
	session.add_child(fire)
	fire.call(&"light")
	fire.set_physics_process(false)
	return fire


static func _condition(kind: ConditionData.Kind) -> ConditionData:
	var made := ConditionData.new()
	made.kind = kind
	return made


func _route() -> RouteData:
	return GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData


# The keeper stepped `seconds` in STEP_S ticks.
static func _step(keeper: CandelaKeeper, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		keeper.advance(STEP_S)


func test_the_beacon_kind_is_appended_and_the_old_kinds_keep_their_numbers() -> void:
	assert_eq(K.ALL_OF, 0)
	assert_eq(K.ANY_OF, 1)
	assert_eq(K.LIT_FIRE_NEARBY, 34)
	assert_eq(K.ITEM_IN_HAND, 39, "the last kind before this change keeps its number")
	assert_eq(K.BEACON_LIT, 40, "appended")
	assert_eq(K.CHAIN_VARIANT_IS, 41, "appended after it (la-luz-de-caridad)")
	assert_eq(K.POWER_NEARBY, 42, "and after that (las-rarezas)")
	assert_eq(K.LANDED_WITH, 43, "and after that (en-la-cosa)")
	assert_eq(K.TALKED_TO, 44, "and after that (lo-que-acaba-de-pasar)")
	assert_eq(K.size(), 45)


func test_the_tuning_makes_the_cliff_tops_beacons_and_counts_twenty_seconds_of_night() -> void:
	var tuning := CandelaTuning.standard()
	assert_eq(tuning.beacon_terrains, [T.CLIFF] as Array[DataEnums.Terrain])
	assert_eq(tuning.seen_phases, [PHASE.NIGHT] as Array[DataEnums.DayPhase])
	assert_almost_eq(tuning.seen_after_s, 20.0, 0.001, "twenty seconds: 40 minutes of the night")
	assert_eq(tuning.seen_flag, FLAG)
	assert_true(tuning.is_beacon_ground(T.CLIFF))
	for other: DataEnums.Terrain in [T.ROCK, T.BEACH, T.SHINGLE, T.SCRUB]:
		assert_false(tuning.is_beacon_ground(other), "%s is no beacon ground" % T.keys()[other])
	assert_true(tuning.counts_in(PHASE.NIGHT))
	for other: DataEnums.DayPhase in [PHASE.DAWN, PHASE.DAY, PHASE.DUSK]:
		assert_false(tuning.counts_in(other), "%s does not count" % PHASE.keys()[other])


func test_its_flag_has_a_line_and_radios_the_cutter() -> void:
	var words := HudText.load_default()
	assert_true(words.flag_line(FLAG, "es").begins_with("Esa candela en el farallón se ve desde Cayo Hueso."))
	assert_true(words.flag_line(FLAG, "en").begins_with("That fire on the cliff can be seen from Key West."))
	var cutter := CutterTuning.standard()
	assert_true(cutter.radio_flags.has(FLAG), "the guard's notice radios the cutter")
	assert_true(cutter.radio_flags.has(&"lancha_seis_aviso"), "beside the dawn patrol's report")
	var record := RunRecord.new()
	record.set_flag(FLAG)
	assert_true(cutter.radioed(record))
	var plan := CrossingPlan.create(60.0)
	var radioed := CutterPass.applied(plan, 1, CrossingTuning.standard(), cutter, cutter.radioed(record))
	assert_not_null(CutterPass.beat_of(radioed), "the next crossing meets the cutter whatever act it closes")
	cutter.spend_radio(record)
	assert_false(record.has_flag(FLAG), "and that launch spends it")


func test_a_fire_on_a_cliff_cell_is_a_beacon_and_one_on_rock_or_put_out_is_not() -> void:
	var keeper := _keeper()
	assert_not_null(keeper, "a ground with cliffs stands the keeper")
	if keeper == null:
		return
	assert_same(CandelaKeeper.of(session), keeper)
	assert_eq(keeper.name, String(CandelaKeeper.NAME))
	var beacon := _condition(K.BEACON_LIT)
	assert_false(keeper.beacon_lit(), "no fire yet")
	assert_false(ConditionCheck.holds(beacon, me))
	var on_rock := _fire(ROCK_CELL)
	assert_false(keeper.beacon_lit(), "a fire on bare rock is no beacon")
	assert_false(CandelaKeeper.lit_on(session))
	var on_cliff := _fire(CLIFF_CELL)
	assert_true(keeper.beacon_lit(), "a lit fire on a cliff top is a beacon")
	assert_eq(keeper.beacons(), [on_cliff] as Array[Node2D], "only the cliff's")
	assert_true(CandelaKeeper.lit_on(session))
	assert_true(ConditionCheck.holds(beacon, me), "the condition holds wherever the player stands")
	var negated := _condition(K.BEACON_LIT)
	negated.negate = true
	assert_false(ConditionCheck.holds(negated, me))
	on_cliff.call(&"put_out")
	await wait_process_frames(1)
	assert_false(keeper.beacon_lit(), "put out, no beacon")
	assert_false(ConditionCheck.holds(beacon, me))
	assert_true(is_instance_valid(on_rock) and on_rock.get(&"lit"), "the rock's fire still burns")


func test_an_island_without_cliffs_stands_no_keeper_and_reads_no_beacon() -> void:
	var keeper := _keeper(_ground(false))
	assert_null(keeper, "no beacon ground, no keeper")
	assert_null(CandelaKeeper.of(session))
	_fire(ROCK_CELL)
	assert_false(CandelaKeeper.lit_on(session))
	assert_false(CandelaKeeper.lit_on(null))
	assert_false(ConditionCheck.holds(_condition(K.BEACON_LIT), me), "no keeper reads false")
	assert_null(CandelaKeeper.furnish(null, _ground()), "no session, no keeper")
	assert_false(CandelaKeeper.has_beacon_ground(null, CandelaTuning.standard()))


func test_the_boat_takes_a_fire_beside_or_a_beacon_and_stops_for_sure_by_a_beacon() -> void:
	var route := _route()
	assert_not_null(route)
	if route == null:
		return
	assert_eq(route.requirements.size(), 2, "its hour and its signal")
	var signal_rule: ConditionData = route.requirements[1]
	assert_eq(signal_rule.kind, K.ANY_OF, "an either-or")
	assert_eq(signal_rule.children.size(), 2, "a set for the night and, since que-te-vean, one for noon")
	var flame := (signal_rule.children[0] as ConditionData).children[1] as ConditionData
	assert_eq(flame.kind, K.ANY_OF, "at night, a flame")
	var beside_rule := flame.children[0] as ConditionData
	var beacon_rule := flame.children[1] as ConditionData
	assert_eq(beside_rule.kind, K.LIT_FIRE_NEARBY, "a fire beside them first")
	assert_almost_eq(beside_rule.radius_tiles, 3.0, 0.001)
	assert_eq(beacon_rule.kind, K.BEACON_LIT, "or a beacon")
	assert_eq(route.sure_when.size(), 1)
	assert_eq(route.sure_when[0].kind, K.BEACON_LIT, "a beacon makes it stop for sure")
	assert_lt(route.success_chance, 1.0, "otherwise it may not stop")
	_keeper()
	assert_false(ConditionCheck.holds(signal_rule, me), "no fire, no beacon")
	assert_false(IslandRoutes.stops_for_sure(route, me))
	var beside := _fire(ROCK_CELL + Vector2i(1, 0))
	assert_true(ConditionCheck.holds(signal_rule, me), "a fire beside them")
	assert_false(IslandRoutes.stops_for_sure(route, me), "a plain fire leaves it to the hour's answer")
	beside.call(&"put_out")
	await wait_process_frames(1)
	_fire(CLIFF_CELL)
	assert_true(ConditionCheck.holds(signal_rule, me), "a beacon across the island")
	assert_true(IslandRoutes.stops_for_sure(route, me), "and it stops for sure")
	assert_false(IslandRoutes.stops_for_sure(route, null))
	assert_false(IslandRoutes.stops_for_sure(null, me))
	var plain := route.duplicate() as RouteData
	plain.sure_when = [] as Array[ConditionData]
	assert_false(IslandRoutes.stops_for_sure(plain, me), "a route with no sure rules never stops for sure")


func test_a_refused_signal_reads_the_fire_line_and_the_gulf_streams_navigator_is_unchanged() -> void:
	var route := _route()
	var words := HudText.load_default()
	var why: Dictionary = RouteRefusal.of_condition(route.requirements[1])
	assert_eq(why["key"], RouteRefusal.FIRE, "an either-or reads its first part")
	assert_eq(RouteRefusal.line(why["key"], why["ref"], why["amount"], words, "es"), "Sin candela al lado no te ven.")
	assert_eq(RouteRefusal.of_condition(route.requirements[0])["key"], RouteRefusal.HOUR, "its window still reads the hour")
	var stream := GameState.content.get_entry(&"routes", &"gulf_stream") as RouteData
	var navigator: ConditionData = null
	for rule: ConditionData in stream.requirements:
		if rule.kind == K.ANY_OF:
			navigator = rule
	assert_not_null(navigator, "the Gulf Stream's navigator rule")
	if navigator != null:
		assert_eq(RouteRefusal.of_condition(navigator)["key"], RouteRefusal.NOT_NOW, "its first part has no line: as before")
	var empty := _condition(K.ANY_OF)
	assert_eq(RouteRefusal.of_condition(empty)["key"], RouteRefusal.NOT_NOW)
	var negated := _condition(K.ANY_OF)
	negated.negate = true
	negated.children = [_condition(K.LIT_FIRE_NEARBY)] as Array[DataPart]
	assert_eq(RouteRefusal.of_condition(negated)["key"], RouteRefusal.NOT_NOW, "a negated either-or has no line")


func test_twenty_seconds_of_night_with_a_beacon_set_the_flag_once_a_stay() -> void:
	var keeper := _keeper()
	var seen: Array[int] = []
	keeper.seen.connect(func() -> void: seen.append(1))
	_fire(CLIFF_CELL)
	_step(keeper, 19.5)
	assert_false(session.run_record.has_flag(FLAG), "19.5 s: not yet")
	assert_false(keeper.seen_this_stay)
	_step(keeper, 0.5)
	assert_true(session.run_record.has_flag(FLAG), "20 s of night: the guard has seen it")
	assert_true(keeper.seen_this_stay)
	assert_eq(seen.size(), 1)
	assert_true(CutterTuning.standard().radioed(session.run_record), "the next launch meets the cutter")
	session.run_record.clear_flag(FLAG)
	_step(keeper, 30.0)
	assert_false(session.run_record.has_flag(FLAG), "once a stay")
	assert_eq(seen.size(), 1)


func test_day_and_dusk_do_not_count() -> void:
	var keeper := _keeper()
	_fire(CLIFF_CELL)
	for phase: DataEnums.DayPhase in [PHASE.DAWN, PHASE.DAY, PHASE.DUSK]:
		session.climate.phase = phase
		_step(keeper, 60.0)
		assert_almost_eq(keeper.counted_s, 0.0, 0.001, "%s does not count" % PHASE.keys()[phase])
	assert_false(session.run_record.has_flag(FLAG), "a beacon by day is not seen")
	session.climate.phase = PHASE.NIGHT
	_step(keeper, 5.0)
	assert_almost_eq(keeper.counted_s, 5.0, 0.01, "the night counts")


func test_a_beacon_put_out_keeps_its_seconds_and_two_beacons_count_once() -> void:
	var keeper := _keeper()
	var first := _fire(CLIFF_CELL)
	_fire(OTHER_CLIFF_CELL)
	_step(keeper, 10.0)
	assert_almost_eq(keeper.counted_s, 10.0, 0.01, "two beacons count once")
	first.call(&"put_out")
	await wait_process_frames(1)
	_step(keeper, 5.0)
	assert_almost_eq(keeper.counted_s, 15.0, 0.01, "one left burning")
	for fire: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		fire.call(&"put_out")
	await wait_process_frames(1)
	_step(keeper, 30.0)
	assert_almost_eq(keeper.counted_s, 15.0, 0.01, "none burning: the seconds kept")
	assert_false(session.run_record.has_flag(FLAG))
	_fire(CLIFF_CELL)
	_step(keeper, 5.0)
	assert_true(session.run_record.has_flag(FLAG), "15 s and then 5 s more of the same night")


func test_a_fire_on_the_rock_by_night_is_never_seen() -> void:
	var keeper := _keeper()
	_fire(ROCK_CELL)
	_step(keeper, 60.0)
	assert_almost_eq(keeper.counted_s, 0.0, 0.001)
	assert_false(session.run_record.has_flag(FLAG))


func test_the_content_check_asks_for_ground_seconds_phase_and_a_radio_flag_with_a_line() -> void:
	var hud := HudText.load_default()
	var cutter := CutterTuning.standard()
	assert_eq(ContentValidator.check_cliff_fire(CandelaTuning.standard(), cutter, hud), PackedStringArray(), "the shipped tuning is clean")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())
	assert_eq(ContentValidator.check_cliff_fire(null, cutter, hud).size(), 1, "a tuning that does not load")
	var cases: Array[Array] = [
		[&"beacon_terrains", [] as Array[DataEnums.Terrain], "no beacon ground"],
		[&"beacon_terrains", [T.DEEP] as Array[DataEnums.Terrain], "takes no fire"],
		[&"beacon_terrains", [T.MANGROVE] as Array[DataEnums.Terrain], "takes no fire"],
		[&"seen_after_s", 0.0, "seen_after_s must be positive"],
		[&"seen_phases", [] as Array[DataEnums.DayPhase], "no seen phase"],
		[&"seen_flag", &"", "seen_flag is empty"],
		[&"seen_flag", &"candela_sin_linea", "has no flag line"],
	]
	for each: Array in cases:
		var broken := CandelaTuning.standard().duplicate() as CandelaTuning
		broken.set(each[0], each[1])
		var errors := ContentValidator.check_cliff_fire(broken, cutter, hud)
		assert_eq(errors.size(), 1 if each[0] != &"seen_flag" or each[1] == &"" else 2, "%s: %s" % [each[0], errors])
		assert_string_contains(errors[0] if not errors.is_empty() else "", each[2])
	var deaf := cutter.duplicate() as CutterTuning
	deaf.radio_flags = [&"lancha_seis_aviso"] as Array[StringName]
	var errors := ContentValidator.check_cliff_fire(CandelaTuning.standard(), deaf, hud)
	assert_eq(errors.size(), 1)
	assert_string_contains(errors[0] if not errors.is_empty() else "", "not among the cutter's radio flags")


func test_the_rocky_key_holds_cliff_tops_in_both_its_looks_and_the_handmade_islands_none() -> void:
	var tuning := CandelaTuning.standard()
	var chain := GameState.content.get_entry(&"chains", ROCK_CHAIN) as ChainData
	for look: StringName in [&"", QUARRY]:
		ChainVariants.pin(ROCK_CHAIN, look)
		for run_seed: int in [1, 2]:
			var island: GeneratedIsland = IslandSource.reef_island(chain, 3, run_seed, GameState.content)
			assert_true(CandelaKeeper.has_beacon_ground(island.built.terrain, tuning), "seed %d look '%s': cliff tops" % [run_seed, look])
	ChainVariants.unpin_all()
	for id: StringName in [&"sandbar", &"coast_cay"]:
		var layout := GameState.content.get_entry(&"islands", id) as IslandLayoutData
		assert_false(CandelaKeeper.has_beacon_ground(IslandLayout.build(layout).terrain, tuning), "%s has no cliff" % id)


func test_the_rocky_keys_hint_names_the_cliff_fire_within_two_pages() -> void:
	var chain := GameState.content.get_entry(&"chains", ROCK_CHAIN) as ChainData
	var row: ChainRouteEntryData = null
	for each: ChainRouteEntryData in chain.routes:
		if each.route_id == &"fishing_boat":
			row = each
	assert_not_null(row, "the rocky key rolls the boat")
	if row == null:
		return
	assert_string_contains(row.hint_es, "farallón")
	assert_string_contains(row.hint_en, "cliff")
	for hint: String in [row.hint_es, row.hint_en]:
		assert_lte(RouteWords.pages_of(hint).size(), 2, "a hint takes at most two pages: %s" % hint)
