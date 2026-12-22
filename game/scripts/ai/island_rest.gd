class_name IslandRest
extends RefCounted
## la-isla-descansa: host only: while everybody alive is at sea (or waiting past it), nobody is left
## for the creatures of the island behind them to find, so they stop where they are: no brain, no
## drawing. One player back on the island (a split party, a player who joins under way) and they go on
## from there. The crossing's own creatures and the patrol never stop: what the patrol finds goes on
## the run's record after the raft has left.

var _resting: bool = false


## One physics tick of the island whose creatures are in `session`.
func step(session: CoopSession) -> void:
	var deserted: bool = is_deserted(session)
	if not deserted and not _resting:
		return
	_resting = deserted
	# While it rests this is asked of each every tick, so one that spawns meanwhile rests too.
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and may_rest(creature):
			creature.process_mode = Node.PROCESS_MODE_DISABLED if deserted else Node.PROCESS_MODE_INHERIT


## Whether nobody alive is on the island, and somebody has left it.
static func is_deserted(session: CoopSession) -> bool:
	var away: int = 0
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		if body == null or body.meters.dead:
			continue
		if not body.left_island and Crossing.ridden_by(session, peer) == null:
			return false
		away += 1
	return away > 0


## Whether `creature` belongs to the island and is no part of the patrol.
static func may_rest(creature: Creature) -> bool:
	if creature.data == null or creature.is_passing() or creature.world == null or creature.world.crossing != null:
		return false
	return not creature.data.creature_tags.has(DataEnums.CreatureTag.PATROL) and creature.data.behavior != CreatureData.Behavior.SEARCH_CAPTURE
