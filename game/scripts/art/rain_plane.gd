class_name RainPlane
extends Resource
## el-tiempo-se-ve-venir: one plane of falling rain: a seamless tile of streaks (tools/art/storm.py) laid
## over the whole view in one draw and slid along its own slant, so every streak runs down its own line.
## A shower is a few planes: far ones short, grey and slower, near ones long, pale and fast. It is
## anchored to the screen and moves in whole pixels. Drawing only.

## The tile, drawn repeating.
@export var tile: Texture2D
## How a streak of the tile runs: pixels to the left for rows down.
@export var slant: Vector2i = Vector2i(1, 1)
## Pixels a second along the longer of the two.
@export var speed_px_s: float = 300.0
@export_range(0.0, 1.0) var alpha: float = 1.0
## Where the tile starts, so two planes of one tile do not lie on each other.
@export var shift: Vector2i = Vector2i.ZERO
## Only once the rain is heavy.
@export var heavy: bool = false
## Only inside a gust.
@export var gust: bool = false


## Draws the plane over `rect` of `view` (both in `on`'s coordinates) at `time_s`, at `share` of its alpha.
## `on` has to repeat its textures (CanvasItem.texture_repeat).
func draw(on: CanvasItem, view: Rect2, time_s: float, share: float = 1.0, rect: Rect2 = Rect2()) -> void:
	if tile == null or share <= 0.0 or alpha <= 0.0:
		return
	var over: Rect2 = view if not rect.has_area() else view.intersection(rect)
	if not over.has_area():
		return
	var start: Vector2 = over.position.floor()
	var span: Vector2 = (over.end - start).ceil()
	var size: Vector2 = tile.get_size()
	var from: Vector2 = start - view.position.floor() - Vector2(shift + slid(time_s))
	var source := Rect2(Vector2(fposmod(from.x, size.x), fposmod(from.y, size.y)), span)
	on.draw_texture_rect_region(tile, Rect2(start, span), source, Color(1.0, 1.0, 1.0, alpha * share))


## How far the plane has slid at `time_s`: whole pixels left (negative) and down, along its slant.
func slid(time_s: float) -> Vector2i:
	var along: int = floori(time_s * speed_px_s)
	var longer: int = maxi(maxi(slant.x, slant.y), 1)
	@warning_ignore("integer_division")
	return Vector2i(-along * slant.x / longer, along * slant.y / longer)
