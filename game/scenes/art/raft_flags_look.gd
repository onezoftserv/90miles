class_name RaftFlagsLook
extends Node2D
## la-balsa-con-nombre (art-pass "What flies on the raft"): a pole on a corner of the raft for each player who
## bought something to fly, with that thing waving on it: a shopping bag, some boxers. Each player has the corner
## of their look slot, so the same one all run and on every screen; somebody who flies nothing has no pole. A
## child of RaftFittingsLook, it stands where the fittings do, ashore and at sea. Drawing only.

const NODE_NAME: StringName = &"FlagsLook"
## The foot of each look slot's pole, from the raft's middle: the first on the end of the frame at the bow, where
## it stands against the sea; the others in the tubes at the other corners. All are clear of the seats, and on
## something solid in every state of the raft.
const SPOTS: Array[Vector2] = [Vector2(34.0, -15.0), Vector2(36.0, 15.0), Vector2(-42.0, 11.0), Vector2(-44.0, -15.0)]
## The pole's foot in its frame, from the frame's top left corner.
const FOOT: Vector2 = Vector2(3.0, 28.0)
## How often it looks at who flies what.
const LOOK_EVERY_S: float = 0.5

static var _art: SpriteFrames = null

## Set by whoever says what flies itself (the raft's page): it asks no session.
var held: bool = false

var _shown: Array[StringName] = []
var _wait_s: float = 0.0


static func create() -> RaftFlagsLook:
	var look := RaftFlagsLook.new()
	look.name = NODE_NAME
	return look


static func art() -> SpriteFrames:
	if _art == null:
		_art = load(LaBalsa.FLAG_ART_PATH) as SpriteFrames
	return _art


func _process(delta: float) -> void:
	_wait_s -= delta
	if held or _wait_s > 0.0:
		return
	_wait_s = LOOK_EVERY_S
	step()


## Reads who flies what now, by look slot, and draws it.
func step() -> void:
	fly(flown_in(CoopSession.of(self)))


## The looks flown in `session`'s run, one entry a look slot, "" where nobody flies anything.
static func flown_in(session: CoopSession) -> Array[StringName]:
	var looks: Array[StringName] = []
	if session == null:
		return looks
	looks.resize(SPOTS.size())
	for peer_id: int in session.peer_ids():
		var body: PlayerBody = session.body(peer_id)
		if body != null and body.look_slot >= 0 and body.look_slot < looks.size():
			looks[body.look_slot] = look_of(body.pinta)
	return looks


## The look of what a player with `pinta` flies, "" for nothing.
static func look_of(pinta: String) -> StringName:
	var ware := LaBalsa.flag_ware(StringName(Pinta.flag_of(pinta)))
	return ware.look if ware != null else &""


## Draws `looks`, one a spot.
func fly(looks: Array[StringName]) -> void:
	if looks == _shown:
		return
	_shown = looks.duplicate()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for i: int in mini(_shown.size(), SPOTS.size()):
		if art().has_animation(_shown[i]):
			add_child(pole(_shown[i], SPOTS[i], i))


## What is on each pole now, in the order of SPOTS.
func shown() -> Array[StringName]:
	return _shown


## A pole with `look` on it, its foot at `foot`; `turn` sets it out of step with the others.
static func pole(look: StringName, foot: Vector2, turn: int) -> AnimatedSprite2D:
	var made := AnimatedSprite2D.new()
	made.sprite_frames = art()
	made.centered = false
	made.offset = -FOOT
	made.position = foot
	made.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	made.play(look)
	made.set_frame_and_progress(turn % maxi(art().get_frame_count(look), 1), 0.25 * turn)
	return made
