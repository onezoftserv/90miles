class_name CrossingBottle
extends RefCounted
## botella-al-mar (crossing "Bottle with a note"): the crossing's side of the bottle. The bottle is
## a flotsam beat of the plan whose piece is BottleTuning.PIECE_ID: it drifts down a lane and is
## taken like any piece (a hold from the deck, a swimmer's touch), but it is no item: the host tells
## the run's bottle keeper, which owes the party a wreck on the next island, and the rider who took
## it reads the note on their own HUD. The keeper is a child named "Botella" of the run's island
## keeper and is reached by name and by method, never by class: naming it here would load the
## island's travel in a cycle (see Crossing.launch). A crossing with no keeper (a test, a session
## with no journey) still lets the bottle be taken; nothing more comes of it.
## The play state's "bottle" is the rider who took it (0 for nobody) and when.

const KEEPER_NAME: StringName = &"Botella"

var tuning: BottleTuning = BottleTuning.standard()
## The rider who fished the bottle out, or 0; and when (crossing time).
var taker: int = 0
var taken_at_s: float = -1.0


## The bottle's index in `tuning`'s flotsam table, or −1.
static func piece(tuning: CrossingTuning) -> int:
	return tuning.flotsam_items.find(BottleTuning.PIECE_ID)


## The run's bottle keeper in `session`, or null.
static func keeper(session: Node) -> Node:
	if session == null:
		return null
	for child: Node in session.get_children():
		var found: Node = child.get_node_or_null(NodePath(KEEPER_NAME))
		if found != null and found.has_method(&"found") and found.has_method(&"spent"):
			return found
	return null


## Host: `plan` as this run may meet it: without its bottle once the run has found its share, or on the
## `last` crossing: the note speaks of the next island, and there is none (sin-proxima-isla). cuento-completo: the
## same for one that lands where there is no sand to plant its pole in (the buoy).
static func allowed(plan: CrossingPlan, session: Node, tuning: CrossingTuning, last: bool = false) -> CrossingPlan:
	var bottle_keeper: Node = keeper(session)
	var index: int = piece(tuning)
	if plan == null or bottle_keeper == null or index < 0 or plan.find_piece(index) < 0 or not (last or bottle_keeper.call(&"spent")):
		return plan
	return plan.without_piece(index)


## Host: `peer` fished the bottle out.
func fished(crossing: Crossing, peer: int) -> void:
	if taker != 0:
		return
	_set_taker(crossing, peer, crossing.elapsed_s)
	var bottle_keeper: Node = keeper(crossing.session())
	if bottle_keeper != null:
		bottle_keeper.call(&"found", peer)
	crossing.touch()


## The play state's value.
func to_array() -> Array:
	return [taker, taken_at_s]


## Clients: the host's taker and take time. A rider who took it on this peer reads the note; one who
## comes back later in the crossing has read it already (lo-ya-dicho). Malformed values change nothing.
func read(value: Variant, crossing: Crossing) -> void:
	if not value is Array or (value as Array).size() != 2 or taker != 0:
		return
	var pair: Array = value
	if not pair[0] is int or pair[0] == 0 or not crossing.peers().has(pair[0]):
		return
	if not (pair[1] is float or pair[1] is int) or not is_finite(float(pair[1])):
		return
	_set_taker(crossing, pair[0], float(pair[1]))


## coop-reconnect.
func rebind(old_peer: int, new_peer: int) -> void:
	if taker == old_peer:
		taker = new_peer


## The line every rider reads now in `locale`, or "".
func line_for(crossing: Crossing, locale: String) -> String:
	var now: float = crossing.elapsed_s
	if taken_at_s >= 0.0 and now >= taken_at_s and now < taken_at_s + tuning.line_s:
		return CrossingText.pick(tuning.fished, locale)
	return ""


func _set_taker(crossing: Crossing, peer: int, at_s: float) -> void:
	taker = peer
	taken_at_s = at_s
	if crossing.elapsed_s >= at_s + tuning.line_s:
		return
	var session := crossing.session()
	if session == null or not session.is_inside_tree() or session.multiplayer.get_unique_id() != peer:
		return
	var bottle_keeper: Node = keeper(session)
	if bottle_keeper != null and bottle_keeper.has_method(&"read_note"):
		bottle_keeper.call(&"read_note")
