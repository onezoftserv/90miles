class_name NpcLookData
extends Resource
## How a standing NPC is drawn (first-voices "Ramón on the first reef"): a person of the people
## pack composed like a player (LookComposer), with the clothing key ramp (row 0 of
## player_ramps.png) recoloured to this NPC's own four shades, so nobody mistakes them for a
## player's slot colour. One file per NPC in res://scenes/npc/looks/<npc id>.tres. No new art:
## every pixel comes from the tracked parts in assets/art/characters/. Drawing only.

const LOOKS_PATH: String = "res://scenes/npc/looks/%s.tres"
const STILL_ANIMATION: StringName = &"idle_down"

## The parts, as a player's look.
@export var look: PlayerLookData
## The clothing ramp: highlight, base, shade and line, master palette colours. Empty keeps the key ramp.
@export var clothing: PackedColorArray = PackedColorArray()

# NPC id -> the standing frame (null for an NPC with no look file).
static var _frames: Dictionary[StringName, Texture2D] = {}


## The look file of NPC `id`, or null.
static func of(id: StringName) -> NpcLookData:
	var path: String = LOOKS_PATH % id
	return load(path) as NpcLookData if ResourceLoader.exists(path) else null


## The 32x32 standing frame of NPC `id` (also its portrait when its data has none), or null.
static func frame_of(id: StringName) -> Texture2D:
	if not _frames.has(id):
		var found := of(id)
		_frames[id] = found.frame() if found != null else null
	return _frames[id]


## The standing frame: frame 0 of the composed look's `idle_down`, the clothing recoloured.
func frame() -> Texture2D:
	if look == null:
		return null
	var composed: ComposedLook = LookComposer.compose(look)
	var still: Texture2D = composed.frames.get_frame_texture(STILL_ANIMATION, 0)
	if still == null:
		return null
	if clothing.size() < PaletteSwap.SHADES:
		return still
	return ImageTexture.create_from_image(PaletteSwap.swap_rows(still.get_image(), _ramps(), PaletteSwap.KEY_ROW, 1))


# A two-row ramp image: the clothing key ramp, then this NPC's shades.
func _ramps() -> Image:
	var key: Image = ArtTuning.standard().player_ramps.get_image()
	var ramps := Image.create(PaletteSwap.SHADES, 2, false, Image.FORMAT_RGBA8)
	for shade: int in PaletteSwap.SHADES:
		ramps.set_pixel(shade, 0, key.get_pixel(shade, PaletteSwap.KEY_ROW))
		ramps.set_pixel(shade, 1, clothing[shade])
	return ramps
