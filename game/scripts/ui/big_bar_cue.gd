class_name BigBarCue
extends RefCounted
## la-pantalla-responde (ui-shell "A boss's bar arrives", design D12): how the bar of a boss or of a
## hurricane comes, takes a blow and goes. It grows from its middle in GROW_STEPS steps over GROW_S and
## its words come after it; the part a blow took stays in cream for a moment and then drains, as on the
## health bar; a new line pops; it goes in steps of its alpha over LEAVE_S, after the blow that ended it
## has been seen. The face beside it flinches from a blow and lunges as it opens its jaws. The bar's own
## numbers are always the true ones: only what is drawn takes its time. The bar steps it once a frame.

const GROW_S: float = 0.2
const GROW_STEPS: int = 6
const LEAVE_S: float = 0.3
const LEAVE_STEPS: int = 3
const LOST_COLOR: Color = HudStyle.CREAM
## Less than this at once is no blow.
const MIN_BLOW: float = 0.004
## How far to the right of its place the face is drawn, one value a step of HudPop's.
const FLINCH: PackedFloat32Array = [-2.0, -2.0, -1.0]
const LUNGE: PackedFloat32Array = [1.0, 2.0, 2.0, 1.0]

## Whether a bar that drops was hit. The hurricane's is time: it runs down, in jumps on a client while the host sleeps.
var takes_blows: bool = true

var _trail: LossTrail = LossTrail.new()
var _on: bool = false
var _drawn: bool = false
var _age_s: float = INF
var _left_s: float = 0.0
var _share: float = 0.0
var _line: String = ""
var _line_age_s: float = INF
var _face_moves: PackedFloat32Array = FLINCH
var _face_age_s: float = INF


## One frame of a bar that is `on` or not, at `share` and saying `line`: whether anything is drawn.
func step(delta: float, on: bool, share: float, line: String) -> bool:
	var blow: bool = takes_blows and share < _share - MIN_BLOW
	if on and not _on:
		if not _drawn:
			_age_s = 0.0
			_trail.clear()
			_share = share
			_line = line
			_line_age_s = INF
			blow = false
	elif not on and _on:
		_left_s = LEAVE_S + (HurtCues.tuning().loss_hold_s if blow or _trail.is_running() else 0.0)
	elif on:
		_age_s += delta
	else:
		_left_s = maxf(_left_s - delta, 0.0)
	_on = on
	_drawn = on or _left_s > 0.001
	if not _drawn:
		return false
	_face_age_s += delta
	if blow:
		_trail.lose(_share)
		_face_moves = FLINCH
		_face_age_s = 0.0
	_share = share
	_trail.step(delta, share)
	_line_age_s += delta
	if line != _line:
		_line = line
		# A line that a blow brought (the rage) stands still: the bar is already answering it.
		_line_age_s = INF if blow else 0.0
	return true


## las-letras-en-su-sitio: whether anything of the bar was drawn at its last frame.
func is_drawn() -> bool:
	return _drawn


## Whether what is drawn is still on its way somewhere.
func is_moving() -> bool:
	return not _on or not words() or _trail.is_running() or line_rise() > 0.0 or face_px() != 0.0


## The alpha it is drawn at.
func alpha() -> float:
	if _on or _left_s > LEAVE_S:
		return 1.0
	return ceilf(_left_s / LEAVE_S * float(LEAVE_STEPS) - 0.01) / float(LEAVE_STEPS + 1)


## `whole` as far as it has grown from its middle, in whole pixels.
func grown(whole: Rect2) -> Rect2:
	if words():
		return whole
	var step_now: int = mini(floori(_age_s / GROW_S * float(GROW_STEPS) + 0.01) + 1, GROW_STEPS)
	var half: float = roundf(whole.size.x * 0.5 * float(step_now) / float(GROW_STEPS))
	return Rect2(whole.get_center().x - half, whole.position.y, half * 2.0, whole.size.y)


## Whether the name and the line show yet.
func words() -> bool:
	return _age_s >= GROW_S - 0.001


## How far under its place the line is drawn.
func line_rise() -> float:
	return maxf(HudPop.POP[0] - floorf(_line_age_s / HudPop.STEP_S + 0.01), 0.0) if _line_age_s < 1.0 else 0.0


## The jaws have just opened.
func lunge() -> void:
	_face_moves = LUNGE
	_face_age_s = 0.0


## How far to the right of its place the face is drawn.
func face_px() -> float:
	var at: int = floori(minf(_face_age_s, 1.0) / HudPop.STEP_S + 0.01)
	return _face_moves[at] if at < _face_moves.size() else 0.0


## Draws the lost part of `bar`, filled to `share`, on `canvas`.
func draw_lost(canvas: CanvasItem, bar: Rect2, share: float) -> void:
	if not _trail.is_running():
		return
	var from: float = roundf(bar.size.x * share)
	var to: float = roundf(bar.size.x * clampf(_trail.top(share), 0.0, 1.0))
	if to > from:
		canvas.draw_rect(Rect2(bar.position + Vector2(from, 0.0), Vector2(to - from, bar.size.y)), LOST_COLOR)
