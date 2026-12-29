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
## de-una-pantalla-a-otra: the shade goes over in SHADE_STEPS even steps, as everything drawn here
## moves in steps. `cover_ending` is a run's end that is no landing: the still is held for a breath,
## one step dimmer, and then the dark falls slower.
## `close_on` is a run's end on a death (an idea and first sketch of the between-runs pass): the game itself stays in
## view, with no HUD on it, and the dark closes in a circle on whoever fell last, rests round them and shuts.

## The screen is fully covered (every time it gets there).
signal covered
## The screen is clear again.
signal cleared
## The safety time ran out and the fade cleared itself.
signal timed_out
## de-una-pantalla-a-otra: a run ended with no landing, and the still of its last moment stands for a breath.
signal breath_held
## de-una-pantalla-a-otra: what is under the fade begins to show: it starts to clear, or is clear at once.
signal uncovering

enum Phase {
	## Clear: nothing drawn.
	IDLE,
	## Covering.
	OUT,
	## Covered.
	HOLD,
	## Clearing.
	IN,
	## de-una-pantalla-a-otra: the game in view, and the dark closing on a point of it.
	CLOSE,
}

const TUNING: FadeTuning = preload("res://resources/fade_tuning.tres")
# Frame times do not add up exactly: a phase ends this close to its length.
const EPSILON_S: float = 0.0001
## de-una-pantalla-a-otra: how many even steps the shade is drawn in, clear to covered.
const SHADE_STEPS: float = 8.0
## The circle is drawn this many times a second, as everything that moves here.
const CIRCLE_HZ: float = 12.0
# The widest a row of the libreta line gets, and the middle of the picture it stands on.
const LINE_PX: float = 400.0
# tambien-en-grande: the same with large letters, half as wide again.
const LARGE_LINE_PX: float = 600.0
const MIDDLE_PX: float = 320.0

# lo-mismo-con-menos: the ids of the fades made and not freed yet (over): there is one in a whole program, and it was
# looked for among every node beside whoever asked and beside all that holds them, several times a frame.
static var _made: Array[int] = []

var tuning: FadeTuning = TUNING
## Whether anybody can see it: false in a run with no display.
var draws: bool = DisplayServer.get_name() != "headless"
var phase: Phase = Phase.IDLE
## How covered the screen is, from 0 (clear) to 1.
var alpha: float = 0.0
var colour: Color = Color.BLACK
## de-una-pantalla-a-otra: this fade brings in a run's first picture. What a player reads there (the
## libreta's first page, the first line somebody says) waits with all its time until it is clear.
var opening: bool = false
## de-una-pantalla-a-otra: the last press of all fell while nothing under the fade could be seen, the one
## that skipped it included. The shell keeps it, and its release, from a menu's buttons.
var pressed_in_the_dark: bool = false
# The still under the shade is of a screen this fade was still clearing: how covered that one already is.
var _still_alpha: float = 0.0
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
# `close_on`: who it closes on (a Callable giving their middle on this screen, INF once they are gone), the last
# place it gave, and how far from there the farthest corner of the screen is.
var _where: Callable = Callable()
var _at: Vector2 = Vector2.ZERO
var _reach_px: float = 0.0

@onready var frozen: TextureRect = $Frozen
@onready var shade: ColorRect = $Shade
@onready var header_label: Label = $Header
@onready var text_label: Label = $Text


func _init() -> void:
	_made = _made.filter(func(id: int) -> bool: return is_instance_id_valid(id))
	_made.append(get_instance_id())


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
	if event.is_pressed() and not event.is_echo():
		pressed_in_the_dark = is_dark()
	if phase == Phase.IDLE or event.is_echo() or not event.is_pressed():
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton:
		skip()


## The fade over `node`'s screen: the first one that is a child of `node` or of one of its ancestors (the
## shell's), or null in a bare test.
static func over(node: Node) -> ScreenFade:
	if node == null:
		return null
	var found: ScreenFade = null
	for id: int in _made:
		var fade := instance_from_id(id) as ScreenFade
		var holder: Node = fade.get_parent() if fade != null else null
		if holder == null or (holder != node and not holder.is_ancestor_of(node)):
			continue
		# The nearest one: beside the node before beside whatever holds it.
		if found == null or found.get_parent().is_ancestor_of(holder) or (found.get_parent() == holder and fade.get_index() < found.get_index()):
			found = fade
	return found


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


## las-letras-en-su-sitio: how covered the screen is drawn now, in the shade's own even steps: what comes and goes
## with the dark takes its alpha from here.
func drawn_alpha() -> float:
	return roundf(alpha * SHADE_STEPS) / SHADE_STEPS


## de-una-pantalla-a-otra: whether what is under the fade cannot be seen yet: it still covers, or holds.
func is_dark() -> bool:
	return phase == Phase.OUT or phase == Phase.HOLD or phase == Phase.CLOSE


## de-una-pantalla-a-otra: whether a run's first picture is still on its way in on `node`'s screen.
static func opens_over(node: Node) -> bool:
	var fade := over(node)
	return fade != null and fade.opening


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


## de-una-pantalla-a-otra: `cover` for a run that ended with no landing: the still of the last moment
## stands `breath_s`, one step dimmer from its first frame, and then the dark falls over
## `ending_out_s`. A fade that began in this same frame (the crossing the player died on) becomes this
## one; one already half way goes on from there, with no breath.
func cover_ending(to: Color) -> void:
	cover(to)
	if phase != Phase.OUT:
		return
	_enter(Phase.OUT, tuning.ending_out_s * (1.0 - alpha))
	if alpha <= 0.0:
		alpha = 1.0 / SHADE_STEPS
		_from = alpha
		_phase_s = -tuning.breath_s
		breath_held.emit()
	_draw_state()


## de-una-pantalla-a-otra: the end of a run in which somebody has just fallen. `where` gives their middle on this
## screen, asked anew at every picture (a swimmer drifts, a raft rides). The game stays in view `still_s`, and no press
## skips that, because hands are still fighting; then `to` closes round them, rests and shuts, and the screen clears as
## after a `cover`. With another fade under way, with them out of the picture or with no display it is `cover_ending`.
func close_on(to: Color, where: Callable) -> void:
	var at: Vector2 = where.call() if where.is_valid() else Vector2.INF
	if phase != Phase.IDLE or not draws or not Rect2(Vector2.ZERO, shade.size).has_point(at):
		cover_ending(to)
		return
	_clear_line()
	_auto = true
	_in_s = tuning.in_s
	_unclear_s = 0.0
	_busy_s = 0.0
	colour = to
	_where = where
	_aim()
	breath_held.emit()
	_enter(Phase.CLOSE, tuning.still_s + tuning.close_s + tuning.rest_s + tuning.shut_s)


## How much of the game `close_on` leaves in view, as a radius in pixels; under 0 with no circle at all.
func hole_px() -> float:
	if phase != Phase.CLOSE:
		return -1.0
	var at_s: float = floorf((_phase_s - tuning.still_s) * CIRCLE_HZ + EPSILON_S) / CIRCLE_HZ
	if at_s < tuning.close_s:
		# It comes in fast and slows down on them.
		return roundf(lerpf(tuning.rest_px, _reach_px, pow(1.0 - clampf(at_s / maxf(tuning.close_s, EPSILON_S), 0.0, 1.0), 2.0)))
	var shut: float = (at_s - tuning.close_s - tuning.rest_s) / maxf(tuning.shut_s, EPSILON_S)
	return roundf(tuning.rest_px * (1.0 - clampf(shut, 0.0, 1.0)))


# Where whoever fell is on the screen now, and how far the farthest corner is from there, its own pixel too.
func _aim() -> void:
	var at: Vector2 = _where.call() if _where.is_valid() else Vector2.INF
	if at.is_finite():
		_at = at.round()
	_reach_px = 0.0
	for corner: Vector2 in [Vector2.ZERO, Vector2(shade.size.x, 0.0), Vector2(0.0, shade.size.y), shade.size] as Array[Vector2]:
		_reach_px = maxf(_reach_px, _at.distance_to(corner) + 1.0)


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
	if not _auto or not is_dark() or _busy_s < (tuning.still_s if phase == Phase.CLOSE else tuning.skip_after_s) or _is_waiting():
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
		Phase.CLOSE:
			_aim()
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
	elif phase == Phase.IN and seconds > 0.0:
		# de-una-pantalla-a-otra: it covers again before it was clear (a quick "Otra vez"): what was on
		# show stays under the shade here too, or the next picture would be there on a cut.
		if _freeze():
			_still_alpha = shade.color.a
	colour = to
	if phase == Phase.HOLD:
		_draw_state()
		return
	# A new threshold while the dark was closing on somebody: it is shut at once, and never opens again to fall.
	if phase == Phase.CLOSE:
		_reach_cover()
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
	if next == Phase.IN:
		uncovering.emit()


func _finish() -> void:
	var was_busy: bool = phase != Phase.IDLE
	var unseen: bool = is_dark()
	phase = Phase.IDLE
	alpha = 0.0
	opening = false
	_auto = false
	_unclear_s = 0.0
	_busy_s = 0.0
	_drop_frozen()
	_clear_line()
	_draw_state()
	if unseen:
		uncovering.emit()
	if was_busy:
		cleared.emit()


func _clear_line() -> void:
	if header_label != null:
		header_label.text = ""
		text_label.text = ""


# A still of the last frame drawn, shown under the shade while it covers: the game under the fade
# has already changed (the next island is built in the same frame), and the fade out is of what
# the player was looking at. Nothing on a display that draws nothing. Returns whether there is one.
func _freeze() -> bool:
	if frozen == null or not tuning.freeze_frame or DisplayServer.get_name() == "headless":
		return false
	var view: Viewport = get_viewport()
	var picture: ViewportTexture = view.get_texture() if view != null else null
	var still: Image = picture.get_image() if picture != null else null
	if still == null or still.is_empty():
		return false
	frozen.texture = ImageTexture.create_from_image(still)
	frozen.visible = true
	return true


func _drop_frozen() -> void:
	_still_alpha = 0.0
	if frozen != null:
		frozen.visible = false
		frozen.texture = null


func _draw_state() -> void:
	if shade == null:
		return
	visible = phase != Phase.IDLE
	var shown: float = drawn_alpha()
	# A still that has a shade of its own on it takes only what is missing.
	shade.color = Color(colour, clampf((shown - _still_alpha) / (1.0 - _still_alpha), 0.0, 1.0) if _still_alpha < 1.0 else 1.0)
	var circle := shade.material as ShaderMaterial
	circle.set_shader_parameter(&"radius_px", hole_px())
	if phase == Phase.CLOSE:
		shade.color.a = 1.0
		circle.set_shader_parameter(&"size_px", shade.size)
		circle.set_shader_parameter(&"at_px", _at)
	var told: float = clampf(inverse_lerp(tuning.words_from, 1.0, shown), 0.0, 1.0)
	header_label.modulate.a = told
	text_label.modulate.a = told
