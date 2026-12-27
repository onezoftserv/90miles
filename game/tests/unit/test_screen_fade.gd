extends GutTest
## travel-fade "Screen fade": the fade layer by itself, driven by `advance` (no shell, no run).
## The threshold's times and colours are data; a press skips it; a caller can hold it and clear it;
## and it never stays covered past the safety time, whatever the caller does.

const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const STEP_S: float = 0.05

var fade: ScreenFade
var cleared: Array[int] = []
var timed_out: Array[int] = []
var covered: Array[int] = []


func before_each() -> void:
	cleared.clear()
	timed_out.clear()
	covered.clear()
	fade = FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	# The test is the clock.
	fade.set_process(false)
	fade.cleared.connect(func() -> void: cleared.append(1))
	fade.timed_out.connect(func() -> void: timed_out.append(1))
	fade.covered.connect(func() -> void: covered.append(1))


func after_each() -> void:
	HurtCues.reduce_flashes = false
	get_tree().paused = false


# Steps the fade for `seconds` in frames of STEP_S.
func _run(seconds: float) -> void:
	var steps: int = roundi(seconds / STEP_S)
	for _step: int in steps:
		fade.advance(STEP_S)


func test_the_numbers_are_data_and_short() -> void:
	var tuning := load("res://resources/fade_tuning.tres") as FadeTuning
	assert_not_null(tuning)
	assert_eq(fade.tuning, tuning, "the fade reads the data file")
	assert_almost_eq(tuning.out_s, 0.4, 0.001)
	assert_almost_eq(tuning.in_s, 0.4, 0.001)
	assert_almost_eq(tuning.line_hold_s, 1.5, 0.001)
	assert_lt(tuning.bare_hold_s, tuning.line_hold_s)
	assert_gt(tuning.safety_s, tuning.out_s + tuning.line_hold_s + tuning.in_s, "a whole threshold fits in the safety time")
	assert_eq(tuning.travel_color, Color.BLACK)
	assert_eq(tuning.landing_color, Color.WHITE)
	assert_eq(tuning.ending_color, Color.BLACK)


func test_clear_and_out_of_the_way_until_asked() -> void:
	assert_false(fade.is_busy())
	assert_false(fade.visible, "nothing is drawn")
	assert_eq(fade.shade.color.a, 0.0)
	for node: Node in fade.get_children():
		assert_eq((node as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s never takes the mouse" % node.name)
	assert_lt(fade.layer, 9, "under the run menu")
	assert_gt(fade.layer, 5, "over the HUD and the screens")


func test_a_cover_goes_out_holds_and_comes_back_by_itself() -> void:
	fade.cover(Color.BLACK)
	assert_true(fade.is_busy())
	assert_true(fade.visible)
	assert_eq(fade.phase, ScreenFade.Phase.OUT)
	_run(0.2)
	assert_almost_eq(fade.alpha, 0.5, 0.01, "half way out at 0.2 s")
	assert_almost_eq(fade.shade.color.a, 0.5, 0.01)
	assert_false(fade.is_opaque())
	_run(0.2)
	assert_true(fade.is_opaque(), "covered at 0.4 s")
	assert_eq(fade.phase, ScreenFade.Phase.HOLD)
	assert_eq(covered.size(), 1)
	_run(fade.tuning.bare_hold_s)
	assert_eq(fade.phase, ScreenFade.Phase.IN, "with nothing to read the hold is the short one")
	_run(0.2)
	assert_almost_eq(fade.alpha, 0.5, 0.01, "half way in")
	_run(0.2)
	assert_false(fade.is_busy(), "clear again")
	assert_false(fade.visible)
	assert_eq(fade.alpha, 0.0)
	assert_eq(cleared.size(), 1)
	assert_eq(timed_out.size(), 0)


# por-encima-de-lo-dicho: 400 px fit all of the first line but "loose.".
func test_the_last_row_of_a_line_is_not_a_word_alone() -> void:
	for said: String in [
		"I counted the knots that are left. It's quicker than counting the ones that came loose.",
		"Llegamos, que no es poco.",
	]:
		fade.fade_out(Color.BLACK, 0.0)
		fade.fade_in(0.0)
		fade.cover(Color.BLACK)
		var text: Label = fade.text_label
		text.offset_left = 120.0
		text.offset_right = 520.0
		text.text = said
		var rows: int = text.get_line_count()
		fade.set_line("Día 2", said)
		assert_eq(text.get_line_count(), rows, "no more rows than before: %s" % said)
		assert_almost_eq(text.position.x + text.size.x / 2.0, 320.0, 1.0, "in the middle")
		if rows > 1:
			var last: Rect2 = text.get_character_bounds(said.length() - 1)
			var first_of_last: int = said.length() - 1
			while first_of_last > 0 and is_equal_approx(text.get_character_bounds(first_of_last - 1).position.y, last.position.y):
				first_of_last -= 1
			assert_gt(said.substr(first_of_last).split(" ", false).size(), 2, "the last row: %s" % said.substr(first_of_last))


# una-vuelta-mas: half way they stood over what somebody was still saying.
func test_the_words_wait_for_the_dark() -> void:
	fade.cover(Color.BLACK)
	fade.set_line("Día 2 · Milla 20", "Llegamos, que no es poco.")
	var seen_half_way: bool = false
	for _step: int in 60:
		_run(0.05)
		if fade.alpha < 0.7:
			seen_half_way = seen_half_way or fade.alpha > 0.2
			assert_eq(maxf(fade.text_label.modulate.a, fade.header_label.modulate.a), 0.0, "no words at %.2f" % fade.alpha)
	assert_true(seen_half_way)


func test_a_libreta_line_holds_the_cover_one_and_a_half_seconds() -> void:
	fade.cover(Color.BLACK)
	fade.set_line("Día 2 · Milla 20", "Llegamos, que no es poco.")
	assert_eq(fade.line_shown(), "Llegamos, que no es poco.")
	assert_eq(fade.header_label.text, "Día 2 · Milla 20")
	_run(0.4)
	assert_eq(fade.phase, ScreenFade.Phase.HOLD)
	assert_almost_eq(fade.text_label.modulate.a, 1.0, 0.001, "the line reads on the covered screen")
	_run(1.45)
	assert_eq(fade.phase, ScreenFade.Phase.HOLD, "still held at 1.45 s")
	_run(0.05)
	assert_eq(fade.phase, ScreenFade.Phase.IN, "it clears after 1.5 s")
	assert_eq(fade.line_shown(), "Llegamos, que no es poco.", "the line fades with the cover")
	_run(0.4)
	assert_false(fade.is_busy())
	assert_eq(fade.line_shown(), "")
	assert_eq(fade.text_label.text, "", "nothing left for the next fade")


func test_a_line_is_only_for_a_cover_under_way() -> void:
	fade.set_line("Día 1", "sin fundido")
	assert_eq(fade.text_label.text, "", "a clear screen shows no line")
	fade.fade_out(Color.BLACK, 0.0)
	fade.set_line("Día 1", "otro")
	assert_eq(fade.text_label.text, "", "a held fade is not a threshold")


func test_two_covers_in_a_row_are_one_fade() -> void:
	fade.cover(Color.BLACK)
	_run(0.2)
	fade.cover(Color.BLACK)
	assert_almost_eq(fade.alpha, 0.5, 0.01, "the second joins the first where it is")
	_run(0.2)
	assert_true(fade.is_opaque(), "and it is covered on time")
	fade.cover(Color.WHITE)
	assert_eq(fade.colour, Color.WHITE, "a cover while covered changes the colour")
	assert_eq(fade.phase, ScreenFade.Phase.HOLD)
	_run(fade.tuning.bare_hold_s + 0.2)
	assert_eq(fade.phase, ScreenFade.Phase.IN)
	fade.cover(Color.BLACK)
	assert_eq(fade.phase, ScreenFade.Phase.OUT, "a fade already clearing covers again")
	_run(1.5)
	assert_false(fade.is_busy())
	assert_eq(cleared.size(), 1, "one fade from start to end")


func test_a_press_skips_the_cover() -> void:
	fade.cover(Color.BLACK)
	fade.set_line("Día 2", "una línea")
	_run(0.1)
	assert_false(fade.skip(), "the press that was already under way skips nothing")
	_run(0.5)
	assert_eq(fade.phase, ScreenFade.Phase.HOLD)
	var press := InputEventKey.new()
	press.keycode = KEY_E
	press.pressed = true
	fade._input(press)
	assert_eq(fade.phase, ScreenFade.Phase.IN, "any key press clears it")
	assert_eq(fade.line_shown(), "")
	_run(fade.tuning.skip_in_s)
	assert_false(fade.is_busy(), "and quickly")


func test_a_release_or_an_echo_skips_nothing() -> void:
	fade.cover(Color.BLACK)
	fade.set_line("Día 2", "una línea")
	_run(0.6)
	var release := InputEventKey.new()
	release.keycode = KEY_E
	release.pressed = false
	fade._input(release)
	var echo := InputEventKey.new()
	echo.keycode = KEY_E
	echo.pressed = true
	echo.echo = true
	fade._input(echo)
	var move := InputEventMouseMotion.new()
	fade._input(move)
	assert_true(fade.is_opaque(), "still covered")


func test_fade_out_holds_until_fade_in() -> void:
	var night := Color(0.1, 0.12, 0.3)
	fade.fade_out(night, 1.0)
	assert_true(fade.is_busy())
	_run(0.5)
	assert_almost_eq(fade.alpha, 0.5, 0.01)
	assert_eq(fade.shade.color, Color(night, fade.alpha))
	_run(0.5)
	assert_true(fade.is_opaque())
	_run(2.0)
	assert_true(fade.is_opaque(), "it stays covered: the caller holds it")
	assert_false(fade.skip(), "a held fade is not the player's to skip")
	fade.fade_in(0.5)
	_run(0.25)
	assert_almost_eq(fade.alpha, 0.5, 0.01)
	_run(0.25)
	assert_false(fade.is_busy())
	assert_eq(cleared.size(), 1)
	assert_eq(timed_out.size(), 0)


func test_fade_out_and_in_at_once() -> void:
	fade.fade_out(Color.BLACK, 0.0)
	assert_true(fade.is_opaque())
	assert_eq(covered.size(), 1)
	fade.fade_in(0.0)
	assert_false(fade.is_busy())
	fade.fade_in(0.4)
	assert_false(fade.is_busy(), "clearing a clear screen is nothing")


func test_the_screen_never_stays_covered() -> void:
	fade.fade_out(Color.BLACK, 0.4)
	_run(fade.tuning.safety_s - 0.1)
	assert_true(fade.is_opaque(), "covered until the safety time")
	_run(0.1)
	assert_false(fade.is_busy(), "the fade cleared itself")
	assert_false(fade.visible)
	assert_eq(fade.shade.color.a, 0.0)
	assert_eq(timed_out.size(), 1)
	assert_eq(cleared.size(), 1)


func test_asking_again_for_a_held_fade_starts_the_safety_time_anew() -> void:
	fade.fade_out(Color.BLACK, 0.0)
	_run(4.0)
	fade.fade_out(Color.BLACK, 0.0)
	_run(4.0)
	assert_true(fade.is_opaque(), "a caller that keeps asking keeps it")
	_run(1.0)
	assert_false(fade.is_busy(), "and one that stops does not")
	assert_eq(timed_out.size(), 1)


func test_covers_asked_over_and_over_cannot_hold_the_screen() -> void:
	var elapsed: float = 0.0
	while elapsed < 6.0:
		fade.cover(Color.BLACK)
		fade.set_line("Día 2", "otra vez")
		_run(0.3)
		elapsed += 0.3
	assert_gt(timed_out.size(), 0, "the safety time is not started anew by a cover")


func test_one_long_frame_is_safe_and_does_not_swallow_the_fade() -> void:
	fade.cover(Color.BLACK)
	fade.advance(0.35)
	assert_almost_eq(fade.alpha, fade.tuning.max_step_s / fade.tuning.out_s, 0.001, "the frame that builds an island moves the fade one step")
	assert_true(fade.is_busy())
	fade.advance(60.0)
	assert_false(fade.is_busy(), "a frame longer than the safety time clears it")
	assert_eq(timed_out.size(), 1)


func test_it_runs_while_the_tree_is_paused() -> void:
	fade.set_process(true)
	fade.cover(Color.BLACK)
	get_tree().paused = true
	assert_true(fade.can_process(), "the run menu's pause does not stop a fade")
	get_tree().paused = false


func test_the_endings_colours() -> void:
	assert_eq(fade.ending_colour(true), Color.WHITE, "the landing is white")
	assert_eq(fade.ending_colour(false), Color.BLACK, "death and the cutter are black")
	HurtCues.reduce_flashes = true
	assert_eq(fade.ending_colour(true), fade.tuning.soft_landing_color, "no full-screen white with Reducir destellos")
	assert_lt(fade.ending_colour(true).get_luminance(), 0.6)
	assert_eq(fade.ending_colour(false), Color.BLACK)


func test_release_clears_only_a_held_fade() -> void:
	fade.cover(Color.BLACK)
	_run(0.2)
	fade.release()
	assert_true(fade.is_busy(), "a threshold finishes by itself")
	_run(2.0)
	assert_false(fade.is_busy())
	fade.fade_out(Color.BLACK, 0.0)
	fade.release()
	assert_false(fade.is_busy(), "a held fade goes with the run")


# Drawing only: the fade's script sends nothing, waits for nothing and pauses nothing.
func test_the_fade_cannot_touch_the_simulation() -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/shell/screen_fade.gd")
	var code: PackedStringArray = []
	for line: String in source.split("\n"):
		if not line.strip_edges().begins_with("#"):
			code.append(line)
	var body: String = "\n".join(code)
	for banned: String in ["rpc", "await", "paused =", "time_scale", "set_input_as_handled", "accept_event", "multiplayer", "NetManager", "WeatherManager"]:
		assert_false(body.contains(banned), "screen_fade.gd uses no %s" % banned)
