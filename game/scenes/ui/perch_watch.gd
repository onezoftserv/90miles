class_name PerchWatch
extends Node
## el-galleguito (creatures-ai "The final gull's lines"): what the players say about a perch rider
## (the galleguito on the last crossing), over their heads. Every peer runs it over every player, from
## what every peer already has: whose head the gull sits on (`Creature.perch_peer`) and its thefts
## (`theft_serial`, `theft_peer`), so a teammate's line shows over them with no message sent and a
## lone player hears their own (MeterVoices' way). The lines are the creature's data (CreatureData
## "Perch ride"):
## - the player it lands on, the first time it lands on them, says its rider line;
## - the first other living rider in peer order within sight of it says its seen line, a moment after
##   its first landing (chosen as it speaks, so every peer reads positions that have settled since the
##   landing: a joiner's or a teleported rider's position can come a frame after the gull's);
## - the player it robbed says its theft line, at each theft;
## - its rider says its dropping line once it has sat on their head its dropping time in all.
## Each is said once a gull, the theft line once a theft. A line waits while a screen is over the run
## or a bubble is over its speaker, and goes with its gull; a speaker who cannot speak says nothing.
## The first look at a gull is silent, so a joiner (or a watch made mid-ride) tells nothing of what it
## did not see but the thefts to come. Feedback only: it reads the creatures and adds bubbles, never
## changes the simulation.

## A line was put over `peer_id`'s player: the line's id.
signal line_spoken(peer_id: int, line_id: StringName)

const NODE_NAME: StringName = &"PerchWatch"
## A rider sees the landing from this many tiles (the album's sight).
const SIGHT_TILES: float = 7.0
## The seen line waits this long after the landing, so it answers the rider's.
const SEEN_DELAY_S: float = 2.0

var session: CoopSession = null
## Whether the HUD wants no new line now (a screen is up).
var screen_shown: bool = false
## Every line said, in order, with its speaker's peer (tests read them).
var said: Array[StringName] = []
var said_by: Array[int] = []
var last_line: String = ""

## Per gull (by instance id): what this peer has seen of it.
var _gulls: Dictionary[int, Gull] = {}
var _pending: Array[Pending] = []


## What one peer has seen of one gull.
class Gull extends RefCounted:
	var perch_peer: int = 0
	var theft_serial: int = 0
	## Peers whose heads it has landed on (their rider line said or due).
	var landed_on: Dictionary[int, bool] = {}
	var seen_said: bool = false
	var dropping_said: bool = false
	## Seconds it has sat on each peer's head.
	var head_s: Dictionary[int, float] = {}


## A line waiting to be said over `peer`'s player. A seen line's speaker is chosen when it is due
## (`peer` 0 until then): a witness of the landing on `rider`'s head.
class Pending extends RefCounted:
	var gull_id: int = 0
	var peer: int = 0
	var rider: int = 0
	var line: DialogueLineData = null
	var wait_s: float = 0.0


func _init() -> void:
	name = NODE_NAME


func _process(delta: float) -> void:
	step(delta)


## Follows `run_session`'s creatures from now on.
func bind(run_session: CoopSession) -> void:
	session = run_session
	_gulls.clear()
	_pending.clear()


## `delta` seconds of watching: reads every perch rider, queues what its moments call for, and says
## the lines that can be said now.
func step(delta: float) -> void:
	# The run's session goes before its HUD when a run ends.
	if not is_instance_valid(session) or not session.is_inside_tree():
		return
	var live: Dictionary[int, bool] = {}
	for node: Node in session.get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if not _speaks_about(creature):
			continue
		var id: int = creature.get_instance_id()
		live[id] = true
		if not _gulls.has(id):
			_gulls[id] = _first_look(creature)
			continue
		_watch(_gulls[id], creature, id, delta)
	for id: int in _gulls.keys():
		if not live.has(id):
			_gulls.erase(id)
	_say(delta, live)


## Whether `creature` is a perch rider of this session with lines to say.
func _speaks_about(creature: Creature) -> bool:
	if creature == null or creature.data == null or creature.is_queued_for_deletion() or not session.is_ancestor_of(creature):
		return false
	var data: CreatureData = creature.data
	if data.behavior != CreatureData.Behavior.PERCH_RIDE:
		return false
	return data.perch_rider_line != null or data.perch_seen_line != null or data.perch_theft_line != null or data.perch_dropping_line != null


# A gull seen for the first time: what it is now is kept, and nothing is said of it.
func _first_look(creature: Creature) -> Gull:
	var gull := Gull.new()
	gull.perch_peer = creature.perch_peer
	gull.theft_serial = creature.theft_serial
	if creature.perch_peer != 0:
		gull.landed_on[creature.perch_peer] = true
		gull.seen_said = true
		gull.dropping_said = true
	return gull


func _watch(gull: Gull, creature: Creature, id: int, delta: float) -> void:
	var data: CreatureData = creature.data
	var now: int = creature.perch_peer
	if now != gull.perch_peer:
		gull.perch_peer = now
		if now != 0 and not gull.landed_on.has(now):
			gull.landed_on[now] = true
			_queue(id, now, data.perch_rider_line, 0.0)
		if now != 0 and not gull.seen_said:
			gull.seen_said = true
			var seen := _queue(id, 0, data.perch_seen_line, SEEN_DELAY_S)
			if seen != null:
				seen.rider = now
	if creature.theft_serial != gull.theft_serial:
		gull.theft_serial = creature.theft_serial
		if creature.theft_peer != 0:
			_queue(id, creature.theft_peer, data.perch_theft_line, 0.0)
	if now != 0 and not gull.dropping_said and data.perch_dropping_line != null and data.perch_dropping_after_s > 0.0:
		var sat: float = gull.head_s.get(now, 0.0) + delta
		gull.head_s[now] = sat
		if sat >= data.perch_dropping_after_s:
			gull.dropping_said = true
			_queue(id, now, data.perch_dropping_line, 0.0)


## The first living rider in peer order, other than `rider`, within sight of `creature`; 0 when
## nobody else sees it land (solo).
func _witness(creature: Creature, rider: int) -> int:
	if creature == null:
		return 0
	var sight_px: float = SIGHT_TILES * CreatureNav.TILE
	# peer_ids() is sorted, so every peer names the same witness from the same settled positions.
	for peer: int in session.peer_ids():
		if peer == rider:
			continue
		var body: PlayerBody = session.body(peer)
		if body == null or body.meters == null or body.meters.dead:
			continue
		if body.global_position.distance_to(creature.global_position) <= sight_px:
			return peer
	return 0


func _queue(id: int, peer: int, line: DialogueLineData, wait_s: float) -> Pending:
	if line == null:
		return null
	var pending := Pending.new()
	pending.gull_id = id
	pending.peer = peer
	pending.line = line
	pending.wait_s = wait_s
	_pending.append(pending)
	return pending


# Says each waiting line whose time came and whose speaker is free; drops one whose gull went, or
# whose speaker is gone or cannot speak, and a seen line nobody saw.
func _say(delta: float, live: Dictionary[int, bool]) -> void:
	var kept: Array[Pending] = []
	for pending: Pending in _pending:
		if not live.has(pending.gull_id):
			continue
		pending.wait_s -= delta
		if pending.peer == 0:
			if pending.wait_s > 0.0:
				kept.append(pending)
				continue
			pending.peer = _witness(instance_from_id(pending.gull_id) as Creature, pending.rider)
			if pending.peer == 0:
				continue
		var speaker: PlayerBody = session.body(pending.peer)
		if speaker == null or (speaker.meters != null and speaker.meters.dead):
			continue
		if pending.wait_s > 0.0 or screen_shown or speaker.has_node(NodePath(CoopSession.BUBBLE_NAME)):
			kept.append(pending)
			continue
		if not ConditionCheck.can_speak(speaker):
			continue
		var locale: String = CoopSession.locale_of(session)
		var her: bool = speaker.is_woman()
		var text: String = OtrosOjos.say(session, pending.line.id, pending.line.text_in(locale, false, her), locale, her)
		session.show_bubble(speaker, text)
		said.append(pending.line.id)
		said_by.append(pending.peer)
		last_line = text
		line_spoken.emit(pending.peer, pending.line.id)
	_pending = kept
