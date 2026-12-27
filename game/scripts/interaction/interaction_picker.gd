class_name InteractionPicker
extends RefCounted
## Chooses which interactable a player's interact press goes to: among the enabled ones within
## a tile and a half (REACH_PX), the highest priority, then the nearest; on a full tie the first listed. lo-que-si-puedes: a thing the
## player's bag has no room for comes after everything they can do, whatever its priority: a plank lying
## in the raft's site no longer takes the button from building the raft with "Pesa mucho".
## cada-cosa-a-mano: a long thing (the raft, its site) is within reach from anywhere on its picture, but which
## is nearer is told from each thing's own spot, so what stands beside the raft, or under its far end, still
## gets the press of whoever stands at it: the fishing boat two tiles off the site, a palm, a balsero.
## And a loose find on the very spot of something fixed (cigars at the generator, wood on a palm's foot)
## comes first, or nobody could ever take it: once it is in the bag the other answers.
## a-la-primera: a thing drawn wide (the bench) is as near as the nearest spot of its width, and words (a
## sign, a page under a stone) beside one count a little farther than they are, so a sign planted in front of the first
## bench no longer takes the press of whoever stands at the bench. The host and every client pick alike.
## la-que-falta: a building site that waits for something the player has not got gives the press to the piece of
## it lying within reach.
## lo-que-el-ciclon-se-lleva: and the bench gives it to a site ordered at it that the player can put something in or build.
## con-quien-hablas: someone to talk to goes before a fixed thing (a palm, a bench, a post, a sign) that is
## not clearly nearer: by PERSON_LEAD_PX at least, so the thing still answers from its other side. An animal, a
## find (a heavy one too, or set down beside somebody it could not be lifted again), a teammate and a way off
## the island give way to nobody: with those the rules above decide.

const REACH_PX: float = 24.0
## con-quien-hablas: how much nearer than a person a fixed thing must be to be chosen before them. Two that
## stand a tile apart (16 px) leave each side its own; half a tile would hand a step's difference to the palm.
const PERSON_LEAD_PX: float = 10.0
## cada-cosa-a-mano: two things this close to equally near are on the same spot.
const SAME_SPOT_PX: float = 0.5


## `exclude_parent`: interactables that are children of this node (the player's own) are skipped,
## and so are those that refuse it (`usable_by`).
static func pick(origin: Vector2, candidates: Array[Interactable], exclude_parent: Node = null) -> Interactable:
	var best: Interactable = null
	var best_distance: float = INF
	var best_fits: bool = false
	var person: Interactable = null
	var person_distance: float = INF
	var answering: Array[Interactable] = []
	# Words give way at a place of work and nowhere else: a find beside a sign does not take its reader's press.
	var at_work: bool = false
	for candidate: Interactable in candidates:
		if is_instance_valid(candidate) and _answers(candidate, origin, exclude_parent):
			answering.append(candidate)
			at_work = at_work or candidate.half_width_px > 0.0
	for candidate: Interactable in answering:
		var distance: float = candidate.spot_distance(origin, exclude_parent) + (candidate.yields_px if at_work else 0.0)
		if candidate.is_person and distance < person_distance:
			person = candidate
			person_distance = distance
		var fits: bool = _fits(candidate, exclude_parent)
		var outranks: bool = best == null or (fits and not best_fits) or (fits == best_fits and candidate.priority > best.priority)
		if outranks or (fits == best_fits and candidate.priority == best.priority and _nearer(candidate, distance, best, best_distance)):
			best = candidate
			best_fits = fits
			best_distance = distance
	if best != null and best.get_parent() is BuildSite:
		best = (best.get_parent() as BuildSite).first_wanted(best, answering, origin, exclude_parent as PlayerBody)
	elif best != null and best.get_parent() is Workbench:
		best = (best.get_parent() as Workbench).site_first(best, answering, origin, exclude_parent as PlayerBody)
	if person != null and person.priority == best.priority and _gives_way(best) and person_distance <= best_distance + PERSON_LEAD_PX:
		return person
	return best


# Whether `candidate` answers a press made at `origin` by `exclude_parent` at all.
static func _answers(candidate: Interactable, origin: Vector2, exclude_parent: Node) -> bool:
	# telefono-humilde: the reach first, which most of an island is out of and costs least to ask.
	if not candidate.enabled or not candidate.reaches(origin, REACH_PX):
		return false
	return exclude_parent == null or (candidate.get_parent() != exclude_parent and candidate.usable_by(exclude_parent))


# con-quien-hablas: whether `thing` lets a person about as near go first: it is fixed, and no way off.
static func _gives_way(thing: Interactable) -> bool:
	var whose: Node = thing.get_parent()
	return not thing.is_person and whose is not WorldItem and whose is not Creature and thing is not HeavyHandle and thing is not RouteSighting and thing.prompt_player() == null


## bota-algo: the thing within reach that would have the press before `picked` if the bag had room for it. Asked at
## sea, where a paddle or the lashing is always in reach and a coconut comes before them. Null for none.
static func passed_over(origin: Vector2, candidates: Array[Interactable], player: PlayerBody, picked: Interactable) -> Interactable:
	var best: Interactable = picked
	for candidate: Interactable in candidates:
		if best == null or not is_instance_valid(candidate) or not candidate.enabled or candidate.priority <= best.priority:
			continue
		if candidate.distance_from(origin) <= REACH_PX and candidate.usable_by(player) and not _fits(candidate, player):
			best = candidate
	return best if best != picked else null


# cada-cosa-a-mano: whether `candidate`, `distance` away, goes before `best` of the same standing: the nearer
# does; on the same spot a loose find goes before a fixed thing, and the first listed before another.
static func _nearer(candidate: Interactable, distance: float, best: Interactable, best_distance: float) -> bool:
	var loose: bool = candidate.get_parent() is WorldItem
	if loose != (best.get_parent() is WorldItem) and candidate.global_position.distance_to(best.global_position) < SAME_SPOT_PX:
		return loose
	return distance < best_distance


# Whether a press on `candidate` does something for the player's bag: false only for a thing that would
# go in it, does not fit and cannot be drunk on the spot.
static func _fits(candidate: Interactable, player: Node) -> bool:
	if not player is PlayerBody:
		return true
	var key: StringName = BagRoom.row_key(candidate, player as PlayerBody)
	return key.is_empty() or key == BagRoom.SIP_KEY
