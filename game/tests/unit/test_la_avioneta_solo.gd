extends GutTest
## la-avioneta with exactly 1 player, offline, through the game shell (island-generation "The patrol
## plane"; crossing "The American cutter"; npcs-dialogue "The American capture"): on the storm key, the
## plane's set piece pinned to stand, the lone player in the open is seen, reads it, and finds the box's
## water and food by where they stood; under the porch they are not, and it goes with no box and no
## report; a fire gives them away; it waits for the day and for a sky it can see through, and a run meets
## it once; the next raft meets the American cutter, whose capture plays the lieutenant's scene and lands
## the player back on the island before, fed. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
const PIECE: StringName = &"patrol_plane"
const PHASE := DataEnums.DayPhase
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
var settings_path: String = UserTmp.path("test_la_avioneta_solo_settings.cfg")
var words: HudText = HudText.load_default()
var tuning: AvionetaTuning = AvionetaTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, &"")
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the storm key by day, its clocks stopped (the test steps the plane). Null when the
# travel did not land there.
func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_null(AvionetaKeeper.of(shell.session), "no plane over the sandbar")
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	if not CICLON_SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	_plane(shell).set_physics_process(false)
	shell.session.climate.phase = PHASE.DAY
	return shell


static func _plane(shell: GameShell) -> AvionetaKeeper:
	return AvionetaKeeper.of(shell.session)


# The plane flown to its end.
static func _fly_out(plane: AvionetaKeeper) -> void:
	for i: int in 2000:
		if plane.over:
			return
		plane.step(STEP_S)


static func _open(shell: GameShell) -> Vector2i:
	var terrain := shell.session.terrain
	return CICLON_SOLO._find(shell, func(cell: Vector2i) -> bool: return terrain.terrain_at(cell) == CICLON_SOLO.T.SCRUB and not terrain.is_sheltered(cell))


func _launch(shell: GameShell) -> Crossing:
	var raft: Raft = CICLON_SOLO._build_raft(shell)
	assert_not_null(raft, "a raft")
	if raft == null:
		return null
	shell.session.body(1).global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


func test_the_lone_player_in_the_open_is_fed_and_reported() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var plane := _plane(shell)
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(_open(shell))
	assert_true(AvionetaKeeper.shows(body), "out in the open")
	plane.step(plane.come_in_s + 0.01)
	assert_true(plane.flying(), "it came")
	assert_eq(plane.flight.point, body.position, "its first pass goes over the lone player")
	assert_eq(shell.hud.note_label.shown_text(), words.line(AvionetaKeeper.CAME_LINE, "es"), "they read what being seen means")
	assert_true(shell.session.run_record.has_flag(tuning.met_flag))
	while not plane.seen and plane.passes == 1:
		plane.step(STEP_S)
	assert_true(plane.seen, "it saw them on the first pass")
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(tuning.flag, "es"), "they read that it did")
	assert_true(shell.session.run_record.has_flag(tuning.flag), "the American cutter hears of it")
	assert_eq(plane.laid.size(), 0, "nothing yet")
	assert_false(shell.session.run_record.has_flag(tuning.box_flag), "nor for a companion to talk about")
	_fly_out(plane)
	assert_eq(plane.passes, 2, "one look, then the drop")
	assert_eq(plane.laid.size(), tuning.supplies.size())
	assert_true(shell.session.run_record.has_flag(tuning.box_flag), "now there is a box to talk about")
	for item: WorldItem in plane.laid:
		assert_eq(item.count, tuning.supplies[item.item_id], "%s for one player" % item.item_id)
		assert_lte(item.position.distance_to(body.position), 4.0 * 16.0, "by where they stood")
		assert_false(TerrainQuery.is_water(shell.session.terrain.terrain_at(CreatureNav.cell_of(item.position))), "on land")
	assert_false(plane.said.has(AvionetaKeeper.GONE_LINE))


func test_under_the_porch_it_goes_with_no_box_and_no_report_and_comes_once_a_run() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var plane := _plane(shell)
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(CICLON_SOLO._roofed_cell(shell))
	assert_false(AvionetaKeeper.shows(body), "under the roof")
	plane.step(plane.come_in_s + 0.01)
	_fly_out(plane)
	assert_true(plane.over)
	assert_eq(plane.passes, tuning.looks, "it looked and left")
	assert_false(plane.seen)
	assert_eq(plane.laid.size(), 0)
	assert_false(shell.session.run_record.has_flag(tuning.box_flag))
	assert_false(shell.session.run_record.has_flag(tuning.flag), "no report")
	assert_eq(shell.hud.note_label.shown_text(), words.line(AvionetaKeeper.GONE_LINE, "es"))
	var again := AvionetaKeeper.new()
	again._session = shell.session
	again.tuning = tuning
	assert_false(again.may_come(), "a run meets it once")
	again.free()


func test_crouched_in_the_scrub_it_misses_them_but_not_their_fire() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var plane := _plane(shell)
	var body := shell.session.body(1)
	var cell: Vector2i = _open(shell)
	body.global_position = IslandLayout.cell_center(cell)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	assert_false(AvionetaKeeper.shows(body), "hidden")
	assert_true(plane.fires().is_empty())
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	fire.position = body.position + Vector2(32.0, 0.0)
	shell.session.entities.add_child(fire)
	assert_eq(plane.fires(), [fire.position] as Array[Vector2])
	plane.step(plane.come_in_s + 0.01)
	while not plane.seen and plane.passes == 1:
		plane.step(STEP_S)
	assert_true(plane.seen, "the smoke gave them away")


func test_it_waits_for_the_day_and_for_a_sky_it_can_see_through() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var plane := _plane(shell)
	shell.session.climate.phase = PHASE.NIGHT
	plane.step(plane.come_in_s + 0.01)
	assert_false(plane.flying(), "not at night")
	shell.session.climate.phase = PHASE.DAY
	var cycle: WeatherCycle = CICLON_SOLO.sky_of(shell).weather
	var was: WeatherData = cycle.current
	cycle.current = GameState.content.get_entry(WorldSky.WEATHER_TYPE, &"squall") as WeatherData
	assert_false(plane.sees_through_the_sky(), "a squall blinds it")
	plane.step(1.0)
	assert_false(plane.flying(), "nor in a squall")
	cycle.current = was
	plane.step(0.1)
	assert_true(plane.flying(), "then it comes")


func test_the_reported_raft_meets_the_american_cutter_and_its_capture_lands_them_back_fed() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	shell.session.run_record.set_flag(tuning.flag)
	shell.session.run_record.set_flag(&"lancha_seis_aviso")
	# The key's hurricane closes the sea while it is on its way.
	var hurricane := HurricaneKeeper.of(shell.session)
	if hurricane != null:
		hurricane.free()
	var crossing := _launch(shell)
	assert_not_null(crossing)
	if crossing == null:
		return
	var beat := CutterPass.beat_of(crossing.plan)
	assert_not_null(beat)
	if beat == null:
		return
	assert_true(beat.is_american(), "the Americans, and not Rodríguez too")
	assert_eq(EstrechoPass.count_of(crossing.plan, CrossingBeat.Kind.CUTTER), 1)
	assert_false(shell.session.run_record.has_flag(tuning.flag), "the launch spent the report")
	assert_false(shell.session.run_record.has_flag(&"lancha_seis_aviso"), "and the other")
	if beat.cutter_side() == CrossingBeat.CUTTER_IN_PORT:
		beat = CrossingBeat.create(20.0, CrossingBeat.Kind.CUTTER, 0, CrossingBeat.CUTTER_AMERICAN)
	crossing.plan = CrossingPlan.create(beat.time_s + 40.0, [beat] as Array[RefCounted])
	assert_true(crossing.in_stream, "past the key the Stream has the first word")
	CrossingRig.run(crossing, CrossingText.standard().stream_line_s + 0.2)
	var sea := crossing.get_node(^"Hud") as CrossingHud
	sea.local_peer = 1
	assert_eq(sea.current_line("es"), CutterTuning.of_americans().warn_start[0], "and then they read who is looking for them")
	var body := shell.session.body(1)
	var capture := CaptureScene.of(shell.session)
	CrossingRig.run(crossing, crossing.plan.length_s)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT)
	assert_true(await wait_until(func() -> bool: return capture.playing, 5.0), "the scene plays")
	assert_eq(capture.current_scene_id, &"beat_captura_us")
	assert_eq(capture.current_speaker_id, &"teniente_delgado")
	body.meters.thirst = 20.0
	body.meters.hunger = 20.0
	for i: int in 30:
		if not capture.playing:
			break
		capture.skip()
	assert_false(capture.playing)
	assert_gte(body.meters.thirst, 45.0, "she gave them water")
	assert_gte(body.meters.hunger, 45.0, "and food")
	assert_true(await wait_until(func() -> bool: return shell.travel.history.current_index() == 1, LAND_S), "back on the island before")
	assert_true(shell.session.run_record.has_flag(&"captura_previa"))
	assert_eq(capture._scene_id, CaptureScene.DEFAULT_SCENE_ID, "the next capture is Rodríguez's again")
	# lo-prometido-es-deuda: the libreta says who it was.
	var keeper := LibretaKeeper.of(shell.session)
	var pages: Array = keeper.book().entries.filter(func(entry: Dictionary) -> bool: return entry.get("note", &"") == &"captured_1")
	assert_eq(pages.size(), 1)
	assert_true(String(pages[0]["id"]).begins_with("libreta_captured_us_"), "the Americans, and not the guard: %s" % pages[0]["id"])


# lo-que-hay-aqui: what the plane asks (hide, or wave for food) is of whoever stands on the cay.
func test_the_lone_player_who_puts_to_sea_leaves_its_question_behind() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var plane := _plane(shell)
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(_open(shell))
	plane.step(plane.come_in_s + 0.01)
	var question: String = words.line(AvionetaKeeper.CAME_LINE, "es")
	plane._physics_process(0.0)
	assert_eq(shell.hud.note_label.shown_text(), question, "asked on the cay")
	body.left_island = true
	plane._physics_process(0.0)
	assert_ne(shell.hud.note_label.shown_text(), question, "at sea there is nowhere to hide")
	plane._asked = question
	NoteLabel.show_in(shell.session, "Otra cosa.", "Something else.")
	plane._physics_process(0.0)
	assert_eq(shell.hud.note_label.shown_text(), "Otra cosa.", "nothing else is taken off")
