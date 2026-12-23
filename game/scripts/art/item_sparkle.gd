class_name ItemSparkle
extends RefCounted
## la-tierra-viva: a pick-up that lies in the open catches the light: a small star over the brightest pixel
## of its icon, three steps long, once every few seconds, each item in its own time. WorldItemLook draws it.
## Never instantiated. Drawing only.

## Seconds from one sparkle of an item to its next, and how long a step of the star shows.
const PERIOD_S: float = 8.0
const STEP_S: float = 0.1
const FRAMES: int = 3
## A frame of item_sparkle.png.
const FRAME_PX: Vector2i = Vector2i(5, 5)

## The brightest pixel of each icon looked at, by the texture's id.
static var _bright: Dictionary[int, Vector2i] = {}


## The frame of the star at `clock_s` of an item whose own time is `phase_s`; -1 between two sparkles.
static func frame(clock_s: float, phase_s: float) -> int:
	var at: int = floori(fposmod(clock_s + phase_s, PERIOD_S) / STEP_S)
	return at if at < FRAMES else -1


## An item's own time, from its name (the same on every peer).
static func phase_of(name_of_item: String) -> float:
	# Two items laid one after the other have names whose hashes are neighbours: mixed, they are far apart.
	return float(posmod(TerrainArt.mix32(hash(name_of_item)), 997)) / 997.0 * PERIOD_S


## The brightest pixel of `texture`, the topmost and leftmost of its equals; its middle when it has none.
static func bright_px(texture: Texture2D) -> Vector2i:
	var key: int = texture.get_rid().get_id()
	if _bright.has(key):
		return _bright[key]
	var found := Vector2i(texture.get_size() / 2.0)
	var image: Image = texture.get_image()
	if image != null and not image.is_compressed():
		var best: float = 0.0
		for y: int in image.get_height():
			for x: int in image.get_width():
				var colour: Color = image.get_pixel(x, y)
				var light: float = colour.get_luminance() if colour.a > 0.5 else 0.0
				if light > best + 0.001:
					best = light
					found = Vector2i(x, y)
	_bright[key] = found
	return found
