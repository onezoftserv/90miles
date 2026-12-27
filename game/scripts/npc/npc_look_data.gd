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
## la-gente-tambien: the still frames other than the standing one that somebody asks for by themselves.
const STILLS: Array[StringName] = [&"crouch_down", &"swim_down", &"sit_down", &"float_down", &"stroke_up"]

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
# los-otros-balseros: NPC id -> every animation of its look, recoloured.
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


## los-otros-balseros, la-gente-tambien: every animation of NPC `id`'s look (standing, walking and all the
## body's gestures), the clothing recoloured, for a figure that moves; null for an NPC with no look file.
## Its first standing, crouched and swimming frames are the very textures `frame_of` and `pose_frame_of`
## give, so a figure at rest shows the same picture as its portrait.
static func frames_of(id: StringName) -> SpriteFrames:
	if not _walks.has(id):
		var found := of(id)
		var made: SpriteFrames = found.walking() if found != null else null
		if made != null:
			made.set_frame(STILL_ANIMATION, 0, frame_of(id))
			for still: StringName in STILLS:
				if made.has_animation(still):
					made.set_frame(still, 0, pose_frame_of(id, still))
		_walks[id] = made
	return _walks[id]


## la-gente-tambien: the top of NPC `id`'s drawn head when it stands, from its feet position (negative).
static func head_y_of(id: StringName) -> float:
	var found := of(id)
	if found == null or found.look == null:
		return PlayerPose.OFFSET.y
	return float(LookComposer.compose(found.look).head_anchor(&"walk") + BodyArt.standard().head_gap_px)


## los-otros-balseros: this look's own `frames_of`.
func walking() -> SpriteFrames:
	if look == null:
		return null
	var composed: ComposedLook = LookComposer.compose(look)
	var source: SpriteFrames = composed.frames
	# la-gente-tambien: the two sheets are recoloured whole, once a look.
	var own: Dictionary[Texture2D, Texture2D] = {}
	if clothing.size() >= PaletteSwap.SHADES:
		var ramps: Image = _ramps()
		own[composed.texture] = ImageTexture.create_from_image(PaletteSwap.swap_sheet(composed.image, ramps, PaletteSwap.KEY_ROW, 1))
		if composed.gesture_texture != null:
			own[composed.gesture_texture] = ImageTexture.create_from_image(PaletteSwap.swap_sheet(composed.gesture_image, ramps, PaletteSwap.KEY_ROW, 1))
	var made := SpriteFrames.new()
	made.remove_animation(&"default")
	for animation: StringName in source.get_animation_names():
		made.add_animation(animation)
		made.set_animation_loop(animation, source.get_animation_loop(animation))
		made.set_animation_speed(animation, source.get_animation_speed(animation))
		for at: int in source.get_frame_count(animation):
			var drawn := source.get_frame_texture(animation, at) as AtlasTexture
			var region := AtlasTexture.new()
			region.atlas = own.get(drawn.atlas, drawn.atlas)
			region.region = drawn.region
			made.add_frame(animation, region, source.get_frame_duration(animation, at))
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
