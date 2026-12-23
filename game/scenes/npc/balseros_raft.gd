class_name BalserosRaft
extends Sprite2D
## la-balsa-del-motor (art-pass "The broken raft ashore"): the raft of a group of other balseros, beached
## beside them: the built raft's own frames, breaking up until their favour is done. A child of the
## talker's NpcBody on every peer; drawing only.

const NAME: StringName = &"Raft"
const FRAMES: SpriteFrames = preload("res://assets/art/structures/raft_frames.tres")
## The integrity each state is drawn at (StructureArt.raft_frame).
const WHOLE: float = 100.0
const BROKEN: float = 10.0

var fixed: bool = false


func _init() -> void:
	name = NAME
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# la-balsa-de-verdad: underfoot, as the players' own beached raft is, so nobody by it stands behind it.
	z_index = StructureLook.UNDERFOOT_Z
	add_to_group(&"art_view")
	# No bush grows through its deck.
	add_to_group(GrowthView.LAID_GROUP)
	show_fixed(false)


func show_fixed(now: bool) -> void:
	fixed = now
	texture = FRAMES.get_frame_texture(StructureArt.raft_frame(WHOLE if fixed else BROKEN), 0)
