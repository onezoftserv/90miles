class_name ScreenFade
extends CanvasLayer
## travel-fade "Screen fade": this peer's fade over the whole picture, above the HUD and the
## screens and under the pause menu. It is drawing only. The game under it never waits more than a
## second for it, so a stuck fade never holds a run: only the host's trip to the next island waits at
## all, for the host's own dark (a-oscuras-se-carga, IslandTravel.is_dimming). The crossing already
## runs and the summary is already up when the fade starts, and each peer fades on its own. It takes no input from the game either: a press that skips it still
## reaches whatever is under it.
##
## Two ways in:
## - `cover(colour)` is the whole threshold by itself: out, a short hold (longer while a libreta
##   line shows, see `set_line`), in. The shell calls it around travel and at the run's end.
## - `fade_out(colour, seconds)` covers and stays covered until `fade_in(seconds)`; a later feature
##   (sleeping through the night) drives it. `is_busy()` says whether the screen is anything but
##   clear.
## Whatever the caller does, the screen never stays covered: `safety_s` after it stopped being
## clear the fade clears itself (`timed_out`). A caller that means to hold longer calls `fade_out`
## again, which starts the count anew.
## The numbers and colours are data (resources/fade_tuning.tres).

## The screen is fully covered (every time it gets there).
signal covered
## The screen is clear again.
signal cleared
## The safety time ran out and the fade cleared itself.
signal timed_out

enum Phase {
	## Clear: nothing drawn.
	IDLE,
	## Covering.
	OUT,
	## Covered.
	HOLD,
	## Clearing.
	IN,
}

const TUNING: FadeTuning = preload("res://resources/fade_tuning.tres")
# Frame times do not add up exactly: a phase ends this close to its length.
const EPSILON_S: float = 0.0001
# The widest a row of the libreta line gets, and the middle of the picture it stands on.
const LINE_PX: float = 400.0
# tambien-en-grande: the same with large letters, half as wide again.
const LARGE_LINE_PX: float = 600.0
const MIDDLE_PX: float = 320.0

var tuning: FadeTuning = TUNING
var phase: Phase = Phase.IDLE
## How covered the screen is, from 0 (clear) to 1.
var alpha: float = 0.0
var colour: Color = Color.BLACK
## a-oscuras-se-carga: whether what the cover hides is still to come (the next island, from the host). While it
## says so a covered screen stays covered and no press clears it, up to the safety time. The shell sets it.
var still_to_come: Callable = Callable()
# Seconds into this phase, and how long it lasts.
var _phase_s: float = 0.0
var _length_s: float = 0.0
# Where OUT and IN started from.
var _from: float = 0.0
# The hold ends by itself (`cover`); false while a caller holds it (`fade_out`).
var _auto: bool = false
var _in_s: float = 0.0
# Seconds since the screen stopped being clear, or since the last `fade_out`.
var _unclear_s: float = 0.0
# Seconds since the fade left IDLE (a press skips only after `skip_after_s`).
var _busy_s: float = 0.0

@onready var frozen: TextureRect = $Frozen
@onready var shade: ColorRect = $Shade
@onready var header_label: Label = $Header
@onready var text_label: Label = $Text


func _ready() -> void:
	# The run menu pauses a solo game; a fade never stops half way under it.
	process_mode = Node.PROCESS_MODE_ALWAYS
	header_label.add_theme_color_override(&"font_color", tuning.header_color)
	text_label.add_theme_color_override(&"font_color", tuning.line_color)
	_draw_state()


# el-sueno-cunde: in the player's own time: a party that sleeps runs the world many times faster, and the
# eyes still take as long to close.
func _process(delta: float) -> void:
	advance(EarClock.s(delta))


func _input(event: InputEvent) -> void:
	if phase == Phase.IDLE or event.is_echo() or not event.is_pressed():
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton:
		skip()


## The fade over `node`'s screen: the first one that is a child of `node` or of one of its ancestors (the
## shell's), or null in a bare test.
static func over(node: Node) -> ScreenFade:
	var at: Node = node
	while at != null:
		for child: Node in at.get_children():
			if child is ScreenFade:
				return child as ScreenFade
		at = at.get_parent()
	return null


## cada-cosa-a-su-hora: whether that fade hides `node`'s screen, wholly or in part: what would be shown or heard there
## waits until it can be seen.
static func hides(node: Node) -> bool:
	var fade: ScreenFade = over(node)
	return fade != null and fade.is_busy()


## Whether the screen is anything but clear.
func is_busy() -> bool:
	return phase != Phase.IDLE


## Whether the screen is fully covered.
func is_opaque() -> bool:
	return alpha >= 1.0


## Covers the screen with `to` over `seconds` (at once when 0) and keeps it covered until
## `fade_in`, or until the safety time runs out. Called again while covered it only changes the
## colour and starts the safety time anew.
func fade_out(to: Color, seconds: float) -> void:
	_auto = false
	_unclear_s = 0.0
	_start_out(to, seconds)


## Clears the screen over `seconds` (at once when 0).
func fade_in(seconds: float) -> void:
	if phase == Phase.IDLE:
		return
	_clear_line()
	if seconds <= 0.0 or alpha <= 0.0:
		_finish()
		return
	_enter(Phase.IN, seconds)


## The whole threshold: covers with `to`, holds a moment and clears, all by itself. Asked again
## while one is under way it joins it (the colour changes; a fade already clearing covers again),
## so a crossing's end and the island after it are one fade. The safety time is not started anew.
func cover(to: Color) -> void:
	_auto = true
	_in_s = tuning.in_s
	if phase == Phase.HOLD:
		colour = to
		_length_s = maxf(_length_s, _phase_s + tuning.bare_hold_s)
		_draw_state()
		return
	_start_out(to, tuning.out_s)


## The libreta line read on the covered screen: `body` under `header`. Only a `cover` that has not
## begun to clear takes it; the hold then lasts `line_hold_s` from now.
func set_line(header: String, body: String) -> void:
	if not _auto or body.is_empty() or (phase != Phase.OUT and phase != Phase.HOLD):
		return
	Letra.dress(header_label)
	Letra.dress(text_label)
	header_label.text = header
	text_label.text = body
	_fit_rows()
	if phase == Phase.HOLD:
		_length_s = _phase_s + tuning.line_hold_s
	_draw_state()


# por-encima-de-lo-dicho: the rows as even as they go (lo-justo), so the last is not a word alone.
func _fit_rows() -> void:
	var font: Font = text_label.get_theme_font(&"font")
	var font_px: int = text_label.get_theme_font_size(&"font_size")
	# A Label counts the space after a row's last word.
	var space: float = HudStyle.text_px(" ", font, font_px) + 1.0
	var most: float = LARGE_LINE_PX if Letra.is_large() else LINE_PX
	var wide: float = ceilf(HudStyle.snug_px(text_label.text, most - space, font, font_px) + space)
	text_label.offset_left = roundf(MIDDLE_PX - wide / 2.0)
	text_label.offset_right = text_label.offset_left + wide


## The line showing, or "".
func line_shown() -> String:
	return text_label.text if is_busy() else ""


## A press: a `cover` still covering or holding clears now, quickly. A fade a caller holds
## (`fade_out`) is not the player's to skip. Returns whether it skipped.
func skip() -> bool:
	if not _auto or _busy_s < tuning.skip_after_s or (phase != Phase.OUT and phase != Phase.HOLD) or _is_waiting():
		return false
	alpha = 1.0
	_drop_frozen()
	_clear_line()
	_enter(Phase.IN, tuning.skip_in_s)
	return true


## The run under the fade is gone: a fade a caller was holding clears at once. A `cover` finishes
## by itself.
func release() -> void:
	if phase != Phase.IDLE and not _auto:
		_finish()


## The colour the run's end fades to: the landing's for this peer's landing (a soft one with
## "Reducir destellos" on), the dark one for every other ending.
func ending_colour(landed: bool) -> Color:
	if not landed:
		return tuning.ending_color
	return tuning.soft_landing_color if HurtCues.reduce_flashes else tuning.landing_color


## Moves the fade on by `delta` real seconds; `_process` calls it every frame, paused or not.
func advance(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	_unclear_s += delta
	_busy_s += delta
	if _unclear_s >= tuning.safety_s - EPSILON_S:
		_finish()
		timed_out.emit()
		return
	_phase_s += minf(delta, tuning.max_step_s)
	match phase:
		Phase.OUT:
			alpha = _ramp(1.0)
			if _phase_s >= _length_s - EPSILON_S:
				_reach_cover()
		Phase.HOLD:
			if _auto and _phase_s >= _length_s - EPSILON_S and not _is_waiting():
				_enter(Phase.IN, _in_s)
		Phase.IN:
			alpha = _ramp(0.0)
			if _phase_s >= _length_s - EPSILON_S:
				_finish()
				return
	_draw_state()


func _is_waiting() -> bool:
	return still_to_come.is_valid() and still_to_come.call()


func _ramp(to: float) -> float:
	if _length_s <= 0.0:
		return to
	return lerpf(_from, to, clampf(_phase_s / _length_s, 0.0, 1.0))


func _start_out(to: Color, seconds: float) -> void:
	if phase == Phase.IDLE:
		_unclear_s = 0.0
		_busy_s = 0.0
		_clear_line()
		_freeze()
	colour = to
	if phase == Phase.HOLD:
		_draw_state()
		return
	if seconds <= 0.0 or alpha >= 1.0:
		_reach_cover()
		_draw_state()
		return
	# Already covering: only the colour changes.
	if phase != Phase.OUT:
		_enter(Phase.OUT, seconds * (1.0 - alpha))
	_draw_state()


func _reach_cover() -> void:
	alpha = 1.0
	_drop_frozen()
	var hold_s: float = tuning.bare_hold_s if text_label.text.is_empty() else tuning.line_hold_s
	_enter(Phase.HOLD, hold_s)
	covered.emit()


func _enter(next: Phase, length_s: float) -> void:
	phase = next
	_phase_s = 0.0
	_length_s = length_s
	_from = alpha
	_draw_state()


func _finish() -> void:
	var was_busy: bool = phase != Phase.IDLE
	phase = Phase.IDLE
	alpha = 0.0
	_auto = false
	_unclear_s = 0.0
	_busy_s = 0.0
	_drop_frozen()
	_clear_line()
	_draw_state()
	if was_busy:
		cleared.emit()


func _clear_line() -> void:
	if header_label != null:
		header_label.text = ""
		text_label.text = ""


# A still of the last frame drawn, shown under the shade while it covers: the game under the fade
# has already changed (the next island is built in the same frame), and the fade out is of what
# the player was looking at. Nothing on a display that draws nothing.
func _freeze() -> void:
	if frozen == null or not tuning.freeze_frame or DisplayServer.get_name() == "headless":
		return
	var view: Viewport = get_viewport()
	var picture: ViewportTexture = view.get_texture() if view != null else null
	var still: Image = picture.get_image() if picture != null else null
	if still == null or still.is_empty():
		return
	frozen.texture = ImageTexture.create_from_image(still)
	frozen.visible = true


func _drop_frozen() -> void:
	if frozen != null:
		frozen.visible = false
		frozen.texture = null


func _draw_state() -> void:
	if shade == null:
		return
	visible = phase != Phase.IDLE
	shade.color = Color(colour, alpha)
	var told: float = clampf(inverse_lerp(tuning.words_from, 1.0, alpha), 0.0, 1.0)
	header_label.modulate.a = told
	text_label.modulate.a = told
