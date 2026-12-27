class_name FlameMask
extends RefCounted
## la-candela-viva: only the burning pixels of a picture, as a texture of the same size made once a picture and
## kept (as FireGlow keeps its rings). Drawn over the picture with CandelaArt.bright(), its flame keeps its
## colours at night while its logs and its tin stay in the dark. Drawing only.

const WHITE: Color = Color("#ffffff")
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

static var _flames: Dictionary[int, Texture2D] = {}


## The burning pixels of `picture`: every yellow, orange and red one, and the white ones joined to the yellow
## (a flame's heart); `on_tin`, only the white ones between two yellow ones, since tin shines white beside a
## flame. Null for no picture.
static func flame(picture: Texture2D, on_tin: bool = false) -> Texture2D:
	if picture == null:
		return null
	var key: int = picture.get_instance_id() * (-1 if on_tin else 1)
	if not _flames.has(key):
		_flames[key] = _build(picture, on_tin)
	return _flames[key]


static func _build(picture: Texture2D, on_tin: bool) -> Texture2D:
	var image: Image = picture.get_image()
	var size: Vector2i = image.get_size()
	var kept := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var hearts: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			var pixel: Color = image.get_pixel(x, y)
			if _is(pixel, CandelaArt.HEART):
				hearts.append(Vector2i(x, y))
			if _is(pixel, CandelaArt.HEART) or _is(pixel, CandelaArt.FLAME) or _is(pixel, CandelaArt.EDGE):
				kept.set_pixel(x, y, pixel)
	if on_tin:
		for y: int in size.y:
			for x: int in size.x:
				if _is(image.get_pixel(x, y), WHITE) and _beside(hearts, Vector2i(x, y)) >= 2:
					kept.set_pixel(x, y, WHITE)
		return ImageTexture.create_from_image(kept)
	# The white heart: the white pixels reached from a yellow one through white.
	while not hearts.is_empty():
		var at: Vector2i = hearts.pop_back()
		for step: Vector2i in STEPS:
			var next: Vector2i = at + step
			if next.x < 0 or next.y < 0 or next.x >= size.x or next.y >= size.y or kept.get_pixelv(next).a > 0.0:
				continue
			if _is(image.get_pixelv(next), WHITE):
				kept.set_pixelv(next, WHITE)
				hearts.append(next)
	return ImageTexture.create_from_image(kept)


# How many of `hearts` touch `at` by a side.
static func _beside(hearts: Array[Vector2i], at: Vector2i) -> int:
	var count: int = 0
	for step: Vector2i in STEPS:
		if hearts.has(at + step):
			count += 1
	return count


static func _is(pixel: Color, tone: Color) -> bool:
	return pixel.a > 0.5 and pixel.is_equal_approx(tone)
