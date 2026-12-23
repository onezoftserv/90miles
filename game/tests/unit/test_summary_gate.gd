extends GutTest
## endings-progression "No skipping the summary" (menu-clarity design D5): for 0.8 s after the run
## summary shows, no press of the keyboard, gamepad or mouse reaches its buttons, and nothing pressed
## meanwhile is kept for later. Solo, offline; the clock is injected, so no test waits on the wall
## clock.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")

var now_s: float = 0.0


func _screen() -> SummaryScreen:
	now_s = 0.0
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.clock = func() -> float: return now_s
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "", "line_id": &"", "peer": 1}] as Array[Dictionary]
	screen.show_summary(made, "Otra vez", 1)
	return screen


func _accept(pressed: bool) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = &"ui_accept"
	event.pressed = pressed
	return event


func test_a_held_a_button_let_go_at_0_3_s_picks_nothing() -> void:
	var screen := _screen()
	watch_signals(screen)
	await wait_process_frames(1)
	assert_eq(get_viewport().gui_get_focus_owner(), screen.restart_button, "Otra vez has the focus")
	now_s = 0.3
	get_viewport().push_input(_accept(true))
	get_viewport().push_input(_accept(false))
	screen.restart_button.pressed.emit()
	assert_signal_not_emitted(screen, "restart_requested", "nothing is picked")
	assert_signal_not_emitted(screen, "home_requested")
	assert_eq(get_viewport().gui_get_focus_owner(), screen.restart_button, "and Otra vez keeps the focus")
	now_s = 1.0
	await wait_process_frames(1)
	assert_signal_not_emitted(screen, "restart_requested", "a dropped press is not kept for later")


func test_after_the_delay_enter_starts_again() -> void:
	var screen := _screen()
	watch_signals(screen)
	now_s = 1.0
	await wait_process_frames(1)
	assert_true(screen.accepts_presses())
	screen.restart_button.pressed.emit()
	assert_signal_emitted(screen, "restart_requested")


func test_the_pointer_passes_through_the_buttons_during_the_gate() -> void:
	var screen := _screen()
	now_s = 0.3
	await wait_process_frames(1)
	assert_eq(screen.restart_button.mouse_filter, Control.MOUSE_FILTER_IGNORE, "a click inside the gate is dropped")
	assert_eq(screen.home_button.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	now_s = 0.9
	await wait_process_frames(1)
	assert_eq(screen.restart_button.mouse_filter, Control.MOUSE_FILTER_STOP, "the pointer works after it")
	assert_eq(screen.home_button.mouse_filter, Control.MOUSE_FILTER_STOP)


## siempre-a-la-vista: whoever presses in rhythm, as on the landing card, sees every prize before a run starts.
func test_a_press_while_the_prizes_come_shows_them_all_and_starts_nothing() -> void:
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "", "line_id": &"", "peer": 1}] as Array[Dictionary]
	for ending: String in ["Solo", "Todos", "Devuelto", "El Niño"]:
		made.prizes.append(RunPrize.ending(&"ending_solo", ending, 1, 6))
	var screen := _screen()
	screen.show_summary(made, "Otra vez", 1)
	await wait_process_frames(1)
	screen.set_process(false)
	watch_signals(screen)
	now_s = 1.0
	# 2026-12-23, change cada-cosa-a-su-hora: the first comes once the bells of the death have rung out.
	for tenth: int in roundi(SummaryScreen.BELLS_S * 10.0) + 1:
		if screen.prizes_shown() == 0:
			screen.step_prizes(0.1)
	assert_between(screen.prizes_shown(), 1, 3, "some are still to come")
	get_viewport().push_input(_accept(true))
	get_viewport().push_input(_accept(false))
	assert_signal_not_emitted(screen, "restart_requested")
	assert_eq(screen.prizes_shown(), 4, "all out")
	now_s = 1.7
	get_viewport().push_input(_accept(true))
	get_viewport().push_input(_accept(false))
	assert_signal_not_emitted(screen, "restart_requested", "and the wait is a whole one")
	now_s = 1.8
	assert_true(screen.accepts_presses())
	get_viewport().push_input(_accept(true))
	get_viewport().push_input(_accept(false))
	assert_signal_emitted(screen, "restart_requested")


# On a phone "back" goes on to the title, and it waits like any other press.
func test_a_phones_back_shows_the_prizes_before_it_leaves() -> void:
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "", "line_id": &"", "peer": 1}] as Array[Dictionary]
	for ending: String in ["Solo", "Todos", "Devuelto", "El Niño"]:
		made.prizes.append(RunPrize.ending(&"ending_solo", ending, 1, 6))
	var screen := _screen()
	screen.show_summary(made, "Otra vez", 1)
	await wait_process_frames(1)
	screen.set_process(false)
	watch_signals(screen)
	var back := InputEventAction.new()
	back.action = &"ui_cancel"
	back.pressed = true
	var touched: bool = TouchNames.on
	TouchNames.on = true
	screen._unhandled_input(back)
	assert_eq(screen.prizes_shown(), 0, "too soon for anything")
	now_s = 1.0
	screen.step_prizes(1.0)
	screen._unhandled_input(back)
	assert_eq(screen.prizes_shown(), 4)
	assert_signal_not_emitted(screen, "home_requested")
	now_s = 1.9
	screen._unhandled_input(back)
	assert_signal_emitted(screen, "home_requested")
	TouchNames.on = touched


func test_the_wheel_scrolls_the_list_during_the_gate() -> void:
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "", "line_id": &"", "peer": 1}] as Array[Dictionary]
	for day: int in 30:
		made.libreta.append({"header": "Día %d" % day, "text": "Una línea."})
	var screen := _screen()
	# A picture of its own: GUT's window covers the test runner's.
	var view := SubViewport.new()
	view.size = Vector2i(640, 360)
	add_child_autofree(view)
	screen.reparent(view)
	screen.show_summary(made, "Otra vez", 1)
	await wait_process_frames(3)
	assert_false(screen.accepts_presses())
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = screen.scroll.get_global_rect().get_center()
	wheel.global_position = wheel.position
	view.push_input(wheel, true)
	await wait_process_frames(3)
	assert_gt(screen.scroll.scroll_vertical, 0)


func test_the_gate_waits_for_the_fade_to_clear() -> void:
	var screen := _screen()
	var fade := (load("res://scenes/shell/screen_fade.tscn") as PackedScene).instantiate() as ScreenFade
	screen.add_child(fade)
	fade.fade_out(Color.BLACK, 0.0)
	now_s = 5.0
	watch_signals(screen)
	await wait_process_frames(2)
	fade.fade_in(0.0)
	assert_false(fade.is_busy())
	get_viewport().push_input(_accept(true))
	get_viewport().push_input(_accept(false))
	assert_signal_not_emitted(screen, "restart_requested", "the picture has just cleared")
	await wait_seconds(SummaryScreen.ACCEPT_DELAY_S + 0.2)
	get_viewport().push_input(_accept(true))
	get_viewport().push_input(_accept(false))
	assert_signal_emitted(screen, "restart_requested")


func test_the_gate_is_0_8_s() -> void:
	assert_eq(SummaryScreen.ACCEPT_DELAY_S, 0.8)
	var screen := _screen()
	now_s = 0.79
	assert_false(screen.accepts_presses())
	now_s = 0.8
	assert_true(screen.accepts_presses())
