extends GutTest
## la-candela-del-farallon with exactly 1 player, offline (no hosting, no port, no second peer), through
## the game shell (escape-routes "The cliff fire calls the fishing boat"; guardacostas-stealth "The guard
## sees the cliff fire"). On a line of the sandbar, the rocky key and a reef, the rocky key drawn as its
## bird colony on a seed whose key rolls the fishing boat, the island's creatures off. From landing the
## sky's clock and the cliff fire's keeper are stepped by hand (the keeper's own ticks off, the sky
## stopped), and the boat's hourly answer is forced to a refusal. A beacon on the cliffs calls the boat
## with no fire beside the lone player and carries them on, unseen by the guard at 20:15; a fire on the
## rock is no beacon; a beacon put out leaves the boat to its hour; a beacon burned to 20:40 is seen,
## its line is read, and the raft launched next meets the cutter and spends the flag.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const NEXT: StringName = &"reef_traps"
const BOAT: StringName = &"fishing_boat"
const FLAG: StringName = &"candela_farallon_vista"
## Island 2 of the test's line is a rocky key that rolls the fishing boat on this seed.
const RUN_SEED: int = 2
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## Seconds since dawn (06:00, 30 s an hour): 19:50, 20:15 and 20:40.
const LIT_AT_S: float = 415.0
const HAIL_AT_S: float = 427.5
const SEEN_AT_S: float = 440.0
var settings_path: String = UserTmp.path("test_la_candela_del_farallon_solo_settings.cfg")
var refused: Array = []
var passed: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	refused.clear()
	passed.clear()


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the rocky key at 19:50 with the sky's clock stopped, the lone player's input off, the
# cliff fire's keeper's frames off and the boat's every answer a refusal. Null when the travel did not
# land there.
func _on_the_rock() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_null(CandelaKeeper.of(shell.session), "no cliff on the sandbar, no keeper")
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	var landed := func() -> bool:
		return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) \
			and shell.island.layout.id == StringName("%s_2" % CHAIN)
	await wait_until(landed, LAND_S)
	if not landed.call():
		return null
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.stop()
	WeatherManager.sky.start_at(LIT_AT_S)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var keeper := CandelaKeeper.of(shell.session)
	assert_not_null(keeper, "the rocky key stands the cliff fire's keeper")
	if keeper == null:
		return null
	keeper.set_physics_process(false)
	assert_true(shell.island.layout.route_ids.has(BOAT), "this seed's rocky key rolls the boat")
	if _boat(shell) == null:
		return null
	_refuse_every_hour(shell)
	shell.session.route_refused.connect(func(id: StringName, key: StringName, _ref: StringName, _amount: int) -> void: refused.append([id, key]))
	_routes(shell).carrier_passed.connect(func(id: StringName, peer: int) -> void: passed.append([id, peer]))
	return shell


func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node("Routes") as IslandRoutes


func _boat(shell: GameShell) -> RouteSighting:
	return _routes(shell).sightings.get(BOAT) as RouteSighting


# The offered boat as a copy whose carrier never stops on its own (the hour's answer a refusal).
func _refuse_every_hour(shell: GameShell) -> void:
	var routes := _routes(shell)
	for i: int in routes.offered.size():
		if routes.offered[i].id == BOAT:
			var copy := routes.offered[i].duplicate() as RouteData
			copy.success_chance = 0.0
			routes.offered[i] = copy


# The sky's clock and the keeper stepped together, in STEP_S ticks, until the clock reads `at_s`.
static func _step_to(keeper: CandelaKeeper, at_s: float) -> void:
	while WeatherManager.sky.clock.time_of_day_s < at_s - 0.0001:
		var step: float = minf(STEP_S, at_s - WeatherManager.sky.clock.time_of_day_s)
		WeatherManager.sky.advance(step)
		keeper.advance(step)


# The first cell in reading order of `kind` on the island's ground at least `tiles` from `away`, or
# (-1, -1).
static func _cell_of(shell: GameShell, kind: DataEnums.Terrain, away: Vector2, tiles: float) -> Vector2i:
	var built: IslandLayout = shell.island.built
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if shell.island.terrain.terrain_at(cell) == kind and IslandLayout.cell_center(cell).distance_to(away) >= tiles * TILE:
				return cell
	return Vector2i(-1, -1)


# A camp fire lit at `at` in the island's session, its own frames off.
static func _fire_at(shell: GameShell, at: Vector2) -> Node2D:
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = at
	shell.session.add_child(fire)
	fire.call(&"light")
	fire.set_physics_process(false)
	return fire


# A fire lit on a cell of `kind` at least 6 tiles from the boat, or null when the island has none.
func _fire_on(shell: GameShell, kind: DataEnums.Terrain) -> Node2D:
	var cell := _cell_of(shell, kind, _boat(shell).global_position, 6.0)
	assert_true(cell.x >= 0, "a %s cell away from the boat" % DataEnums.Terrain.keys()[kind])
	if cell.x < 0:
		return null
	return _fire_at(shell, IslandLayout.cell_center(cell))


# The lone player beside the boat in its hour, the boat seen.
func _at_the_boat(shell: GameShell) -> PlayerBody:
	var body := shell.session.body(1)
	var boat := _boat(shell)
	body.global_position = boat.global_position
	boat._process(0.0)
	assert_true(boat.shown() and boat.enabled, "the boat's lamp shows at 20:15")
	_routes(shell).discover_check()
	assert_true(_routes(shell).is_discovered(BOAT))
	return body


# The raft built on the island's site and launched; returns its crossing, or null.
func _launch(shell: GameShell) -> Crossing:
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "a raft built")
	if raft == null:
		return null
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


func test_solo_the_beacon_calls_the_boat_in_an_hour_that_would_refuse_and_the_guard_has_not_seen_it_yet() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := CandelaKeeper.of(shell.session)
	var beacon := _fire_on(shell, DataEnums.Terrain.CLIFF)
	if beacon == null:
		return
	assert_true(keeper.beacon_lit(), "lit on the cliff at 19:50")
	_step_to(keeper, HAIL_AT_S)
	assert_almost_eq(keeper.counted_s, HAIL_AT_S - DayClock.NIGHT_START_S, 0.15, "the dusk does not count; the night since 20:00 does")
	var body := _at_the_boat(shell)
	assert_false(ConditionCheck.holds(_condition(ConditionData.Kind.LIT_FIRE_NEARBY, 3.0), body), "no fire beside them")
	assert_eq(shell.travel.closes_act(), -1, "leaving the rocky key closes no act: no cutter of its own")
	_boat(shell).use(body)
	assert_eq(refused, [], "nothing refused")
	assert_eq(passed, [], "it did not go past")
	assert_true(_routes(shell).has_left(1), "aboard the fishing boat")
	assert_false(_routes(shell)._asked.has(BOAT), "a sure stop does not spend the hour's answer")
	assert_false(shell.session.run_record.has_flag(FLAG), "at 20:15 the guard has not seen it")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, BOAT)
	assert_null(CutterPass.beat_of(crossing.plan), "no cutter its act does not list")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_physics_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone player lands")
	assert_eq(shell.travel.history.current_id(), NEXT, "on the next island")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_a_fire_on_the_rock_is_no_beacon_and_a_beacon_put_out_leaves_the_boat_to_its_hour() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := CandelaKeeper.of(shell.session)
	var on_rock := _fire_on(shell, DataEnums.Terrain.ROCK)
	if on_rock == null:
		return
	_step_to(keeper, HAIL_AT_S)
	assert_false(keeper.beacon_lit(), "a fire on bare rock is no beacon")
	var body := _at_the_boat(shell)
	_boat(shell).use(body)
	assert_eq(refused, [[BOAT, RouteRefusal.FIRE]], "the signal rule refuses")
	assert_eq(shell.hud.notice.shown_text(), "Sin candela al lado no te ven.", "the row says why")
	assert_eq(passed, [], "not asked")
	assert_false(_routes(shell).has_left(1))
	var beacon := _fire_on(shell, DataEnums.Terrain.CLIFF)
	if beacon == null:
		return
	assert_true(keeper.beacon_lit())
	beacon.call(&"put_out")
	assert_false(keeper.beacon_lit(), "put out, no beacon")
	_fire_at(shell, body.global_position + Vector2(TILE, 0.0))
	refused.clear()
	_boat(shell).use(body)
	assert_eq(passed, [[BOAT, 1]], "with a fire beside them the hour answers, and it is a refusal")
	assert_eq(refused, [[BOAT, RouteRefusal.PASSED]])
	assert_eq(shell.hud.notice.shown_text(), "El barco siguió de largo.")
	assert_false(_routes(shell).has_left(1), "still on the island")


func test_solo_a_beacon_burned_into_the_night_is_seen_and_the_next_launch_meets_the_cutter() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := CandelaKeeper.of(shell.session)
	var lines: Array[StringName] = []
	shell.session.run_flag_set_live.connect(func(id: StringName) -> void: lines.append(id))
	if _fire_on(shell, DataEnums.Terrain.CLIFF) == null:
		return
	_step_to(keeper, SEEN_AT_S - 0.5)
	assert_false(shell.session.run_record.has_flag(FLAG), "19.5 s into the night: not yet")
	_step_to(keeper, SEEN_AT_S)
	assert_true(shell.session.run_record.has_flag(FLAG), "20:40: the guard has seen the cliff fire")
	assert_eq(lines, [FLAG] as Array[StringName])
	var words := HudText.load_default()
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(FLAG, "es"), "the lone player reads its line")
	assert_true(shell.hud.note_label.shown_text().begins_with("Esa candela en el farallón se ve desde Cayo Hueso"))
	_step_to(keeper, SEEN_AT_S + 60.0)
	assert_eq(lines.size(), 1, "once a stay")
	assert_eq(shell.travel.closes_act(), -1, "the rocky key closes no act: only the radio brings the cutter")
	var crossing := _launch(shell)
	assert_not_null(crossing, "the raft launched")
	if crossing == null:
		return
	assert_not_null(CutterPass.beat_of(crossing.plan), "the cutter is waiting on the crossing")
	assert_false(shell.session.run_record.has_flag(FLAG), "the launch spent the flag")


static func _condition(kind: ConditionData.Kind, radius_tiles: float = 0.0) -> ConditionData:
	var made := ConditionData.new()
	made.kind = kind
	made.radius_tiles = radius_tiles
	return made
