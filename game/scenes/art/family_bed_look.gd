class_name FamilyBedLook
extends RefCounted
## mijo-y-mija (survival-meters "A day in the family's bed"): the storm key family's bed as it is seen. Slept in,
## it holds the sleepers' own heads, asleep in their own hair and skin, the first on the pillow and the others
## behind them, all under the one blanket and inside the mosquito net. Drawing only.

const ART: SpriteFrames = preload("res://assets/art/structures/cama_familia_frames.tres")
const MADE: StringName = &"made"
const SLEPT: StringName = &"slept"
## The blanket and the net's border, over the heads.
const COVER: StringName = &"cover"
## A sleeper's head: the top of their figure asleep, down to the chin.
const ASLEEP: StringName = &"nap_down"
const HEAD: Rect2i = Rect2i(8, 0, 16, 23)
## Where the chin of each of one, two, three or four sleepers lies, by its left edge, in the bed's frame.
const PLACES: Array[Array] = [
	[Vector2i(6, 27)],
	[Vector2i(6, 27), Vector2i(15, 20)],
	[Vector2i(6, 27), Vector2i(14, 20), Vector2i(22, 24)],
	[Vector2i(5, 27), Vector2i(12, 20), Vector2i(19, 21), Vector2i(25, 25)],
]


## The bed with `who` ({slot, pinta}) asleep in it, the first on the pillow.
static func slept_in(who: Array[Dictionary]) -> ImageTexture:
	var bed: Image = _image(ART.get_frame_texture(SLEPT, 0))
	var full: Image = bed.duplicate() as Image
	if not who.is_empty():
		var places: Array = PLACES[mini(who.size(), PLACES.size()) - 1]
		for i: int in range(places.size() - 1, -1, -1):
			var chin: Vector2i = places[i]
			full.blend_rect(head_of(who[i]), Rect2i(Vector2i.ZERO, HEAD.size), chin - Vector2i(0, HEAD.size.y))
	full.blend_rect(_image(ART.get_frame_texture(COVER, 0)), Rect2i(Vector2i.ZERO, full.get_size()), Vector2i.ZERO)
	# Nobody sticks out of the net.
	for y: int in full.get_height():
		for x: int in full.get_width():
			if bed.get_pixel(x, y).a == 0.0:
				full.set_pixel(x, y, Color.TRANSPARENT)
	return ImageTexture.create_from_image(full)


## The head of `sleeper` ({slot, pinta}), eyes closed.
static func head_of(sleeper: Dictionary) -> Image:
	var frames: SpriteFrames = LobbyCrew.figure_frames(int(sleeper.get("slot", 0)), String(sleeper.get("pinta", "")))
	return _image(frames.get_frame_texture(ASLEEP, 0)).get_region(HEAD)


static func _image(texture: Texture2D) -> Image:
	# Without a display the engine hands out the stored picture itself.
	var image := texture.get_image().duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	return image
