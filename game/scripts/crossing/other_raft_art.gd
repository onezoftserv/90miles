class_name OtherRaftArt
extends RefCounted
## la-balsa-de-al-lao (art-pass "The other balseros' raft"): another raft on the sea with its people
## aboard, composed once from tracked art: the built raft's own frame and the people's crouched frames
## (NpcLookData). Drawing only.

const RAFT: SpriteFrames = preload("res://assets/art/structures/raft_frames.tres")
const SEATED: StringName = &"crouch_down"
const SIZE: Vector2i = Vector2i(96, 78)
## Where each person's frame goes, the ones behind first.
const SEATS: Array[Vector2i] = [Vector2i(32, 8), Vector2i(12, 18), Vector2i(51, 19)]

# Look ids joined -> the composed texture.
static var _made: Dictionary[String, Texture2D] = {}


## The raft of group `npc_id` in the run of `run_seed`: the one who talks and the run's own mates.
static func of_group(npc_id: StringName, run_seed: int) -> Texture2D:
	var crew: Array[StringName] = [npc_id]
	var data := BalserosData.of(npc_id)
	if data != null:
		crew.append_array(data.mates(run_seed, npc_id))
	return texture(crew)


static func texture(crew: Array[StringName]) -> Texture2D:
	var key: String = ",".join(PackedStringArray(crew))
	if not _made.has(key):
		_made[key] = _compose(crew)
	return _made[key]


static func _compose(crew: Array[StringName]) -> Texture2D:
	var made := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var raft: Image = RAFT.get_frame_texture(StructureArt.raft_frame(100.0), 0).get_image()
	raft.convert(Image.FORMAT_RGBA8)
	made.blit_rect(raft, Rect2i(Vector2i.ZERO, raft.get_size()), Vector2i(0, SIZE.y - raft.get_height()))
	for at: int in mini(crew.size(), SEATS.size()):
		var pose: Texture2D = NpcLookData.pose_frame_of(crew[at], SEATED)
		if pose == null:
			continue
		var figure: Image = pose.get_image()
		figure.convert(Image.FORMAT_RGBA8)
		made.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), SEATS[at])
	return ImageTexture.create_from_image(made)
