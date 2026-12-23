extends GutTest
## de-una-pantalla-a-otra with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real shell on the sandbar: a run begins, ends, starts again and is left on a page turned (the shell's
## fade), and nothing waits for it; the first things to read wait for the first picture with all their time;
## a death holds its last still for a breath before the dark, within the 2 seconds a run's end has; a press
## skips it and picks nothing behind it. The ending's picture lives and its captions arrive one after
## another; La captura's HUD, bars, card and portrait move as one. All of it is drawing: a shell that a test
## or a tool holds turns no page, and the run under the first page is the same run.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const STAMP_SCENE: PackedScene = preload("res://scenes/shell/ending_stamp.tscn")
const STEP_S: float = 0.05

var settings_path: String = UserTmp.path("test_de_una_pantalla_a_otra_settings.cfg")
var now_s: float = 0.0
var dark: bool = false
var pages_turned: int = 0


func before_each() -> void:
	now_s = 0.0
	dark = false
	pages_turned = 0
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	HurtCues.reduce_flashes = false
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A shell on its title whose fade the test steps by hand.
func _shell(pages: bool = true, seed_value: int = 3) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.clock = func() -> float: return now_s
	shell.seed_source = func() -> int: return seed_value
	shell.with_pages = pages
	add_child_autofree(shell)
	shell.fade.set_process(false)
	return shell


func _start(shell: GameShell) -> void:
	shell.settings.name_asked = true
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false


func _run(fade: ScreenFade, seconds: float) -> void:
	for _step: int in roundi(seconds / STEP_S):
		fade.advance(STEP_S)


func _page_s(fade: ScreenFade) -> float:
	return fade.tuning.out_s + fade.tuning.bare_hold_s + fade.tuning.in_s


# Thirst 0 and 2 health: dead of thirst (as test_libreta_run kills).
func _kill(body: PlayerBody) -> void:
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())


func _key(keycode: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	return event


# --- Pages (ui-shell "A run begins and ends on a page turned") ---


func test_a_solo_run_begins_on_a_page_and_nothing_waits_for_it() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	watch_signals(shell)
	assert_false(fade.is_busy(), "the game itself opens clear")
	_start(shell)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the run is on in the same frame")
	assert_not_null(shell.session.body(1), "with its balsero")
	assert_not_null(shell.hud)
	assert_eq(fade.phase, ScreenFade.Phase.OUT, "under a fade that has begun")
	assert_eq(fade.colour, Color.BLACK)
	assert_signal_emit_count(shell, "page_turned", 1)
	_run(fade, fade.tuning.out_s)
	assert_true(fade.is_opaque())
	_run(fade, _page_s(fade) - fade.tuning.out_s)
	assert_false(fade.is_busy(), "and clears by itself on the island")
	assert_false(multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_first_page_clears_with_nobody_stepping_it() -> void:
	var shell := _shell()
	_start(shell)
	shell.fade.set_process(true)
	assert_true(await wait_until(func() -> bool: return not shell.fade.is_busy(), 6.0), "never stuck")
	assert_eq(shell.flow, GameShell.Flow.RUN)


func test_a_runs_first_morning_is_clear_and_a_night_gone_on_with_is_dark_at_once() -> void:
	var shell := _shell()
	var light := LightTuning.standard()
	_start(shell)
	var night := shell.tint.get_node(^"NightDarkness") as NightDarkness
	night.set_process(false)
	WeatherManager.stop()
	for second: float in [0.0, 0.5, 2.0, 4.0, 8.0, light.open_s + 1.0]:
		WeatherManager.sky.start_at(second)
		night._process(0.5)
		assert_eq(night.level, 0.0, "%s s into the first dawn it is day" % second)
	var midnight: float = DayClock.PHASE_STARTS[DataEnums.DayPhase.NIGHT] + light.close_s + 5.0
	WeatherManager.sky.start_at(midnight)
	night._process(0.1)
	assert_between(night.level, 0.001, light.darkness * 0.1, "a night that comes down in plain sight takes its time")
	shell.tint.snap()
	night._process(0.1)
	assert_almost_eq(night.level, light.darkness, 0.001, "behind a fade it is down at once")
	# The dawn after it lifts it little by little, as ever.
	WeatherManager.sky.start_at(light.open_s * 0.5)
	night._process(0.1)
	assert_between(night.level, light.darkness * 0.9, light.darkness, "and the morning opens it slowly")


func test_a_shell_a_test_or_a_tool_holds_turns_no_page() -> void:
	var shell := _shell(false)
	assert_false(shell.turns_pages())
	watch_signals(shell)
	_start(shell)
	assert_false(shell.fade.is_busy(), "the run starts clear")
	shell.back_to_title()
	assert_false(shell.fade.is_busy(), "and is left clear")
	assert_signal_not_emitted(shell, "page_turned")
	assert_true(_shell(true).turns_pages(), "unless it says so")


func test_leaving_a_run_and_its_summary_is_a_page_and_a_menu_is_not() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	shell.back_to_title()
	assert_eq(shell.flow, GameShell.Flow.TITLE, "the title is there at once")
	assert_eq(fade.phase, ScreenFade.Phase.OUT, "under a page")
	assert_false(fade.opening, "which is no run's first")
	_run(fade, _page_s(fade))
	assert_false(fade.is_busy())
	shell.show_settings()
	assert_false(fade.is_busy(), "from menu to menu there is none")
	shell.back_to_title()
	assert_false(fade.is_busy())


func test_again_after_a_summary_is_one_page() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	_kill(shell.session.body(1))
	_run(fade, 2.0)
	assert_false(fade.is_busy())
	now_s = 5.0
	watch_signals(shell)
	(shell.screen as SummaryScreen).restart_button.pressed.emit()
	assert_eq(shell.flow, GameShell.Flow.RUN, "Otra vez starts at once")
	assert_eq(fade.phase, ScreenFade.Phase.OUT)
	assert_true(fade.opening)
	assert_signal_emit_count(shell, "page_turned", 1)


func test_a_held_fade_is_no_trap_for_the_way_home() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	fade.fade_out(Color.BLACK, 0.0)
	shell.back_to_title()
	_run(fade, _page_s(fade))
	assert_false(fade.is_busy(), "the title clears whatever was held over the run")


func test_what_is_read_first_waits_for_the_first_picture() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	var card: LibretaCard = LibretaKeeper.of(shell.session).card
	assert_true(card.is_showing(), "the libreta's first page is written")
	var whole: float = card.time_left()
	var bubble := shell.session.show_bubble(shell.session.body(1), "Ahora sí.")
	assert_not_null(bubble)
	await wait_process_frames(3)
	assert_false(card.visible, "but not on show yet")
	assert_eq(card.time_left(), whole, "and has all its time")
	assert_false(bubble.visible, "nor is what the balsero says")
	assert_eq(bubble._age_s, 0.0)
	_run(fade, _page_s(fade))
	await wait_process_frames(2)
	assert_true(card.visible, "both come with the clear screen")
	assert_true(bubble.visible)
	assert_gt(bubble._age_s, 0.0)
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	assert_true(fade.is_busy())
	assert_true(card.visible or card.time_left() > 0.0, "a later island's page is on the card as before")
	assert_false(fade.opening, "travel is no first page")


# What the first seconds of a solo run hold, with or without a page over them.
func _first_seconds(pages: bool) -> Dictionary:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var shell := _shell(pages, 7)
	_start(shell)
	await wait_physics_frames(30)
	var body := shell.session.body(1)
	var found: Dictionary = {
		"at": body.global_position,
		"health": body.meters.health,
		"thirst": snappedf(body.meters.thirst, 0.0001),
		"hunger": snappedf(body.meters.hunger, 0.0001),
		"pickups": shell.session.pickups.get_child_count(),
		"seed": shell.session.world_state.get("run_seed"),
		"spots": _spots(shell),
	}
	shell.back_to_title()
	shell.queue_free()
	await wait_process_frames(2)
	return found


func _spots(shell: GameShell) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for pickup: Node in shell.session.pickups.get_children():
		spots.append((pickup as Node2D).position)
	return spots


func test_the_run_under_its_first_page_is_the_same_run() -> void:
	var clear: Dictionary = await _first_seconds(false)
	var under: Dictionary = await _first_seconds(true)
	assert_eq(under, clear)


func test_a_press_in_the_dark_skips_the_page_and_picks_nothing() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	shell.back_to_title()
	await wait_process_frames(2)
	var focus := get_viewport().gui_get_focus_owner() as Button
	assert_not_null(focus, "the title has its focus from the first frame")
	if focus == null:
		return
	watch_signals(focus)
	_run(fade, 0.3)
	assert_true(fade.is_dark())
	get_viewport().push_input(_key(KEY_ENTER, true))
	assert_eq(fade.phase, ScreenFade.Phase.IN, "the press clears the page")
	get_viewport().push_input(_key(KEY_ENTER, false))
	assert_signal_not_emitted(focus, "pressed", "and works no button behind it")
	_run(fade, fade.tuning.skip_in_s)
	assert_false(fade.is_busy(), "in 0.2 s")
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	get_viewport().push_input(_key(KEY_DOWN, true))
	get_viewport().push_input(_key(KEY_DOWN, false))
	assert_ne(get_viewport().gui_get_focus_owner(), focus, "a press on the clear screen works as always")
	assert_false(fade.pressed_in_the_dark)


func test_a_direction_pressed_in_the_dark_moves_no_focus() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	shell.back_to_title()
	await wait_process_frames(2)
	var focus: Control = get_viewport().gui_get_focus_owner()
	_run(fade, 0.3)
	assert_true(fade.is_dark())
	get_viewport().push_input(_key(KEY_DOWN, true))
	get_viewport().push_input(_key(KEY_DOWN, false))
	assert_same(get_viewport().gui_get_focus_owner(), focus, "the title keeps its focus")
	assert_eq(fade.phase, ScreenFade.Phase.IN, "and clears")


func test_the_host_lost_screen_stands_over_the_page_and_takes_presses() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	shell._on_host_lost()
	assert_eq(shell.flow, GameShell.Flow.HOST_LOST)
	assert_true(fade.is_dark(), "the run darkens behind it")
	var lost: HostLostScreen = shell.host_lost_screen
	assert_gt(lost.layer, fade.layer, "it is in plain sight")
	watch_signals(lost)
	await wait_process_frames(2)
	get_viewport().push_input(_key(KEY_ENTER, true))
	get_viewport().push_input(_key(KEY_ENTER, false))
	assert_signal_emitted(lost, "back_requested", "and its button works at once")


# --- The breath (ui-shell "Fade at the run's end", "Screen fade") ---


func test_a_death_is_held_for_a_breath_before_the_dark() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	var tuning: FadeTuning = fade.tuning
	_start(shell)
	_run(fade, _page_s(fade))
	watch_signals(fade)
	_kill(shell.session.body(1))
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the summary is up at once, as before")
	assert_signal_emit_count(fade, "breath_held", 1)
	var one_step: float = 1.0 / ScreenFade.SHADE_STEPS
	assert_almost_eq(fade.shade.color.a, one_step, 0.001, "a step dimmer from the first frame")
	_run(fade, tuning.breath_s - STEP_S)
	assert_almost_eq(fade.shade.color.a, one_step, 0.001, "and no darker while the breath is held")
	_run(fade, STEP_S + tuning.ending_out_s)
	assert_true(fade.is_opaque(), "then the dark falls")
	_run(fade, tuning.bare_hold_s + tuning.in_s)
	assert_false(fade.is_busy(), "and clears on the summary")
	var whole: float = tuning.breath_s + tuning.ending_out_s + tuning.bare_hold_s + tuning.in_s
	assert_almost_eq(whole, 1.7, 0.001)
	assert_lte(whole, 2.0, "within the 2 seconds a run's end has")
	assert_gt(tuning.ending_out_s, tuning.out_s, "slower than a walk to the next island")


func test_a_press_skips_the_breath() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	_kill(shell.session.body(1))
	_run(fade, 0.1)
	assert_false(fade.skip(), "not the press already under way")
	_run(fade, 0.2)
	assert_true(fade.skip())
	_run(fade, fade.tuning.skip_in_s)
	assert_false(fade.is_busy())


func test_a_death_on_a_fade_already_falling_takes_no_breath() -> void:
	var fade := FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	watch_signals(fade)
	fade.cover(Color.BLACK)
	_run(fade, fade.tuning.out_s / 2.0)
	var before: float = fade.alpha
	fade.cover_ending(Color.BLACK)
	assert_signal_not_emitted(fade, "breath_held")
	assert_almost_eq(fade.alpha, before, 0.001, "it goes on from where it was")
	_run(fade, fade.tuning.ending_out_s * (1.0 - before) + STEP_S)
	assert_true(fade.is_opaque())


# --- The dark closes on whoever fell last (ui-shell "Fade at the run's end") ---


# A shell in a run whose fade believes it is on a screen, and its player dead.
func _dead_in_view() -> GameShell:
	var shell := _shell()
	_start(shell)
	_run(shell.fade, _page_s(shell.fade))
	shell.fade.draws = true
	watch_signals(shell.fade)
	_kill(shell.session.body(1))
	return shell


func test_solo_the_dark_closes_round_whoever_fell() -> void:
	var shell := _dead_in_view()
	var fade: ScreenFade = shell.fade
	var tuning: FadeTuning = fade.tuning
	var summary := shell.screen as SummaryScreen
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the summary is up at once, as before")
	assert_eq(fade.phase, ScreenFade.Phase.CLOSE)
	assert_signal_emit_count(fade, "breath_held", 1)
	assert_eq(summary.modulate.a, 0.0, "and nobody sees it yet")
	assert_eq(fade._at, shell._middle_of(shell.session.body(1).get_instance_id()).round())
	assert_gt(fade.hole_px(), 360.0, "the whole picture stays in view")
	var drawn: Dictionary[float, bool] = {}
	var last: float = INF
	for i: int in roundi((tuning.still_s + tuning.close_s + tuning.rest_s) / STEP_S) - 1:
		fade.advance(STEP_S)
		assert_lte(fade.hole_px(), last, "it only ever closes")
		last = fade.hole_px()
		drawn[last] = true
	assert_eq(last, tuning.rest_px, "and rests on them")
	assert_lte(drawn.size(), ceili(tuning.close_s * ScreenFade.CIRCLE_HZ) + 1, "in whole pictures, 12 a second at most")
	_run(fade, tuning.shut_s + 2.0 * STEP_S)
	assert_eq(fade.phase, ScreenFade.Phase.HOLD, "shut")
	assert_eq(fade.shade.color.a, 1.0)
	assert_eq(fade.hole_px(), -1.0)
	_run(fade, tuning.bare_hold_s + STEP_S)
	assert_eq(summary.modulate.a, 1.0, "the summary comes up out of it")
	_run(fade, tuning.in_s + STEP_S)
	assert_false(fade.is_busy())
	assert_lte(tuning.still_s + tuning.close_s + tuning.rest_s + tuning.shut_s + tuning.bare_hold_s + tuning.in_s, 3.0)


func test_solo_the_boss_bar_goes_and_nothing_is_pressed_unseen_whoever_holds_the_shell() -> void:
	# A shell that turns no pages still closes on whoever fell when it draws.
	var shell := _shell(false)
	_start(shell)
	shell.fade.draws = true
	var bar := BossBar.new()
	shell.session.add_child(bar)
	bar.set_process(false)
	_kill(shell.session.body(1))
	assert_eq(shell.fade.phase, ScreenFade.Phase.CLOSE)
	assert_false(bar.visible, "the dark does not cut the boss's bar in two")
	now_s = 1.0
	assert_false((shell.screen as SummaryScreen).accepts_presses(), "nobody has seen its buttons yet")


func test_a_press_skips_the_circle_but_not_the_last_moment() -> void:
	var shell := _dead_in_view()
	var fade: ScreenFade = shell.fade
	var summary := shell.screen as SummaryScreen
	_run(fade, fade.tuning.still_s - STEP_S)
	assert_false(fade.skip(), "hands are still fighting")
	_run(fade, 2.0 * STEP_S)
	now_s = 10.0
	assert_true(fade.skip())
	assert_eq(summary.modulate.a, 1.0)
	_run(fade, fade.tuning.skip_in_s)
	assert_false(fade.is_busy())
	assert_false(summary.accepts_presses(), "the press that skipped it picks nothing")
	now_s += SummaryScreen.ACCEPT_DELAY_S
	assert_true(summary.accepts_presses())


func test_out_of_the_picture_it_is_the_breath_and_a_new_fade_shuts_the_circle() -> void:
	var fade := FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	fade.draws = true
	for gone: Vector2 in [Vector2.INF, Vector2(-40.0, 100.0)] as Array[Vector2]:
		fade.close_on(Color.BLACK, func() -> Vector2: return gone)
		assert_eq(fade.phase, ScreenFade.Phase.OUT)
		fade._finish()
	var at: Array[Vector2] = [Vector2(100.0, 100.0)]
	fade.close_on(Color.BLACK, func() -> Vector2: return at[0])
	at[0] = Vector2(120.0, 100.0)
	_run(fade, STEP_S)
	assert_eq(fade._at, Vector2(120.0, 100.0), "it follows a swimmer who drifts")
	at[0] = Vector2.INF
	_run(fade, STEP_S)
	assert_eq(fade._at, Vector2(120.0, 100.0), "and stays where they were last seen")
	fade.cover(Color.BLACK)
	assert_true(fade.is_opaque(), "a page asked for meanwhile finds it dark")


func test_the_cross_is_planted_once_the_dark_has_shut() -> void:
	var shell := _dead_in_view()
	var keeper := AnimoPlaces.of(shell.session)
	assert_eq(keeper.crosses.size(), 1, "it stands from the first frame, for whoever asks")
	if keeper.crosses.is_empty():
		return
	var cross: AnimoPlace = keeper.crosses[0]
	var look := cross.get_node(NodePath(StructureLook.NODE_NAME)) as Node2D
	var rise: CrossRise = null
	for child: Node in cross.get_children():
		rise = child as CrossRise if child is CrossRise else rise
	assert_not_null(rise)
	if rise == null:
		return
	rise.set_process(false)
	assert_false(look.visible, "but not over the body in the frame they die")
	var tuning: FadeTuning = shell.fade.tuning
	assert_gt(CrossRise.AFTER_S, tuning.still_s + tuning.close_s + tuning.rest_s + tuning.shut_s)
	rise.step(CrossRise.AFTER_S + 0.01)
	assert_true(look.visible)
	assert_lt(look.position.y, rise.foot.y, "it comes from above")
	rise.step(0.25)
	assert_eq(look.position, rise.foot, "into the sand")
	assert_eq((cross.position + rise.foot).round(), (shell.session.body(1).position + CrossRise.BEHIND).round(), "at their back and not through them")
	assert_true(cross.y_sort_enabled, "and among the bodies it counts from there")
	rise.step(1.0)
	assert_true(rise.is_queued_for_deletion())


func test_a_cross_from_before_you_came_stands_already() -> void:
	var shell := _dead_in_view()
	var body := shell.session.body(1)
	var keeper := AnimoPlaces.of(shell.session)
	var cross: AnimoPlace = keeper._raise(body.position, &"", AnimoPlaces.CrossKind.FALLEN, false)
	var look := cross.get_node(NodePath(StructureLook.NODE_NAME)) as Node2D
	assert_true(look.visible, "it is not planted again")
	assert_eq(look.position, CrossRise.BEHIND, "and stands at their back like the others")
	assert_eq(cross.get_children().filter(func(child: Node) -> bool: return child is CrossRise and not child.is_queued_for_deletion()).size(), 0, "with no dust")


func test_a_fade_that_covers_again_takes_the_still_it_finds() -> void:
	var fade: ScreenFade = _shell().fade
	fade.cover(Color.BLACK)
	_run(fade, fade.tuning.out_s + fade.tuning.bare_hold_s + fade.tuning.in_s * 0.5)
	assert_eq(fade.phase, ScreenFade.Phase.IN)
	var seen: float = fade.shade.color.a
	fade.cover(Color.BLACK)
	# What a display would have done: the still has the shade of its frame on it.
	fade._still_alpha = seen
	fade._draw_state()
	assert_almost_eq(fade.shade.color.a, 0.0, 0.01, "no darker than it was")
	_run(fade, fade.tuning.out_s * 0.5 + STEP_S)
	assert_true(fade.is_opaque())
	assert_eq(fade.shade.color.a, 1.0, "and covered in the end")
	assert_eq(fade._still_alpha, 0.0)


func test_the_shade_goes_over_in_eight_even_steps() -> void:
	var fade := FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	fade.cover(Color.BLACK)
	var shown: Array[float] = []
	for _step: int in 200:
		fade.advance(0.005)
		if not shown.has(fade.shade.color.a):
			shown.append(fade.shade.color.a)
	for alpha: float in shown:
		assert_almost_eq(alpha * 8.0, roundf(alpha * 8.0), 0.0001)
	assert_eq(shown.size(), 9, "clear, covered and the seven between")


# --- The summary and the landing card ---


func test_no_button_of_the_summary_takes_a_press_in_the_dark() -> void:
	var shell := _shell()
	var fade: ScreenFade = shell.fade
	_start(shell)
	_run(fade, _page_s(fade))
	_kill(shell.session.body(1))
	var summary := shell.screen as SummaryScreen
	_run(fade, 1.0)
	now_s = 1.0
	assert_true(fade.is_dark())
	assert_false(summary.accepts_presses(), "its 0.8 s are over, but nobody has seen it")
	# Whoever dies walking is still pushing.
	await wait_process_frames(2)
	assert_same(get_viewport().gui_get_focus_owner(), summary.restart_button)
	for keycode: Key in [KEY_RIGHT, KEY_LEFT, KEY_TAB, KEY_DOWN]:
		get_viewport().push_input(_key(keycode, true))
		get_viewport().push_input(_key(keycode, false))
		assert_same(get_viewport().gui_get_focus_owner(), summary.restart_button, "%s in the dark moves nothing" % OS.get_keycode_string(keycode))
	assert_eq(summary.scroll.scroll_vertical, 0, "nor the list")
	_run(fade, 0.35)
	assert_false(fade.is_dark())
	assert_true(summary.accepts_presses(), "it takes them as it comes up")


# The one a guest is shown when the run they lost their line to is over for them.
func test_the_summary_of_a_run_cut_short_waits_for_the_dark_too() -> void:
	var shell := _shell()
	var made := RunSummary.new()
	made.entries = [{"name": "Yuni", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": 1, "route": "", "route_id": &""}] as Array[Dictionary]
	shell._cut = made
	shell._cut_perfil = Perfil.load_from(Perfil.path_beside(settings_path))
	shell.fade.cover(Color.BLACK)
	shell._show_cut()
	var summary := shell.screen as SummaryScreen
	now_s += 1.0
	assert_true(shell.fade.is_dark())
	assert_false(summary.accepts_presses(), "nobody has seen it")
	assert_true(summary.turn_page.is_valid())


func _landed() -> RunSummary:
	var made := RunSummary.new()
	made.landed = true
	made.ending = true
	made.ending_id = DataEnums.Ending.TODOS
	made.entries = [{"name": "Yuni", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": 1, "route": "Balsa", "route_id": &"raft"}] as Array[Dictionary]
	made.looks[1] = {"slot": 0, "pinta": ""}
	made.ending_pages = [{"header": "", "text": "Todos."}, {"header": "", "text": "Uno."}, {"header": "", "text": "Dos."}, {"header": "", "text": "Tres."}] as Array[Dictionary]
	made.libreta = [{"header": "Día 1", "text": "Salimos."}] as Array[Dictionary]
	return made


func test_the_landing_card_waits_for_the_white_and_turns_a_page_to_the_totals() -> void:
	var summary := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(summary)
	summary.clock = func() -> float: return now_s
	summary.in_the_dark = func() -> bool: return dark
	summary.turn_page = func() -> void: pages_turned += 1
	dark = true
	summary.show_summary(_landed(), "Otra vez", 1)
	var card: LibretaEnding = summary.ending
	assert_not_null(card)
	card._process(10.0)
	assert_eq(card.shown_count(), 1, "not one line passes in the dark")
	card.skip()
	assert_eq(card.shown_count(), 1, "nor does a press turn one")
	dark = false
	card._process(10.0)
	assert_gt(card.shown_count(), 1, "it reads on once it is seen")
	for _page: int in 10:
		if summary.ending == null:
			break
		card.advance(20.0)
	assert_null(summary.ending, "the card is read")
	assert_eq(pages_turned, 1, "a page between the card and the totals")
	assert_true(summary.panel.visible)


func _drawn(id: StringName) -> EndingPicture:
	var made := EndingPicture.for_album(id, "", GameState.content)
	add_child_autofree(made)
	return made


func test_the_people_of_an_ending_breathe_out_of_step() -> void:
	var picture := _drawn(&"ending_todos")
	var life := EndingLife.give(picture)
	life.set_process(false)
	var people: Array[Dictionary] = life._people
	assert_eq(people.size(), picture.figures().size(), "each of them")
	assert_gt(people.size(), 1)
	var still: Texture2D = people[0]["still"]
	var tall: Texture2D = people[0]["other"]
	assert_eq(tall.get_size(), still.get_size() + Vector2(0.0, 1.0), "a breath is one pixel")
	var together: int = 0
	var up: int = 0
	for step: int in 180:
		life.show_at(step * 0.05)
		var first: Sprite2D = people[0]["sprite"]
		var second: Sprite2D = people[1]["sprite"]
		up += int(first.texture == tall)
		together += int((first.texture == tall) == (second.texture == people[1]["other"]))
	assert_between(up, 80, 100, "half the time in, half out")
	assert_lt(together, 130, "and not in unison")


func test_the_lamps_of_the_true_coast_burn_steady() -> void:
	# On the last crossing the ones that flicker are the false ones (tres-luces): this picture comes right after it.
	var picture := _drawn(&"ending_se_quedaron")
	var life := EndingLife.give(picture)
	life.set_process(false)
	var layer: Node = picture.get_node_or_null(NodePath(EndingPicture.LAMPS_NAME))
	assert_not_null(layer, "it has a coast with lamps")
	var lamps := layer.get_child(0) as EndingPicture.Lamps
	var drawn: Array[int] = [0]
	lamps.draw.connect(func() -> void: drawn[0] += 1)
	await wait_process_frames(3)
	drawn[0] = 0
	for step: int in 20:
		life.show_at(step * 0.1)
		await wait_process_frames(1)
	assert_eq(drawn[0], 0, "nothing about them changes")


func test_a_gull_crosses_by_day_and_sleeps_at_night() -> void:
	var life := EndingLife.give(_drawn(&"ending_todos"))
	life.set_process(false)
	watch_signals(life)
	assert_not_null(life._gull)
	life.show_at(0.5)
	assert_false(life._gull.visible, "not at once")
	var last: float = -INF
	for step: int in 60:
		life.show_at(EndingLife.GULL_FIRST_S + step * 0.1)
		if not life._gull.visible:
			continue
		assert_eq(life._gull.position, life._gull.position.round(), "whole pixels")
		assert_gt(life._gull.position.x, last, "one way")
		last = life._gull.position.x
	assert_gt(last, EndingArtData.VIEW.x, "all the way across")
	assert_signal_emit_count(life, "gull_crossed", 1)
	assert_gt(EndingLife.gull_x(1, 0.0), EndingLife.gull_x(1, 1.0), "the next one comes back")
	var night := EndingLife.give(_drawn(&"ending_devuelto"))
	assert_null(night._gull)
	assert_false(night._afloat.is_empty(), "but the cutter's deck rides the swell")


func test_the_landing_card_lives_and_an_album_stamp_does_not() -> void:
	var stamp := STAMP_SCENE.instantiate() as EndingStamp
	add_child_autofree(stamp)
	stamp.show_ending(&"ending_todos", true)
	assert_not_null(stamp.picture())
	assert_null(stamp.picture().get_node_or_null(NodePath(EndingLife.NODE_NAME)), "a photo is still")
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(card)
	card.set_process(false)
	var pages: Array[Dictionary] = [{"header": "", "text": "Todos."}, {"header": "", "text": "Uno."}, {"header": "", "text": "Dos."}]
	card.play(pages, 3, EndingPicture.for_album(&"ending_todos", "", GameState.content))
	assert_not_null(card.picture.get_node_or_null(NodePath(EndingLife.NODE_NAME)))


func test_the_captions_arrive_one_after_another() -> void:
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(card)
	card.set_process(false)
	watch_signals(card)
	var pages: Array[Dictionary] = []
	for text: String in ["Todos.", "Uno.", "Dos.", "Tres.", "Cuatro."]:
		pages.append({"header": "", "text": text})
	card.play(pages, 5, EndingPicture.for_album(&"ending_todos", "", GameState.content))
	await wait_process_frames(2)
	for _page: int in 2:
		card.advance(LibretaEnding.ACCEPT_DELAY_S)
		card.skip()
		await wait_seconds(0.3)
	var second := card._scene_lines.get_child(1) as Control
	var drawn_at: float = second.global_position.y + HudPop.offset_of(card.caption).y
	card.skip()
	var fresh := card._scene_lines.get_child(1) as Control
	assert_eq(HudPop.offset_of(fresh), Vector2(0.0, 4.0), "the new line comes from 4 px under its place")
	assert_lt((fresh.get_child(0) as CanvasItem).self_modulate.a, 1.0, "and faint")
	await get_tree().process_frame
	var walked: float = second.global_position.y + HudPop.offset_of(second).y + HudPop.offset_of(card.caption).y
	assert_between(walked, second.global_position.y, drawn_at, "the one before is between its two places")
	await wait_seconds(0.2)
	for line: Control in [second, fresh, card.caption] as Array[Control]:
		assert_eq(HudPop.offset_of(line), Vector2.ZERO, "all at rest within 0.15 s")
	assert_eq((fresh.get_child(0) as CanvasItem).self_modulate.a, 1.0)
	assert_signal_emit_count(card, "line_written", 4)


func test_the_caption_leaves_over_the_picture_as_the_card_slides_in() -> void:
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(card)
	card.set_process(false)
	var pages: Array[Dictionary] = [{"header": "", "text": "Todos."}, {"header": "", "text": "Uno."}, {"header": "Día 1", "text": "Salimos con la luna de testigo."}]
	card.play(pages, 2, EndingPicture.for_album(&"ending_todos", "", GameState.content))
	await wait_process_frames(2)
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	card.skip()
	await wait_seconds(0.3)
	card.skip()
	await get_tree().process_frame
	assert_false(card.caption.visible, "the caption is gone at once")
	var copy := card.get_child(card.get_child_count(true) - 1, true) as Control
	assert_true(copy != null and copy.get_child(copy.get_child_count() - 1) is HudGhost, "its copy lies over the picture, or nobody sees it leave")
	assert_gt(HudPop.offset_of(card._book).y, 0.0, "the card slides up into its place")
	await wait_seconds(0.3)
	assert_eq(HudPop.offset_of(card._book), Vector2.ZERO)
	assert_false(is_instance_valid(copy) and copy.is_inside_tree(), "and nothing is left behind")


func test_the_libretas_days_come_in_one_by_one_and_a_full_leaf_turns() -> void:
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(card)
	card.set_process(false)
	var pages: Array[Dictionary] = []
	watch_signals(card)
	for day: int in 40:
		pages.append({"header": "Día %d" % (day + 1), "text": "Otro día de sol y de remo, y la costa que no aparece."})
	card.play(pages)
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	var was: Control = null
	var turned: bool = false
	for _page: int in 39:
		was = card._left.get_child(0) as Control
		card.skip()
		if card._left.get_child(0) != was:
			turned = true
			break
	assert_true(turned, "both leaves were full")
	assert_eq(card._left.get_child_count(), 1, "the writing goes on at the top of a clean pair at once")
	var fresh := card._left.get_child(0) as Control
	assert_eq(HudPop.offset_of(fresh), Vector2(0.0, 4.0), "its line comes in as every other does")
	assert_signal_emit_count(card, "leaf_turned", 1)
	await wait_seconds(0.3)
	assert_eq(HudPop.offset_of(fresh), Vector2.ZERO)


func test_a_leaf_uncovers_the_new_page_from_right_to_left_and_back() -> void:
	var page := Control.new()
	add_child_autofree(page)
	var sheet := ColorRect.new()
	sheet.position = Vector2(30.0, 6.0)
	sheet.size = Vector2(140.0, 50.0)
	page.add_child(sheet)
	assert_null(LeafTurn.play(sheet), "nothing on a display that draws nothing")
	var still := GradientTexture2D.new()
	for back: bool in [false, true]:
		var leaf := LeafTurn.turn(sheet, still, back)
		leaf.set_process(false)
		assert_eq(Rect2(leaf.position, leaf.size), Rect2(sheet.position, sheet.size))
		assert_eq(leaf.mouse_filter, Control.MOUSE_FILTER_IGNORE, "it takes no press")
		assert_eq(page.get_child_count(), 1, "and no count of the page sees it")
		var edges: Array[float] = [leaf.edge_px()]
		for _step: int in LeafTurn.STEPS - 1:
			leaf.step(LeafTurn.STEP_S)
			edges.append(leaf.edge_px())
		var steps: Array[float] = [20.0, 40.0, 60.0, 80.0, 100.0, 120.0]
		if not back:
			steps.reverse()
		assert_eq(edges, steps)
		leaf.step(LeafTurn.STEP_S)
		assert_true(leaf.is_queued_for_deletion(), "over in 0.3 s")
	var first := LeafTurn.turn(sheet, still)
	LeafTurn.turn(sheet, still)
	assert_true(first.is_queued_for_deletion(), "one at a time")


# --- La captura (guardacostas-stealth "Capture staging") ---


func _capture(shell: GameShell) -> CaptureScene:
	var body := shell.session.body(1)
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var keeper := CaptureScene.of(shell.session)
	CaptureRules.capture(body, body, patrol)
	keeper.on_captured(body, null)
	return keeper


func test_the_hud_leaves_a_solo_capture_in_steps_and_comes_back() -> void:
	var shell := _shell(false)
	_start(shell)
	await wait_physics_frames(2)
	var hud: RunHud = shell.hud
	hud.objective_row.modulate.a = 0.5
	hud.set_staged(true)
	hud._curtain.set_process(false)
	assert_true(hud.is_staged_hidden(hud.meters), "hidden at once to everything that asks")
	var seen: Array[float] = [hud.meters.modulate.a]
	for _step: int in 3:
		hud._curtain.step(HudCurtain.STEP_S)
		seen.append(hud.meters.modulate.a)
	assert_eq(seen, [0.75, 0.5, 0.25, 0.0] as Array[float])
	assert_eq(hud.objective_row.modulate.a, 0.0)
	hud.set_staged(false)
	hud._curtain.set_process(false)
	assert_false(hud.is_staged_hidden(hud.meters), "back at once too")
	seen = [hud.meters.modulate.a]
	for _step: int in 3:
		hud._curtain.step(HudCurtain.STEP_S)
		seen.append(hud.meters.modulate.a)
	assert_eq(seen, [0.25, 0.5, 0.75, 1.0] as Array[float])
	assert_almost_eq(hud.objective_row.modulate.a, 0.5, 0.001, "each with the alpha it had")
	assert_true(hud._staged_alpha.is_empty())
	assert_false(hud._curtain.is_processing(), "at rest it does not run")


func test_a_piece_freed_behind_the_curtain_does_no_harm() -> void:
	var shell := _shell(false)
	_start(shell)
	var passing := Control.new()
	shell.hud.add_child(passing)
	shell.hud.set_staged(true)
	passing.free()
	shell.hud._curtain.step(1.0)
	shell.hud.set_staged(false)
	shell.hud._curtain.step(1.0)
	assert_eq(shell.hud.meters.modulate.a, 1.0)


func test_a_solo_captures_bars_ease_and_its_card_comes_up_with_them() -> void:
	var shell := _shell(false)
	_start(shell)
	await wait_physics_frames(2)
	var strip: InventoryStrip = shell.hud.strip
	assert_true(strip.visible)
	var leaving: Array[Vector2] = []
	shell.hud.child_entered_tree.connect(func(child: Node) -> void:
		if String(child.name).contains("HudGhost"):
			leaving.append((child as Control).size))
	var panel: ScenePanel = shell.hud.scene_panel
	var keeper := _capture(shell)
	assert_true(await wait_until(func() -> bool: return keeper.playing, 2.0))
	await wait_process_frames(2)
	assert_false(strip.visible, "the strip is gone with its balsero")
	assert_eq(leaving.size(), 1, "and one copy of it goes down with the rest")
	assert_true(await wait_until(func() -> bool: return panel.visible, 2.0), "the card is up")
	panel._come_or_go()
	assert_false(panel.visible, "it goes in one frame")
	panel._come_or_go()
	assert_true(panel.visible, "and comes in one")
	assert_eq(HudPop.offset_of(panel), Vector2(0.0, 4.0), "drawn 4 px down, on its way up with the bar")
	var stage: CaptureStage = shell.hud.capture_stage
	stage._process(0.0)
	stage.bars_in = 0.0
	var heights: Array[float] = []
	for _step: int in 10:
		stage.tick(CaptureStage.SLIDE_S / 10.0)
		heights.append(stage.bar_rects()[0].size.y)
	for index: int in range(1, heights.size()):
		assert_gte(heights[index], heights[index - 1])
		assert_eq(heights[index], roundf(heights[index]), "whole pixels")
	assert_gt(heights[4], CaptureStage.BAR_PX * 0.6, "most of the way by half its time")
	assert_eq(heights[9], CaptureStage.BAR_PX, "in when it always was")
	while keeper.playing:
		keeper.skip()
	panel.step(0.0)
	assert_false(panel.visible, "the card is gone at once at the end")


func test_a_portrait_talks_while_its_line_is_written() -> void:
	var line: String = "No me mires así. Yo también tengo familia."
	var moves: int = 0
	var last: float = 0.0
	for step: int in 60:
		var elapsed: float = step * 0.03
		var shown: int = mini(floori(elapsed * CaptureScene.REVEAL_CHARS_PER_S), line.length())
		var up: float = PortraitTalk.up_px(line, shown, elapsed)
		assert_true(up == 0.0 or up == 1.0, "a pixel, no more")
		moves += int(up != last)
		last = up
		if shown >= line.length():
			assert_eq(up, 0.0, "still when the line is whole")
	assert_gt(moves, 3)
	var pause: int = line.find(".") + 1
	assert_true(PortraitTalk.rests(line, pause), "it rests at a full stop")
	assert_true(PortraitTalk.rests(line, pause + PortraitTalk.REST_CHARS - 1))
	assert_false(PortraitTalk.rests(line, pause + PortraitTalk.REST_CHARS))
	assert_false(PortraitTalk.rests(line, 0))
	var portrait := TextureRect.new()
	add_child_autofree(portrait)
	portrait.size = Vector2(32.0, 32.0)
	PortraitTalk.show_on(portrait, line, 5, 1.0 / PortraitTalk.BOB_FPS)
	assert_eq(portrait.offset_transform_position, Vector2(0.0, -1.0))
	assert_eq(portrait.get_global_rect(), Rect2(Vector2.ZERO, Vector2(32.0, 32.0)), "its place never moves")
