class_name InteractionPicker
extends RefCounted
## Chooses which interactable a player's interact press goes to: among the enabled ones within
## a tile and a half (REACH_PX), the highest priority, then the nearest; on a full tie the first listed. lo-que-si-puedes: a thing the
## player's bag has no room for comes after everything they can do, whatever its priority: a plank lying
## in the raft's site no longer takes the button from building the raft with "Pesa mucho".

const REACH_PX: float = 24.0


## `exclude_parent`: interactables that are children of this node (the player's own) are skipped,
## and so are those that refuse it (`usable_by`).
static func pick(origin: Vector2, candidates: Array[Interactable], exclude_parent: Node = null) -> Interactable:
	var best: Interactable = null
	var best_distance: float = INF
	var best_fits: bool = false
	for candidate: Interactable in candidates:
		if not is_instance_valid(candidate) or not candidate.enabled:
			continue
		if exclude_parent != null and candidate.get_parent() == exclude_parent:
			continue
		if exclude_parent != null and not candidate.usable_by(exclude_parent):
			continue
		var distance: float = candidate.distance_from(origin)
		if distance > REACH_PX:
			continue
		var fits: bool = _fits(candidate, exclude_parent)
		var outranks: bool = best == null or (fits and not best_fits) or (fits == best_fits and candidate.priority > best.priority)
		if outranks or (fits == best_fits and candidate.priority == best.priority and distance < best_distance):
			best = candidate
			best_fits = fits
			best_distance = distance
	return best


# Whether a press on `candidate` does something for the player's bag: false only for a thing that would
# go in it, does not fit and cannot be drunk on the spot.
static func _fits(candidate: Interactable, player: Node) -> bool:
	if not player is PlayerBody:
		return true
	var key: StringName = BagRoom.row_key(candidate, player as PlayerBody)
	return key.is_empty() or key == BagRoom.SIP_KEY
