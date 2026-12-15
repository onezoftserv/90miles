class_name Bed
extends Interactable
## la-cama (island-generation "A bed in a house", survival-meters "A day in the family's bed"): the bed
## a POI names (PoiData.bed, a BedData): holding interact on it asks the host to lie that player down
## in it for a whole day (RestKeeper.lie_in_bed), at any hour; the host says yes, or tells them why not.
## Any number of players may lie in it. PoiFittings stands it on its POI's cell (the family's house's
## middle cell, under its roof), on every peer, under the same name. It draws a cot under a mosquito
## net, the net let down while any player sleeps in it on this peer's copy of the rest states; drawing
## never changes the simulation.

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Bed_"
const PROMPT: StringName = &"lie_in_bed"
## The island's rest keeper, a child of the session under this name.
const REST_NAME: NodePath = ^"Rest"
## Its looks: made, and slept in (the net down over a sleeper).
const ART: SpriteFrames = preload("res://assets/art/structures/cama_familia_frames.tres")
const ART_FOOT_PX: float = 2.0
const LOOK_MADE: StringName = &"made"
const LOOK_SLEPT: StringName = &"slept"

var poi: PoiData = null
var bed: BedData = null
## Host: holds that reached the keeper (tests).
var asked: int = 0

var _session: CoopSession = null
var _drawn_look: StringName = &""


## Every peer: follows `data`'s bed in `session`. Call once, with this node in the session.
func setup(session: CoopSession, data: PoiData) -> void:
	_session = session
	poi = data
	bed = data.bed if data != null else null
	hold_time_s = bed.hold_s if bed != null else 1.0
	prompt_id = PROMPT
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


## Offered to a player who could lie down at all: alive, on their feet, free, on the island and not
## already resting. Why the host may still say no (the storm, a threat, thirst) is told on the hold.
func usable_by(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or bed == null:
		return false
	if player.meters.dead or player.meters.downed or player.meters.last_stand or player.captive:
		return false
	return not player.left_island and not player.taken and player.rest_state == 0


func _physics_process(_delta: float) -> void:
	var now: StringName = look()
	if now != _drawn_look:
		_drawn_look = now
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## The look: slept in while any player of this peer's copy lies in a bed (this island has one), made
## otherwise.
func look() -> StringName:
	if _session == null:
		return LOOK_MADE
	for peer: int in _session.peer_ids():
		var body := _session.body(peer)
		if body != null and body.rest_state == PlayerBody.REST_BED:
			return LOOK_SLEPT
	return LOOK_MADE


# Host: a player's hold is done: the keeper lies them down, or tells them why not.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or _session == null or bed == null or not multiplayer.is_server():
		return
	var keeper := _session.get_node_or_null(REST_NAME) as RestKeeper
	if keeper == null:
		return
	asked += 1
	keeper.lie_in_bed(_session.peer_of(player), bed)
