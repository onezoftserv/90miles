class_name LineSwing
extends RefCounted
## la-candela-viva (art-pass "What cooks shows its heat"): what hangs on a line swings on its hook, a pixel to
## each side, one piece a quarter turn after the other, and hangs a pixel down the wind when it blows. The hook
## stays where it is. Whole pixels, four steps a turn. Drawing only.

const TURN_S: float = 2.2
const WAY: PackedInt32Array = [0, 1, 0, -1]
## The top rows of a piece's picture that hold on to the line.
const HOOK_ROWS: float = 7.0
const BLOWN_BY: float = 0.5


## What decides the drawing now: (the step of the turn, the wind's side). It changes only when a pixel does.
static func step_at(clock_s: float, wind: float) -> Vector2i:
	return Vector2i(posmod(floori(clock_s * WAY.size() / TURN_S), WAY.size()), signi(roundi(wind)) if absf(wind) >= BLOWN_BY else 0)


## How far piece `index` hangs to the side at `step`, in pixels.
static func swing_px(index: int, step: Vector2i) -> int:
	return WAY[posmod(step.x + index, WAY.size())] + step.y


## Draws piece `index` of a line, `slot_px` further along each, as PropLook would, its body swung.
static func draw(canvas: CanvasItem, picture: Texture2D, foot_px: float, index: int, slot_px: float, step: Vector2i) -> void:
	if picture == null:
		return
	var size: Vector2 = picture.get_size()
	var at: Vector2 = PropLook.top_left(size, foot_px, Vector2(index * slot_px, 0.0))
	canvas.draw_texture_rect_region(picture, Rect2(at, Vector2(size.x, HOOK_ROWS)), Rect2(0.0, 0.0, size.x, HOOK_ROWS))
	var rest := Rect2(0.0, HOOK_ROWS, size.x, size.y - HOOK_ROWS)
	canvas.draw_texture_rect_region(picture, Rect2(at + Vector2(float(swing_px(index, step)), HOOK_ROWS), rest.size), rest)
