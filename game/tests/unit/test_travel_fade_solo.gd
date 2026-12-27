extends GutTest
## travel-fade, through the shell with exactly 1 player, offline (no hosting, no port, no second
## peer): a launch, a crossing's end and the next island are fades to black, the island's libreta
## line reads on the covered screen, the run's end fades to white for a landing and to black for a
## death, the day's tint does not blend behind a fade, and the game under the fade is the same
## game: the island loads in the same frame, the player lands on the same cell with the same
## meters and the clock runs the same, whether the screen is clear, fading or stuck covered.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const STEP_S: float = 0.05

var settings_path: String = UserTmp.path("test_travel_fade_solo_settings.cfg")
var now_s: float = 0.0


func before_each() -> void:
	now_s = 0.0
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	HurtCues.reduce_flashes = false
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run whose fade the test steps by hand.
func _shell(seed_value: int = 3) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.clock = func() -> float: return now_s
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.fade.set_process(false)
	return shell


func _run(fade: ScreenFade, seconds: float) -> void:
	for _step: int in roundi(seconds / STEP_S):
		fade.advance(STEP_S)


func _result() -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 70.0
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	return result


# Thirst 0 and 2 health: dead of thirst (as test_libreta_run kills).
func _kill(body: PlayerBody) -> void:
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())


func test_the_shell_has_one_fade_clear_at_the_start_of_a_run() -> void:
	var shell := _shell()
	assert_not_null(shell.fade)
	assert_false(shell.fade.is_busy(), "a shell a test holds opens its run on no page")
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_false(multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_a_solo_travel_fades_to_black_with_the_islands_line_and_back() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	var keeper := LibretaKeeper.of(shell.session)
	# Outside the tree: the shell frees it, as it frees a crossing that ended.
	var crossing := Crossing.new()
	shell._on_crossing_ended(_result(), crossing)
	assert_true(fade.is_busy(), "the crossing's end starts the fade at once")
	assert_eq(fade.colour, Color.BLACK)
	assert_eq(fade.phase, ScreenFade.Phase.OUT)
	assert_true(await wait_until(func() -> bool: return shell.travel.history.current_index() == 2, 3.0), "the next island loads")
	assert_eq(shell.island, shell.travel.island, "the shell is on the new island")
	assert_eq(fade.phase, ScreenFade.Phase.OUT, "the island joined the same fade")
	assert_eq(fade.alpha, 0.0, "nobody stepped the fade: the island did not wait for it")
	var line: Dictionary = keeper.book().entries[0]
	assert_eq(line["index"], 2)
	assert_eq(fade.line_shown(), line["es"], "the island's libreta line is the loading line")
	assert_eq(fade.header_label.text, Libreta.header(line))
	assert_true(keeper.card.is_showing(), "and the card on the HUD still shows it after the fade")
	_run(fade, fade.tuning.out_s)
	assert_true(fade.is_opaque())
	assert_eq(fade.shade.color, Color.BLACK)
	_run(fade, fade.tuning.line_hold_s - STEP_S)
	assert_eq(fade.phase, ScreenFade.Phase.HOLD)
	_run(fade, STEP_S + fade.tuning.in_s)
	assert_false(fade.is_busy(), "clear on the new island after 0.4 + 1.5 + 0.4 s")
	assert_eq(shell.flow, GameShell.Flow.RUN)


func test_an_island_restarted_fades_with_no_line() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	_run(fade, 3.0)
	assert_false(fade.is_busy())
	shell.travel.restart()
	await wait_process_frames(2)
	assert_true(fade.is_busy(), "the way back is a fade too")
	assert_eq(fade.colour, Color.BLACK)
	assert_eq(fade.line_shown(), "", "island 1 writes no line")
	_run(fade, fade.tuning.out_s + fade.tuning.bare_hold_s + fade.tuning.in_s)
	assert_false(fade.is_busy(), "and it is the short one")


func test_a_note_about_someone_met_is_not_a_loading_line() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	var own: String = fade.line_shown()
	assert_ne(own, "")
	shell._on_libreta_line({"note": &"ramon", "index": 2, "day": 1, "mile": 20, "id": &"x", "es": "Ramón", "en": "Ramón"})
	assert_eq(fade.line_shown(), own)


func test_a_solo_launch_fades_to_black() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return
	body.global_position = raft.global_position
	assert_false(fade.is_busy())
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	assert_eq(shell.crossings.size(), 1, "the crossing already runs")
	assert_true(fade.is_busy(), "under a fade")
	assert_eq(fade.colour, Color.BLACK)
	assert_eq(fade.line_shown(), "")
	_run(fade, fade.tuning.out_s + fade.tuning.bare_hold_s + fade.tuning.in_s)
	assert_false(fade.is_busy(), "which clears by itself on the sea")


func test_a_death_fades_to_black_over_the_summary() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_kill(shell.session.body(1))
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the summary is up at once, as before")
	assert_true(fade.is_busy())
	assert_eq(fade.colour, Color.BLACK, "black for a death")
	assert_eq(fade.line_shown(), "")
	_run(fade, 2.0)
	assert_false(fade.is_busy(), "and it clears on the summary")
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)


func test_the_landing_fades_to_white() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	for index: int in range(2, Journey.island_count() + 1):
		shell.travel.travel(Journey.island_id(index))
		await wait_process_frames(2)
	_run(fade, 3.0)
	assert_false(fade.is_busy())
	IslandArrival.hold(shell.session.body(1))
	shell._check_run_over()
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	assert_true(shell.travel.landed)
	assert_true(fade.is_busy())
	assert_eq(fade.colour, Color.WHITE, "white for reaching land")
	_run(fade, fade.tuning.out_s)
	assert_eq(fade.shade.color, Color.WHITE)
	_run(fade, 2.0)
	assert_false(fade.is_busy())
	assert_not_null((shell.screen as SummaryScreen).ending, "the landing card plays under it")


func test_the_landing_is_not_white_with_reducir_destellos() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	HurtCues.reduce_flashes = true
	for index: int in range(2, Journey.island_count() + 1):
		shell.travel.travel(Journey.island_id(index))
		await wait_process_frames(2)
	IslandArrival.hold(shell.session.body(1))
	shell._check_run_over()
	assert_eq(fade.colour, fade.tuning.soft_landing_color)


func test_leaving_the_run_clears_a_held_fade() -> void:
	var shell := _shell()
	shell.fade.fade_out(Color.BLACK, 0.0)
	assert_true(shell.fade.is_opaque())
	shell.back_to_title()
	assert_false(shell.fade.is_busy(), "the title is never under a fade a run was holding")


func test_the_tint_does_not_blend_behind_a_fade() -> void:
	var shell := _shell()
	var sky: WorldSky = WeatherManager.sky
	var dawn: Color = sky.tuning.phase_tints[sky.clock.phase()] * sky.weather.current.canvas_tint
	assert_ne(shell.tint.shown_tint(), dawn, "a phase that just began is still blending in")
	shell.fade.fade_out(Color.BLACK, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.tint.shown_tint(), dawn, "covered: the tint is the phase's own colour")
	shell.fade.fade_in(0.0)
	await wait_process_frames(2)
	assert_eq(shell.tint.shown_tint(), dawn, "and stays so once clear, for the rest of the phase")
	assert_eq(shell.tint.color, dawn)


func test_the_tint_blends_as_before_with_no_fade() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	assert_eq(shell.tint.shown_tint(), WeatherManager.sky.tint())


# One solo crossing's end, with the fade in `mode`: what the game holds when the island is loaded,
# and after 30 more physics frames.
func _travel_trace(mode: StringName) -> Dictionary:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var shell := _shell(7)
	match mode:
		&"stuck":
			shell.fade.fade_out(Color.BLACK, 0.0)
		&"running":
			shell.fade.set_process(true)
	var frames: Array[int] = [0]
	var loaded: Array[int] = []
	var landed_with: Array[float] = []
	shell.travel.island_loaded.connect(func(_island: SandbarIsland) -> void:
		loaded.append(frames[0])
		var lander := shell.session.body(1)
		landed_with.assign([lander.meters.health, lander.meters.energy]))
	# Outside the tree: the shell frees it, as it frees a crossing that ended.
	var crossing := Crossing.new()
	shell._on_crossing_ended(_result(), crossing)
	for frame: int in 4:
		await get_tree().process_frame
		frames[0] += 1
	var body := shell.session.body(1)
	var before_s: float = WeatherManager.sky.clock.time_of_day_s
	var thirst_before: float = body.meters.thirst
	for tick: int in 30:
		WeatherManager.sky.advance(1.0 / 60.0)
		body.meters.tick(1.0 / 60.0, MeterContext.new())
	var trace: Dictionary = {
		"loaded_at": loaded.duplicate(),
		"index": shell.travel.history.current_index(),
		"layout": shell.island.layout.id,
		"cell": CreatureNav.cell_of(body.global_position),
		"landed_with": landed_with.duplicate(),
		"thirst_drop": thirst_before - body.meters.thirst,
		"left_island": body.left_island,
		"paused": get_tree().paused,
		"time_scale": Engine.time_scale,
		"input": body.player_input.enabled,
		"clock_ran_s": WeatherManager.sky.clock.time_of_day_s - before_s,
		"flow": shell.flow,
		"busy": shell.fade.is_busy(),
	}
	shell.free()
	NetManager.leave()
	return trace


func test_the_game_under_the_fade_is_the_same_game() -> void:
	var clear: Dictionary = await _travel_trace(&"stepped")
	var running: Dictionary = await _travel_trace(&"running")
	var stuck: Dictionary = await _travel_trace(&"stuck")
	assert_eq(clear["index"], 2, "the island loaded")
	assert_eq(clear["loaded_at"].size(), 1, "once")
	assert_true(stuck["busy"], "the third run really sat under a covered screen")
	assert_false(clear["paused"])
	assert_eq(clear["time_scale"], 1.0)
	assert_false(clear["left_island"], "the player is on the island and in play under the fade")
	for other: Dictionary in [running, stuck]:
		var how: String = "stuck covered" if other == stuck else "running"
		for key: String in ["loaded_at", "index", "layout", "cell", "landed_with", "left_island", "paused", "time_scale", "input", "flow"]:
			assert_eq(other[key], clear[key], "%s is the same with the fade %s" % [key, how])
		# The same 30 ticks drain and run the same (sums of floats, so to a millionth).
		for key: String in ["thirst_drop", "clock_ran_s"]:
			assert_almost_eq(other[key] as float, clear[key] as float, 0.000001, "%s is the same with the fade %s" % [key, how])
	assert_gt(clear["thirst_drop"] as float, 0.0, "the meters run under the fade")
	assert_almost_eq(clear["clock_ran_s"] as float, 0.5, 0.000001, "and so does the clock")


# The shell's hooks are plain calls: the fade is never waited for.
func test_the_shell_never_waits_for_the_fade() -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/shell/game_shell.gd")
	for line: String in source.split("\n"):
		if line.contains("fade.") and not line.strip_edges().begins_with("#"):
			assert_false(line.contains("await"), "no await on the fade: %s" % line.strip_edges())
			for answer: String in ["fade.covered", "fade.cleared", "fade.timed_out"]:
				assert_false(line.contains(answer), "nothing in the shell hangs on %s" % answer)
