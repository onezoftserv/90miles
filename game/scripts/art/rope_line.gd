class_name RopeLine
extends RefCounted
## la-gente-tambien: a rope between two hands, one pixel thick with its own shadow under it, hanging `sag`
## pixels in the middle. Drawn in one go by whoever holds an end; `strands` is a Node2D's own drawing.

const TAN: Color = Color(0.85098041, 0.627451, 0.4)
const DARK: Color = Color(0.4, 0.22352941, 0.19215687)
## A longer rope is drawn with this many pieces at most.
const MOST: int = 72


## Draws the rope on `on` from `from` to `to`, in its own coordinates; only the first `share` of it (one being
## thrown).
static func draw(on: CanvasItem, from: Vector2, to: Vector2, sag: float, share: float = 1.0) -> void:
	var length: int = clampi(ceili(maxf(absf(to.x - from.x), absf(to.y - from.y) + absf(sag))), 1, MOST)
	var last: int = ceili(length * clampf(share, 0.0, 1.0))
	for index: int in last + 1:
		var at: Vector2 = point(from, to, sag, float(index) / length)
		on.draw_rect(Rect2(at + Vector2(0.0, 1.0), Vector2.ONE), DARK)
	for index: int in last + 1:
		on.draw_rect(Rect2(point(from, to, sag, float(index) / length), Vector2.ONE), TAN)


## The whole pixel of the rope at `share` of its way.
static func point(from: Vector2, to: Vector2, sag: float, share: float) -> Vector2:
	return (from.lerp(to, share) + Vector2(0.0, sag * 4.0 * share * (1.0 - share))).round()
