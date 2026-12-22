class_name CloudVeil
extends RefCounted
## el-tiempo-se-ve-venir: the veil a building storm lays over the view, a colour and its alpha. It only
## changes in whole steps, and each step crosses the view from the east as the edge of a cloud's shadow:
## behind the edge the new shade, ahead of it the old one, and half way between them on its rim. As the
## storm breaks the weather's own tint takes over and the veil thins as that comes on (`hand_over`); as it
## leaves, the veil comes back as the tint goes (`share` of `draw`). Drawing only.

## fx/cloud_edge.png's three masks, side by side: what is ahead of the edge, its rim, what is behind.
const EDGE_PX: float = 64.0
const RIM_PX: float = 40.0

## The veil behind the edge (its alpha with it): what the view has once the edge is past.
var veil: Color = Color(0.0, 0.0, 0.0, 0.0)

# Ahead of the edge.
var _before: Color = Color(0.0, 0.0, 0.0, 0.0)
# The edge's place (in the drawing node's coordinates) while it crosses.
var _edge_x: float = 0.0
var _crossing: bool = false
# The veil's alpha as the storm broke, or below 0 while none is handed over.
var _handed: float = -1.0


## The veil steps to `next`: its edge sets off from the right of `view`. With `at_once` it is there.
func aim(next: Color, view: Rect2, at_once: bool = false) -> void:
	_handed = -1.0
	if next.is_equal_approx(veil) or (next.a <= 0.0 and veil.a <= 0.0):
		return
	# A veil that comes from nothing, or to nothing, keeps its colour.
	_before = veil if veil.a > 0.0 else Color(next, 0.0)
	veil = next if next.a > 0.0 else Color(_before, 0.0)
	_crossing = not at_once and view.has_area()
	_edge_x = view.end.x


## One frame: the edge goes on west at `speed_px_s`, and is done once all of it has left `view`.
func step(delta: float, speed_px_s: float, view: Rect2) -> void:
	if not _crossing:
		return
	_edge_x -= maxf(speed_px_s, 1.0) * maxf(delta, 0.0)
	if _edge_x + EDGE_PX + RIM_PX < view.position.x:
		_crossing = false


## The storm falls: the veil gives way to the weather's own tint, `share` (0 to 1) of which is on.
func hand_over(share: float) -> void:
	_crossing = false
	if _handed < 0.0:
		_handed = veil.a
	veil.a = minf(veil.a, _handed * (1.0 - clampf(share, 0.0, 1.0)))


## Whether an edge crosses the view now.
func is_crossing() -> bool:
	return _crossing


## Whether there is nothing to draw.
func is_clear() -> bool:
	return veil.a <= 0.0 and not _crossing


## Draws the veil over `view` on `on`, at `share` of itself; `edge` is fx/cloud_edge.png (`on` has to
## repeat its textures).
func draw(on: CanvasItem, view: Rect2, edge: Texture2D, share: float) -> void:
	if share <= 0.0:
		return
	if not _crossing or edge == null:
		on.draw_rect(view, Color(veil, veil.a * share))
		return
	var x: float = floorf(_edge_x)
	var rim: Color = _before.lerp(veil, 0.5)
	_draw_solid(on, view, view.position.x, x, _before, share)
	_draw_mask(on, view, edge, x, 0.0, EDGE_PX, _before, share)
	_draw_mask(on, view, edge, x, EDGE_PX, EDGE_PX + RIM_PX, rim, share)
	_draw_mask(on, view, edge, x + RIM_PX, EDGE_PX * 2.0 + RIM_PX, EDGE_PX, veil, share)
	_draw_solid(on, view, x + RIM_PX + EDGE_PX, view.end.x, veil, share)


static func _draw_solid(on: CanvasItem, view: Rect2, from_x: float, to_x: float, colour: Color, share: float) -> void:
	var part: Rect2 = Rect2(from_x, view.position.y, maxf(to_x - from_x, 0.0), view.size.y).intersection(view)
	if colour.a > 0.0 and part.has_area():
		on.draw_rect(part, Color(colour, colour.a * share))


static func _draw_mask(on: CanvasItem, view: Rect2, edge: Texture2D, x: float, mask_x: float, width: float, colour: Color, share: float) -> void:
	if colour.a <= 0.0:
		return
	var top: float = floorf(view.position.y)
	var tall: float = ceilf(view.end.y - top)
	var source := Rect2(mask_x, fposmod(top, edge.get_size().y), width, tall)
	on.draw_texture_rect_region(edge, Rect2(x, top, width, tall), source, Color(colour, colour.a * share))
