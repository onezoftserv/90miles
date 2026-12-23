class_name LidGive
extends RefCounted
## las-manos-en-la-obra D11 (art-pass "Things open and give"): in the last moments of a hold that opens
## something shut (a chest, a cache), the thing shakes under the hands: its lid is about to give. One per
## peer, under WorkFx, for every player's hold as this peer has it (`BodyTask`). Drawing only (`DrawnShift`);
## "Reducir destellos" stills it, as it stills the work's wobble.

const OPENS: Array[StringName] = [&"open_chest", &"cave_cache", &"dig_cache", &"dig_cache_tool", &"force_lock"]
const GIVES_S: float = 0.3
const BEAT_S: float = 1.0 / 12.0
const MATCH_PX: float = 4.0

var _held: Dictionary[int, Node2D] = {}


func step(session: CoopSession) -> void:
	var now: Dictionary[int, Node2D] = {}
	for node: Node in session.players.get_children():
		var body := node as PlayerBody
		if body == null or body.is_queued_for_deletion() or HurtCues.reduce_flashes:
			continue
		# What the hand works where it stands (a line, a net) opens nothing.
		if body.interaction_hold != null and is_instance_valid(body.interaction_hold.target) and body.interaction_hold.target is HandWork:
			continue
		var task: BodyTask = BodyTask.of(body)
		if task == null or not OPENS.has(task.prompt_id) or task.takes_s - task.done_s() > GIVES_S:
			continue
		var thing: Node2D = _drawn_at(session, task.at)
		if thing != null:
			now[thing.get_instance_id()] = thing
			DrawnShift.shift(thing, Vector2(1.0 if floori(task.done_s() / BEAT_S) % 2 == 0 else -1.0, 0.0))
	for key: int in _held:
		if not now.has(key) and is_instance_id_valid(key):
			DrawnShift.shift(instance_from_id(key) as Node2D, Vector2.ZERO)
	_held = now


# What draws itself where the hold works: the interactable, or what it stands in.
static func _drawn_at(session: CoopSession, at: Vector2) -> Node2D:
	for node: Node in session.get_tree().get_nodes_in_group(Interactable.GROUP):
		var thing := node as Interactable
		if thing == null or thing.multiplayer != session.multiplayer or thing.global_position.distance_to(at) > MATCH_PX:
			continue
		if thing.has_method(&"look"):
			return thing
		var holder := thing.get_parent() as Node2D
		return holder if holder is Chest or (holder != null and holder.has_method(&"look")) else null
	return null
