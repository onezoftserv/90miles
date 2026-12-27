class_name CandelaArt
extends RefCounted
## la-candela-viva (art-pass "Flames are the brightest thing at night"): the small flames, the licks
## under a pot, what holds a flame in the hand and the puffs all smoke is made of. The pictures are frames of
## fx/candela_frames.tres, built by tools/art/candela.py: 40x40 cells whose anchor is the middle (the foot of a
## camp fire, the wick of a flame in the hand, the middle of a puff). Drawing only.

const FRAMES: SpriteFrames = preload("res://assets/art/fx/candela_frames.tres")
const HALF_CELL: Vector2 = Vector2(20.0, 20.0)
## A pixel of flame, from its heart to its edge (master palette).
const HEART: Color = Color("#fbf236")
const FLAME: Color = Color("#df7126")
const EDGE: Color = Color("#ac3232")
## What a fire's own sheet is outlined in: wood gone cold.
const COLD: Color = Color("#45283c")

static var _bright: CanvasItemMaterial = null


## Draws frame `index` of `name` on `canvas` with its anchor at `at`, mirrored by `flip` (-1 on an axis); an
## index past the last draws nothing.
static func draw(canvas: CanvasItem, name: StringName, index: int, at: Vector2, flip: Vector2 = Vector2.ONE) -> void:
	if index < 0 or index >= FRAMES.get_frame_count(name):
		return
	canvas.draw_set_transform(at.round(), 0.0, flip)
	canvas.draw_texture(FRAMES.get_frame_texture(name, index), -HALF_CELL)
	canvas.draw_set_transform(Vector2.ZERO)


## Draws frame `index` of the hand flame `name` with its foot at `at`: upright, or blown over to the right (1) or
## the left (-1) by its `_blown` picture, which is drawn blown to the left.
static func draw_flame(canvas: CanvasItem, name: StringName, index: int, at: Vector2, way: int) -> void:
	var blown := StringName(String(name) + "_blown")
	if way == 0 or not FRAMES.has_animation(blown):
		draw(canvas, name, index, at)
	else:
		draw(canvas, blown, index, at, Vector2(-1.0 if way > 0 else 1.0, 1.0))


static func frame_count(name: StringName) -> int:
	return FRAMES.get_frame_count(name)


## What a flame is drawn with: the night's tint does not darken it (as WindowLights' panes). One for all.
static func bright() -> CanvasItemMaterial:
	if _bright == null:
		_bright = CanvasItemMaterial.new()
		_bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _bright


## A number out of `count` for `what`, scattered and the same on every peer: no dice are rolled.
static func scatter(what: int, count: int) -> int:
	return posmod(hash(what * 7919 + 104729), maxi(count, 1))
