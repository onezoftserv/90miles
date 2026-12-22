class_name NpcLookData
extends Resource
## How a standing NPC is drawn (first-voices "Ramón on the first reef"): a person of the people
## pack composed like a player (LookComposer), with the clothing key ramp (row 0 of
## player_ramps.png) recoloured to this NPC's own four shades, so nobody mistakes them for a
## player's slot colour. One file per NPC in res://scenes/npc/looks/<npc id>.tres. Every pixel
## comes from the tracked parts in assets/art/characters/; a companion wears a head part of their
## own there (caras-conocidas: hair_papo, hair_dayana, hair_el_chino), and El Chino's tracksuit and
## Papo's flask are parts of their own too (mono-y-pomo: outfit_tracksuit, item_flask_papo). Drawing
## only.

const LOOKS_PATH: String = "res://scenes/npc/looks/%s.tres"
const STILL_ANIMATION: StringName = &"idle_down"

## The parts, as a player's look.
@export var look: PlayerLookData
## The clothing ramp: highlight, base, shade and line, master palette colours. Empty keeps the key ramp.
@export var clothing: PackedColorArray = PackedColorArray()
## el-escondite: the animation whose first frame the NPC is drawn in while it stands waiting to be
## met (El Chino crouched, `crouch_down`, hiding from the launch); empty, its standing frame. The talk
## panel's figure and a joined companion stand whatever this says. Drawing only.
@export var waits_in: StringName = &""

# NPC id -> the standing frame (null for an NPC with no look file).
static var _frames: Dictionary[StringName, Texture2D] = {}
# a-bordo: "<NPC id>/<animation>" -> frame 0 of that animation, recoloured (null when missing).
static var _poses: Dictionary[String, Texture2D] = {}
# los-otros-balseros: NPC id -> its standing and walking animations, recoloured.
static var _walks: Dictionary[StringName, SpriteFrames] = {}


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


## el-escondite: the frame NPC `id` is drawn in while it stands waiting to be met: frame 0 of its
## look's `waits_in` (recoloured as every look frame), else its standing frame; null with no look.
static func waiting_frame_of(id: StringName) -> Texture2D:
	var found := of(id)
	if found == null or found.waits_in.is_empty():
		return frame_of(id)
	var still: Texture2D = pose_frame_of(id, found.waits_in)
	return still if still != null else frame_of(id)


## a-bordo: frame 0 of the composed look's `animation` for NPC `id` (a companion seated on the
## crossing's deck in `crouch_down`, swimming beside it in `stroke_up`), the clothing recoloured; null
## for an NPC with no look file or a look without that animation.
## del-agua-a-la-balsa: or another frame of it, counted round.
static func pose_frame_of(id: StringName, animation: StringName, index: int = 0) -> Texture2D:
	var key: String = "%s/%s/%d" % [id, animation, index] if index > 0 else "%s/%s" % [id, animation]
	if not _poses.has(key):
		var found := of(id)
		_poses[key] = found.frame(animation, index) if found != null else null
	return _poses[key]


## los-otros-balseros: the standing and walking animations (`idle_*`, `walk_*`) of NPC `id`'s look, the
## clothing recoloured, for a figure that walks; null for an NPC with no look file.
static func frames_of(id: StringName) -> SpriteFrames:
	if not _walks.has(id):
		var found := of(id)
		_walks[id] = found.walking() if found != null else null
	return _walks[id]


## los-otros-balseros: this look's own `frames_of`.
func walking() -> SpriteFrames:
	if look == null:
		return null
	var source: SpriteFrames = LookComposer.compose(look).frames
	var ramps: Image = _ramps() if clothing.size() >= PaletteSwap.SHADES else null
	var made := SpriteFrames.new()
	made.remove_animation(&"default")
	for animation: StringName in source.get_animation_names():
		var named: String = String(animation)
		if not named.begins_with("idle_") and not named.begins_with("walk_"):
			continue
		made.add_animation(animation)
		made.set_animation_loop(animation, true)
		made.set_animation_speed(animation, source.get_animation_speed(animation))
		for at: int in source.get_frame_count(animation):
			var frame_texture: Texture2D = source.get_frame_texture(animation, at)
			if ramps != null and frame_texture != null:
				frame_texture = ImageTexture.create_from_image(PaletteSwap.swap_rows(frame_texture.get_image(), ramps, PaletteSwap.KEY_ROW, 1))
			made.add_frame(animation, frame_texture, source.get_frame_duration(animation, at))
	return made


## The standing frame: frame 0 of the composed look's `idle_down` (or of `animation`), the clothing
## recoloured.
func frame(animation: StringName = STILL_ANIMATION, index: int = 0) -> Texture2D:
	if look == null:
		return null
	var composed: ComposedLook = LookComposer.compose(look)
	if not composed.frames.has_animation(animation):
		return null
	var still: Texture2D = composed.frames.get_frame_texture(animation, index % maxi(composed.frames.get_frame_count(animation), 1))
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
