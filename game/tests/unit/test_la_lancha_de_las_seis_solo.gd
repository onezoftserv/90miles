extends GutTest
## la-lancha-de-las-seis with exactly 1 player, offline (no hosting, no port, no second peer), through
## the game shell (guardacostas-stealth "The six o'clock launch", "A boat that passes by loops with the
## day"; crossing "The radio brings the cutter"). On a journey whose second stop is the lighthouse key,
## the lone player lands at night with the island's creatures on, and the six o'clock launch is there,
## away. From landing the sky's clock and the launch are stepped by hand (the launch's own ticks off, the
## sky stopped, the island's weather pinned calm), so a pass takes no time and nothing else on the island
## moves meanwhile. The pass at dawn, a player seen on the beach and the line they read, nothing under
## the keeper's roof, no launch seen at 14:00, and the raft launched after a report meeting the cutter.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FARO := preload("res://tests/unit/test_el_faro_solo.gd")
const CHAIN: StringName = &"lighthouse_caridad"
const LANCHA: StringName = &"lancha_de_las_seis"
const FLAG: StringName = &"lancha_seis_aviso"
const HOUSE: StringName = &"keepers_house"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
const PHASE := DataEnums.DayPhase
var settings_path: String = UserTmp.path("test_la_lancha_de_las_seis_solo_settings.cfg")


func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(FARO._faro_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the sandbar, the island's creatures on.
func _solo_shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	return shell


# The lone player on the lighthouse key at night with its launch, which is stepped by hand from here;
# null when the travel did not land there.
func _on_the_lighthouse() -> GameShell:
	var shell := _solo_shell()
	assert_eq(shell.travel.next_id(), CHAIN)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	shell.travel.travel(shell.travel.next_id())
	var landed := func() -> bool:
		return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) \
			and shell.island.layout.id == StringName("%s_2" % CHAIN) and _spawner(shell) != null and _lancha(shell) != null
	await wait_until(landed, LAND_S)
	if not landed.call():
		return null
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	_lancha(shell).set_physics_process(false)
	_spawner(shell).world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	return shell


func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


func _lancha(shell: GameShell) -> Creature:
	var spawner := _spawner(shell)
	if spawner == null:
		return null
	var found := spawner.creatures(LANCHA)
	return found[0] if found.size() == 1 else null


# The sky's clock run on to `at_s` (the next time it reads that), the launch settled there.
func _clock_to(shell: GameShell, at_s: float) -> void:
	var now: float = WeatherManager.sky.clock.time_of_day_s
	WeatherManager.sky.clock.advance(fposmod(at_s - now, DayClock.DAY_S))
	_lancha(shell).advance(0.0)


# The sky's clock, the launch and the island's spot meters, on together for `seconds`; `each` is called
# before every tick with the launch.
func _step(shell: GameShell, seconds: float, each: Callable = Callable()) -> void:
	var lancha := _lancha(shell)
	var watch: PatrolWatch = _spawner(shell).watch
	for i: int in roundi(seconds / STEP_S):
		if each.is_valid():
			each.call(lancha)
		WeatherManager.sky.clock.advance(STEP_S)
		lancha.advance(STEP_S)
		watch.step(STEP_S)


# The open land cell (walkable, dry, no roof, no brush) nearest the launch that its light covers now,
# or (-1, -1).
func _lit_open_cell(shell: GameShell, lancha: Creature) -> Vector2i:
	var built: IslandLayout = shell.island.built
	var brain := lancha.brain as PatrolRoute
	var best := Vector2i(-1, -1)
	var best_d: float = INF
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var terrain: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if not IslandLayout.WALKABLE.has(terrain) or TerrainQuery.is_water(terrain) or TerrainQuery.is_brush(terrain) or built.terrain.is_roofed(cell):
				continue
			var at: Vector2 = IslandLayout.cell_center(cell)
			var d: float = at.distance_to(lancha.position)
			if d < best_d and brain.lights(at):
				best_d = d
				best = cell
	return best


# A roofed cell of the keeper's house (the roof round the house's anchor): the one nearest the sea,
# farthest from the island's middle, where the beam reaches under the roof.
func _house_cell(shell: GameShell) -> Vector2i:
	var built: IslandLayout = shell.island.built
	var anchor: Vector2i = built.poi_cells[HOUSE]
	var middle: Vector2 = Vector2(built.size) / 2.0
	var best := Vector2i(-1, -1)
	for cell: Vector2i in built.shelter_cells:
		if maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) > 1:
			continue
		if best.x < 0 or Vector2(cell).distance_to(middle) > Vector2(best).distance_to(middle):
			best = cell
	return best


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


func test_solo_the_pass_at_dawn() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell, "the lone player lands on the lighthouse key with its launch")
	if shell == null:
		return
	assert_true(multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline: no port opened")
	assert_eq(_spawner(shell).creatures(LANCHA).size(), 1, "one launch")
	assert_eq(_spawner(shell).creatures(&"patrol_boat").size(), 0, "and no patrol boat on the lighthouse key")
	var lancha := _lancha(shell)
	assert_eq(lancha.state_name(), &"AWAY", "away at night")
	_clock_to(shell, DayClock.DAY_S - 5.0)
	assert_eq(lancha.state_name(), &"AWAY", "05:50")
	_step(shell, 5.5)
	assert_eq(WeatherManager.sky.clock.phase(), PHASE.DAWN)
	assert_eq(lancha.state_name(), &"HORIZON", "six o'clock: on the horizon")
	assert_false(lancha.light_on)
	_step(shell, 15.0)
	assert_eq(lancha.state_name(), &"LAP", "its lap")
	assert_true(lancha.light_on, "its searchlight at dawn")
	var start: Vector2 = lancha.position
	_step(shell, 20.0)
	assert_eq(lancha.state_name(), &"LAP")
	assert_gt(lancha.position.distance_to(start), 4.0 * TILE, "round the island")
	_step(shell, 25.0)
	assert_eq(lancha.state_name(), &"AWAY", "gone by seven")
	assert_false(lancha.light_on)
	assert_false(shell.session.run_record.has_flag(FLAG), "nobody seen")


func test_solo_seen_on_the_beach_the_launch_reports_and_goes_on() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var lancha := _lancha(shell)
	var look := lancha.get_node(^"PatrolLook") as PatrolLook
	_clock_to(shell, patrol_lap_start() - 0.5)
	_step(shell, 1.0)
	assert_eq(lancha.state_name(), &"LAP")
	var reported_at: Array[float] = [-1.0]
	var states: Array[StringName] = []
	_step(shell, 40.0, func(boat: Creature) -> void:
		if not states.has(boat.state_name()):
			states.append(boat.state_name())
		if reported_at[0] < 0.0:
			if shell.session.run_record.has_flag(FLAG):
				reported_at[0] = WeatherManager.sky.clock.time_of_day_s
			else:
				var cell := _lit_open_cell(shell, boat)
				if cell.x >= 0:
					body.global_position = IslandLayout.cell_center(cell))
	assert_gt(reported_at[0], 0.0, "standing in its beam on open ground, the lone player is reported")
	assert_eq(states, [&"LAP"] as Array[StringName], "the launch never stopped")
	assert_eq(lancha.alert_serial, 1, "one report")
	look.step(0.0)
	assert_eq(look.lines_shown, 1, "the loudhailer called once")
	assert_true(lancha.data.patrol.give_up_lines_es.has(look.last_line), "its radio report, in formal Spanish")
	assert_eq(shell.hud.note_label.shown_text(), HudText.load_default().flag_line(FLAG, "es"), "the lone player reads the report's line")
	_step(shell, 30.0)
	assert_eq(lancha.state_name(), &"AWAY", "it went on and away")
	assert_true(shell.session.run_record.has_flag(FLAG), "the report stands until a crossing")


func test_solo_under_the_keepers_roof_nothing_is_reported() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var cell := _house_cell(shell)
	assert_true(shell.island.built.terrain.is_roofed(cell), "under the house's roof")
	body.global_position = IslandLayout.cell_center(cell)
	await wait_physics_frames(3)
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "hidden standing up")
	var lancha := _lancha(shell)
	var brain := lancha.brain as PatrolRoute
	_clock_to(shell, patrol_lap_start() - 0.5)
	var lit: Array[float] = [0.0]
	_step(shell, 50.0, func(_boat: Creature) -> void:
		if brain.lights(body.global_position):
			lit[0] += STEP_S)
	assert_gt(lit[0], 0.0, "the beam passed over the house")
	assert_eq(lancha.alert_serial, 0, "nothing reported")
	assert_false(shell.session.run_record.has_flag(FLAG), "the run flag stays unset")


func test_solo_at_two_in_the_afternoon_it_sees_no_launch() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	_clock_to(shell, 240.0)
	assert_eq(shell.session.climate.phase, PHASE.DAY, "14:00")
	var lancha := _lancha(shell)
	assert_eq(lancha.state_name(), &"AWAY")
	var crossing := _launch(shell)
	assert_not_null(crossing, "launched by day with the launch away")
	if crossing == null:
		return
	assert_eq(lancha.alert_serial, 0, "not seen")
	assert_false(shell.session.run_record.has_flag(FLAG))
	assert_eq(shell.travel.closes_act(), -1, "the lighthouse closes no act")
	assert_null(CutterPass.beat_of(crossing.plan), "unseen, no cutter")


func test_solo_reported_at_dawn_met_at_sea() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	_clock_to(shell, patrol_lap_start() - 0.5)
	_step(shell, 40.0, func(boat: Creature) -> void:
		if not shell.session.run_record.has_flag(FLAG):
			var cell := _lit_open_cell(shell, boat)
			if cell.x >= 0:
				body.global_position = IslandLayout.cell_center(cell))
	assert_true(shell.session.run_record.has_flag(FLAG), "reported at dawn")
	_step(shell, 30.0)
	assert_eq(_lancha(shell).state_name(), &"AWAY", "the launch is gone")
	assert_eq(shell.travel.closes_act(), -1, "the lighthouse closes no act: only the radio brings the cutter")
	var crossing := _launch(shell)
	assert_not_null(crossing)
	if crossing == null:
		return
	var cutter := CutterPass.beat_of(crossing.plan)
	assert_not_null(cutter, "the radioed cutter is on the crossing")
	if cutter != null:
		var tuning := CutterTuning.standard()
		var count: int = 0
		for item: RefCounted in crossing.plan.events:
			var beat := item as CrossingBeat
			if beat.kind == CrossingBeat.Kind.CUTTER:
				count += 1
			elif beat != cutter:
				assert_false(beat.time_s >= cutter.time_s - tuning.lead_s and beat.time_s < cutter.time_s + tuning.sweep_s + tuning.chase_s + tuning.after_s, "nothing else in its window (%s at %.1f)" % [beat.kind, beat.time_s])
		assert_eq(count, 1, "one cutter")
	assert_false(shell.session.run_record.has_flag(FLAG), "the launch spent the report")


func test_solo_the_final_crossing_keeps_one_cutter_and_spends_the_report() -> void:
	ShortJourney.use()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")
	shell.session.run_record.set_flag(FLAG)
	var crossing := _launch(shell)
	assert_not_null(crossing)
	if crossing == null:
		return
	assert_true(crossing.in_strait, "the Strait")
	assert_eq(EstrechoPass.count_of(crossing.plan, CrossingBeat.Kind.CUTTER), 1, "its own last cutter, and no second for the report")
	assert_false(shell.session.run_record.has_flag(FLAG), "the launch spent the report all the same")


# The second the launch's lap starts on the sky's clock (six o'clock plus its warning).
func patrol_lap_start() -> float:
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", LANCHA) as CreatureData).patrol
	return patrol.pass_at_s + patrol.horizon_warning_s
