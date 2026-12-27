extends GutTest
## art-guardacostas group 1 (design.md D6; spec "Call windows", "Patrol cues", "Capture cues"): the
## loudhailer's lines and the squad's calls show in the HUD's call windows, not in world speech bubbles.
## - Every alert, give-up, landing, spot and leaving line of every patrol, in Spanish and English, wraps to
##   at most 3 rows of 30 glyphs.
## - A call stays max(3, 1 + length / 15) s.
## - A speaker off screen puts the window at the nearest edge with its tail toward the speaker.
## - A window never overlaps a top HUD window or the prompt, and stays above y 326.
## - With exactly 1 player offline on the sandbar at night, the boat's alert shows its Spanish line in a
##   window over the boat, and no SpeechBubble.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PATROL_DIR: String = "res://resources/creatures"
const NIGHT_S: float = 430.0
const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const TOMAS: StringName = &"tomas"
var settings_path: String = UserTmp.path("test_call_windows_settings.cfg")

var shell: GameShell = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false


func after_each() -> void:
	shell = null
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _patrols() -> Array[PatrolData]:
	var found: Array[PatrolData] = []
	for file: String in DirAccess.get_files_at(PATROL_DIR):
		if not file.ends_with(".tres"):
			continue
		var data := load(PATROL_DIR.path_join(file)) as CreatureData
		if data != null and data.patrol != null:
			found.append(data.patrol)
	return found


func _every_line(patrol: PatrolData) -> PackedStringArray:
	var lines := PackedStringArray()
	for list: PackedStringArray in [
		patrol.alert_lines_es, patrol.alert_lines_en, patrol.give_up_lines_es, patrol.give_up_lines_en,
		patrol.squad_land_lines_es, patrol.squad_land_lines_en, patrol.squad_spot_lines_es,
		patrol.squad_spot_lines_en, patrol.squad_leave_lines_es, patrol.squad_leave_lines_en,
	]:
		lines.append_array(list)
	for by_cause: Dictionary[StringName, String] in [patrol.cause_lines_es, patrol.cause_lines_en]:
		lines.append_array(PackedStringArray(by_cause.values()))
	return lines


# --- the budget -------------------------------------------------------------------------------------

func test_every_shipped_call_fits_3_rows_in_both_languages() -> void:
	var patrols := _patrols()
	assert_gt(patrols.size(), 0, "at least one patrol ships")
	var checked: int = 0
	for patrol: PatrolData in patrols:
		for line: String in _every_line(patrol):
			for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
				Letra.size = size
				var rows: PackedStringArray = CallWindows.rows(line)
				assert_lte(rows.size(), 3, "%s: %s" % [line, rows])
				for row: String in rows:
					assert_lte(Letra.width_px(row), CallWindows.text_px(), row)
				assert_eq(" ".join(rows), line, "wrapping keeps every word")
			checked += 1
	assert_gt(checked, 10, "the lines were found")


func test_rows_wrap_at_word_boundaries() -> void:
	assert_eq(CallWindows.rows("Alto."), PackedStringArray(["Alto."]))
	var rows := CallWindows.rows("The inspection of the cay is under way. Cooperate with the authorities.")
	assert_eq(rows.size(), 3)
	assert_eq(" ".join(rows), "The inspection of the cay is under way. Cooperate with the authorities.", "broken between words")
	assert_gt(HudStyle.text_px(rows[2]), HudStyle.widest_px(rows) * 0.6, "lo-justo: three rows about as long: %s" % rows)
	for row: String in rows:
		assert_lte(row.length(), 30)


func test_a_call_stays_1_s_plus_1_s_per_15_characters_and_at_least_3_s() -> void:
	assert_eq(CallWindows.show_s("Alto."), 3.0, "a short call: 3 s")
	assert_eq(CallWindows.show_s("x".repeat(30)), 3.0)
	assert_almost_eq(CallWindows.show_s("x".repeat(60)), 5.0, 0.0001)
	assert_almost_eq(CallWindows.show_s("x".repeat(71)), 1.0 + 71.0 / 15.0, 0.0001)


# --- placement --------------------------------------------------------------------------------------

func test_a_window_sits_over_its_speaker_with_its_tail_down() -> void:
	var size := Vector2(120.0, 20.0)
	var rect: Rect2 = CallWindows.place(Vector2(300.0, 200.0), size, [], [])
	assert_eq(rect.size, size)
	assert_eq(rect.end.y, 200.0 - CallWindows.TAIL_PX, "the bottom 3 px over the speaker's top")
	assert_eq(rect.position.x, 240.0, "centred")
	assert_eq(CallWindows.tail_side(Vector2(300.0, 200.0), rect), CallWindows.Side.BOTTOM)


# las-letras-en-su-sitio: it was the edge nearest to the speaker, over whoever stood there.
func test_an_off_screen_speaker_has_one_place_at_the_top_and_the_tail_points_at_them() -> void:
	var size := Vector2(120.0, 20.0)
	var rect: Rect2 = CallWindows.place_far(size, [])
	assert_eq(rect, Rect2(Vector2(260.0, CallWindows.FAR_Y), size), "in the middle, under the rows")
	assert_eq(CallWindows.tail_side(Vector2(900.0, 150.0), rect), CallWindows.Side.RIGHT, "pointing right")
	assert_eq(CallWindows.tail_side(Vector2(-50.0, 150.0), rect), CallWindows.Side.LEFT)
	assert_eq(CallWindows.tail_side(Vector2(320.0, -80.0), rect), CallWindows.Side.TOP, "pointing up")
	assert_eq(CallWindows.tail_side(Vector2(320.0, 500.0), rect), CallWindows.Side.BOTTOM)
	var bar := Rect2(200.0, CallWindows.FAR_Y, 240.0, 34.0)
	assert_eq(CallWindows.place_far(size, [bar]).position, Vector2(260.0, bar.end.y + 1.0), "and under what hangs there")
	var at_the_edge: Rect2 = CallWindows.place(Vector2(636.0, 150.0), size, [], [])
	assert_eq(at_the_edge.end.x, 640.0 - CallWindows.EDGE_PX, "one at the edge of the view has it inside")


func test_a_window_keeps_clear_of_top_windows_the_prompt_and_the_bottom_band() -> void:
	var size := Vector2(200.0, 30.0)
	var meters := Rect2(4.0, 4.0, 130.0, 66.0)
	var phase := Rect2(260.0, 4.0, 120.0, 14.0)
	var prompt := Rect2(250.0, 200.0, 100.0, 12.0)
	# A speaker under the meters: the window moves down under them.
	var under: Rect2 = CallWindows.place(Vector2(60.0, 40.0), size, [meters, phase, prompt], [])
	assert_false(under.intersects(meters), "clear of the meters")
	assert_gte(under.position.y, meters.end.y)
	# A speaker just below the prompt: the window goes up over it.
	var over: Rect2 = CallWindows.place(Vector2(300.0, 240.0), size, [meters, phase, prompt], [])
	assert_false(over.intersects(prompt), "clear of the prompt")
	assert_lte(over.end.y, prompt.position.y)
	# A speaker on the bottom band: the window stays above y 326.
	var low: Rect2 = CallWindows.place(Vector2(320.0, 350.0), size, [], [])
	assert_lte(low.end.y, 326.0)


# A speaker just south of the local player in the middle of the view: the window goes up over the
# player's figure, never on it.
func test_a_window_keeps_clear_of_the_local_players_figure() -> void:
	var size := Vector2(200.0, 30.0)
	var figure := Rect2(312.0, 140.0, 16.0, 40.0)
	var rect: Rect2 = CallWindows.place(Vector2(320.0, 200.0), size, [figure], [])
	assert_false(rect.intersects(figure), "clear of the player")
	assert_lte(rect.end.y, figure.position.y, "over the player, not under")


func test_two_overlapping_windows_stack_the_later_above() -> void:
	var size := Vector2(120.0, 20.0)
	var first: Rect2 = CallWindows.place(Vector2(300.0, 200.0), size, [], [])
	var second: Rect2 = CallWindows.place(Vector2(310.0, 205.0), size, [], [first])
	assert_false(second.intersects(first))
	assert_lte(second.end.y, first.position.y)


# --- in a run ---------------------------------------------------------------------------------------

# Spec "The loudhailer speaks", "Readable at 1x".
func test_a_solo_players_boat_alert_shows_its_spanish_line_in_a_window_over_the_boat() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session: CoopSession = shell.session
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	boat.set_physics_process(false)
	var brain := boat.brain as PatrolRoute
	var patrol: PatrolData = boat.data.patrol
	brain.set_clock(patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	var look := boat.get_node(^"PatrolLook") as PatrolLook
	look.step(0.0)
	boat.world.spawner = Callable()
	brain.spot(body, &"sight")
	look.step(0.0)
	assert_eq(look.lines_shown, 1)
	var windows: CallWindows = shell.hud.call_windows
	assert_not_null(windows, "the HUD has call windows")
	assert_eq(windows.count(), 1, "one call window")
	assert_eq(windows.speaker_of(0), boat, "over the boat")
	assert_eq(windows.text_of(0), look.last_line)
	assert_eq(windows.text_of(0), patrol.cause_lines_es[&"sight"], "the Spanish line that says what it saw")
	assert_null(boat.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "no speech bubble over the boat")
	var panel: PanelContainer = windows.panel_of(0)
	assert_eq(panel.theme_type_variation, CallWindows.VARIATION, "the thin dark window")
	assert_false(RunHud.HUD_PANELS.has(panel.theme_type_variation), "not a panel the prompt dodges")
	windows.tick(0.0)
	var rect: Rect2 = windows.rect_of(0)
	assert_true(Rect2(Vector2.ZERO, CallWindows.VIEW).encloses(rect), "inside the view")
	assert_lte(rect.end.y, CallWindows.BOTTOM_Y)
	for other: Rect2 in shell.hud.panel_rects():
		assert_false(rect.intersects(other), "clear of %s" % other)
	windows.tick(2.9)
	assert_eq(windows.count(), 1, "still there at 2.9 s")
	windows.tick(CallWindows.show_s(look.last_line) - 2.9 + 0.05)
	assert_eq(windows.count(), 0, "gone after its time")


func test_a_new_call_from_the_same_speaker_replaces_the_old_one() -> void:
	var windows := CallWindows.new()
	add_child_autofree(windows)
	var speaker := Node2D.new()
	add_child_autofree(speaker)
	speaker.position = Vector2(200.0, 200.0)
	windows.show_call(speaker, "Alto.")
	windows.show_call(speaker, "Coopere con la autoridad.")
	assert_eq(windows.count(), 1)
	assert_eq(windows.text_of(0), "Coopere con la autoridad.")
	var other := Node2D.new()
	add_child_autofree(other)
	other.position = Vector2(205.0, 205.0)
	windows.show_call(other, "Alto.")
	assert_eq(windows.count(), 2)
	windows.tick(0.0)
	assert_false(windows.rect_of(0).intersects(windows.rect_of(1)), "stacked")
	speaker.free()
	windows.tick(0.0)
	assert_eq(windows.count(), 1, "a freed speaker's call goes")
	windows.screen_shown = true
	windows.tick(0.0)
	assert_false(windows.panel_of(0).visible, "nothing shows under a screen")


# la-voz-espera: the greeting on the next shore was said, and gone, under the dark screen of the landing.
func test_solo_a_call_said_under_the_fade_starts_its_time_when_the_picture_is_back() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(3)
	var windows: CallWindows = shell.hud.call_windows
	windows.set_process(false)
	shell.fade.set_process(false)
	shell.fade.release()
	var speaker := Node2D.new()
	speaker.position = shell.session.body(CoopSession.HOST_ID).position + Vector2(40.0, 0.0)
	shell.session.add_child(speaker)
	windows.show_call(speaker, "¡Eh, familia!")
	windows.tick(3.1)
	assert_eq(windows.count(), 0, "with a clear picture, its 3 s as ever")
	shell.fade.fade_out(Color.BLACK, 0.0)
	assert_true(shell.hud.screen_covered())
	windows.show_call(speaker, "¡Eh, familia!")
	windows.tick(2.3)
	shell.fade.fade_in(0.0)
	windows.tick(2.9)
	assert_eq(windows.count(), 1, "still to be read once the picture is back")
	windows.tick(0.2)
	assert_eq(windows.count(), 0, "for its 3 s")
	shell.fade.fade_out(Color.BLACK, 0.0)
	windows.show_call(speaker, "¡Eh, familia!")
	windows.tick(CallWindows.COVER_WAIT_S + 0.1)
	windows.tick(3.1)
	assert_eq(windows.count(), 0, "a sleeper wakes to no old news")
	speaker.free()


# The 1-player run: a solo player beside a landing squad sees the call over the soldier and clear of
# their own figure.
func test_a_solo_players_own_figure_is_never_under_a_call_window() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await wait_physics_frames(3)
	var hud: RunHud = shell.hud
	var figure: Rect2 = hud.local_figure_rect()
	assert_true(figure.has_area(), "the player's figure in the HUD")
	var speaker := Node2D.new()
	add_child_autofree(speaker)
	speaker.global_position = body.get_global_transform_with_canvas().origin + Vector2(4.0, 20.0)
	hud.call_windows.to_hud = func(point: Vector2) -> Vector2: return point
	hud.call_windows.show_call(speaker, "Se procede a la inspección del cayo. Colaboren con la autoridad.")
	hud.call_windows.tick(0.0)
	var rect: Rect2 = hud.call_windows.rect_of(hud.call_windows.count() - 1)
	assert_false(rect.intersects(hud.local_figure_rect()), "the window is clear of the player's figure")


# lo-que-hay-aqui: whoever will not ride says why as the raft leaves, and a lone player leaves with it.
func test_solo_a_goodbye_is_read_whole_at_sea_and_a_patrols_call_is_not() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return CICLON.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session: CoopSession = shell.session
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	var windows: CallWindows = shell.hud.call_windows
	windows.set_process(false)
	var fade: Array[bool] = [false]
	windows.covered = func() -> bool: return fade[0]
	var raft: Raft = CICLON._build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	body.global_position = raft.global_position
	# At night, with the patrol boats sent away: one in sight refuses the launch.
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	for boat: Creature in LaunchSight.boats_of(session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
		boat.state_id = PatrolRoute.State.AWAY
	var people := NpcKeeper.of(session)
	people.talk_of(TOMAS)
	people.companions._join(TOMAS, session.to_local(raft.global_position) + Vector2(16.0, 0.0))
	var guard := Node2D.new()
	session.add_child(guard)
	guard.global_position = raft.global_position
	windows.show_call(guard, "¡Alto ahí!")
	assert_true(session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft leaves without him")
	assert_true(String(people.companions.last_call).begins_with("tomas_refuse"), "he says why: %s" % people.companions.last_call)
	assert_true(windows.away(), "the lone player is at sea")
	windows.tick(0.1)
	assert_eq(windows.count(), 1, "the guard's call goes, his stays")
	assert_true(windows.speaker_of(0) is CompanionBody)
	var goodbye: String = windows.text_of(0)
	assert_eq(windows.side_of(0), CallWindows.Side.NONE, "with no tail: he is not in the picture")
	var at: Rect2 = windows.rect_of(0)
	assert_true(Rect2(Vector2.ZERO, CallWindows.VIEW).encloses(at), "inside the view: %s" % at)
	# The launch covers the picture for about a second: that is not his time.
	fade[0] = true
	windows.tick(0.9)
	fade[0] = false
	windows.speaker_of(0).free()
	windows.tick(CallWindows.show_s(goodbye) - 0.2)
	assert_eq(windows.count(), 1, "his whole time after it, whatever became of his cay")
	assert_eq(windows.text_of(0), goodbye)
	assert_eq(windows.rect_of(0).size, at.size)
	windows.tick(0.2)
	assert_eq(windows.count(), 0, "and then it goes")
