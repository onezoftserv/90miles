class_name CompanySounds
extends Node
## los-pasos-ajenos: one per peer, under the run's HUD beside GuardSounds. Until now only this peer's own player made a
## sound as they walked. Each frame it reads where everybody else is and plays:
## - A step for each stride of the nearest few who walk near this peer's player: a soldier's boots, a teammate's and a
##   companion's own feet on the ground under them, and the small feet of a dead friend who came back as a crab.
## - A snore now and then for each player asleep, this one's own as well.
## - What friends do together (entre-socios), as every peer is told of it: a throw, and the catch or the bonk where it
##   lands; the hand game's dare, count, hands and end; and somebody new, hidden aboard or at the door.
## Its dice (the pause between two snores) are its own. It writes nothing to the session, adds no synced property and
## draws none of the game's random numbers, so it never changes the simulation, and it is the same solo and offline.

const TILE_PX: float = 16.0
## PlayerBody.rest_state of somebody asleep, whatever they sleep on.
const ASLEEP: Array[int] = [PlayerBody.REST_SIESTA, PlayerBody.REST_SLEEP, PlayerBody.REST_BED, PlayerBody.REST_WAIT]


## Somebody who may be walking, as this frame finds them.
class Walker:
	extends RefCounted
	var key: int = 0
	var at: Vector2 = Vector2.ZERO
	var id: StringName = &""
	var db: float = 0.0
	var stride: float = 1.0
	var reach: float = 1.0
	var tiles: float = 0.0


## What is heard where `peer`'s player stands, `left_s` from now.
class Later:
	extends RefCounted
	var id: StringName = &""
	var peer: int = 0
	var db: float = 0.0
	var left_s: float = 0.0


var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: CompanySoundTuning = null
## Which step each ground gives, as this player's own (PatrolCues).
var ground: PatrolCueTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()

var _dice := RandomNumberGenerator.new()
# By node: where they were last frame, the part of a stride walked since the last step, and the foot it falls on.
var _last_at: Dictionary[int, Vector2] = {}
var _strides: Dictionary[int, float] = {}
var _other_foot: Dictionary[int, bool] = {}
# By peer: seconds to a sleeper's next snore.
var _snores: Dictionary[int, float] = {}
var _soon: Array[Later] = []
var _bound: bool = false


func _init() -> void:
	name = "CompanySounds"
	_dice.randomize()


func _process(delta: float) -> void:
	step(EarClock.s(delta))


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = CompanySoundTuning.standard()
	if ground == null:
		ground = load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning
	out.bind(run_session, peer_id)
	if not session.item_tossed.is_connected(_on_tossed):
		session.item_tossed.connect(_on_tossed)
		Suertes.of(session).told.connect(_on_told)
		Llegadas.of(session).arrived.connect(_on_arrived)
	_bound = true
	step(0.0)


## The dice's seed, for a check that wants the same night twice.
func seed_dice(value: int) -> void:
	_dice.seed = value


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_step_soon(delta)
	var own: PlayerBody = EarSpot.body(session, local_peer)
	if not is_instance_valid(own):
		_last_at.clear()
		return
	_step_walkers(own)
	_step_sleepers(own, delta)


# --- steps ----------------------------------------------------------------------------------------

func _step_walkers(own: PlayerBody) -> void:
	var near: Array[Walker] = []
	var seen: Dictionary[int, Vector2] = {}
	var ear: Vector2 = EarSpot.at(session, local_peer)
	for walker: Walker in _walkers(own):
		seen[walker.key] = walker.at
		walker.tiles = walker.at.distance_to(ear) / TILE_PX
		if walker.tiles <= walker.reach:
			near.append(walker)
	near.sort_custom(func(a: Walker, b: Walker) -> bool: return a.tiles < b.tiles)
	for i: int in mini(near.size(), tuning.most_walkers):
		_walk(near[i], ear)
	for key: int in _last_at.keys():
		if not seen.has(key):
			_strides.erase(key)
			_other_foot.erase(key)
	_last_at = seen


# Everybody but this peer's own player who is on their feet ashore.
func _walkers(own: PlayerBody) -> Array[Walker]:
	var found: Array[Walker] = []
	var ride: Crossing = Crossing.ridden_by(session, EarSpot.peer(session, local_peer))
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if peer != local_peer and is_instance_valid(body) and _on_foot(body):
			var friend: Walker = _walker(body, _step_id(body, own, Crossing.ridden_by(session, peer)), tuning.friend_db + ground.ground_level_db(body.movement_state, false), tuning.friend_tiles)
			# camina-parejo: they are heard to walk as they are seen to, evenly.
			friend.at += body.drawn_off
			found.append(friend)
	for node: Node in session.entities.get_children():
		if node.is_queued_for_deletion():
			continue
		if node is Creature and node.is_in_group(FreeHandle.SOLDIER_GROUP):
			found.append(_walker(node as Creature, tuning.boot_id, 0.0, tuning.boot_tiles))
		elif node is CompanionBody and (node as CompanionBody).visible and (node as CompanionBody).alive and not (node as CompanionBody).fled:
			var friend := node as CompanionBody
			found.append(_walker(friend, _step_id(friend, own, ride), tuning.friend_db + ground.walk_db, tuning.friend_tiles))
	var crabs: Cangrejos = _crabs()
	if crabs != null:
		for peer: int in crabs.looks:
			var crab: Walker = _walker(crabs.looks[peer], tuning.crab_id, 0.0, tuning.friend_tiles)
			crab.stride = tuning.crab_stride_tiles
			found.append(crab)
	return found


# The dead who walk as crabs, or null when nobody ever did (Cangrejos.of would make the node).
func _crabs() -> Cangrejos:
	return session.get_node_or_null(NodePath(Cangrejos.NODE_NAME)) as Cangrejos


func _walker(node: Node2D, id: StringName, db: float, reach: float) -> Walker:
	var made := Walker.new()
	made.key = node.get_instance_id()
	made.at = node.global_position
	made.id = id
	made.db = db
	made.stride = tuning.stride_tiles
	made.reach = reach
	return made


static func _on_foot(body: PlayerBody) -> bool:
	if body.left_island or body.downed or body.captive or body.taken or (body.meters != null and body.meters.dead):
		return false
	return not StepNoise.in_water(body.movement_state) and body.movement_state != MovementStep.Move.DRAGGED


# What a step of `node`'s sounds like: the deck's aboard `ride`, as this peer's own (PatrolCues), else the ground's.
func _step_id(node: Node2D, own: PlayerBody, ride: Crossing) -> StringName:
	return ride.route.deck_step_id if ride != null else ground.ground_cue(_ground_under(node, own))


static func _ground_under(node: Node2D, own: PlayerBody) -> DataEnums.Terrain:
	if own.terrain == null:
		return DataEnums.Terrain.BEACH
	return own.terrain.terrain_at(Vector2i((node.position / TILE_PX).floor()))


# `walker` moved since the last frame: a step when that fills a stride.
func _walk(walker: Walker, ear: Vector2) -> void:
	if not _last_at.has(walker.key):
		return
	var moved: float = walker.at.distance_to(_last_at[walker.key]) / TILE_PX
	if moved <= 0.0001:
		return
	if moved > tuning.jump_tiles:
		_strides[walker.key] = 0.0
		return
	var stride: float = _strides.get(walker.key, 0.0) + moved / walker.stride
	_strides[walker.key] = fmod(stride, 1.0)
	if stride < 1.0:
		return
	var other: bool = _other_foot.get(walker.key, false)
	_other_foot[walker.key] = not other
	var lost: Variant = tuning.distance_db(walker.tiles, walker.reach)
	if lost != null:
		var side: float = tuning.side(walker.at.x - ear.x, TILE_PX)
		out.play(walker.id, walker.db + float(lost) + (ground.other_foot_db if other else 0.0), side, ground.other_foot_pitch if other else 1.0, StringName("others_%s" % walker.id))


# --- sleep ----------------------------------------------------------------------------------------

func _step_sleepers(own: PlayerBody, delta: float) -> void:
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body) or not ASLEEP.has(body.rest_state) or (body.meters != null and body.meters.dead):
			_snores.erase(peer)
			continue
		if not _snores.has(peer):
			_snores[peer] = tuning.snore_after_s + _dice.randf() * (tuning.snore_gap_s.y - tuning.snore_gap_s.x)
			continue
		_snores[peer] -= delta
		if _snores[peer] > 0.0:
			continue
		_snores[peer] = _dice.randf_range(tuning.snore_gap_s.x, tuning.snore_gap_s.y)
		var pitch: float = tuning.snore_pitch + tuning.snore_pitch_step * float(posmod(body.look_slot, 4))
		if body == own:
			out.play(tuning.snore_id, tuning.own_snore_db, 0.0, pitch)
		else:
			out.place(tuning.snore_id, body.global_position, 0.0, 0.0, pitch)


# --- what friends do together ---------------------------------------------------------------------

func _on_tossed(from_peer: int, to_peer: int, _item_id: StringName, caught: bool) -> void:
	var giver: PlayerBody = session.body(from_peer)
	var to: PlayerBody = session.body(to_peer)
	if giver == null or to == null:
		return
	var db: float = _part_db([from_peer, to_peer])
	out.place(tuning.throw_id, giver.global_position, db)
	var landing := Later.new()
	landing.id = tuning.caught_id if caught else tuning.missed_id
	landing.peer = to_peer
	landing.db = db
	landing.left_s = TossTuning.standard().fly_s(giver.global_position.distance_to(to.global_position)) if caught else tuning.missed_after_s
	_soon.append(landing)


func _step_soon(delta: float) -> void:
	for later: Later in _soon.duplicate():
		later.left_s -= delta
		if later.left_s <= 0.0:
			_soon.erase(later)
			_by(later.id, later.peer, later.db)


func _on_told(moment: Suertes.Moment, one: int, other: int) -> void:
	var id: StringName = tuning.dare_id
	match moment:
		Suertes.Moment.ROUND:
			id = tuning.count_id
		Suertes.Moment.HANDS:
			id = tuning.shown_id
		Suertes.Moment.LOST:
			id = tuning.lost_id
		Suertes.Moment.DRAW:
			id = tuning.draw_id
	_by(id, one, _part_db([one, other]))


# News to the whole party, wherever each of them is: only its side tells where.
func _on_arrived(peer: int, how: Llegadas.How, _nth: int, _brought: bool) -> void:
	var body: PlayerBody = session.body(peer)
	var side: float = out.bearing(body.global_position) if body != null and how != Llegadas.How.AHEAD else 0.0
	out.play(tuning.stowaway_id if how == Llegadas.How.ABOARD else tuning.newcomer_id, 0.0, side)


# 0 when the listener is one of `peers`, else softer.
func _part_db(peers: Array[int]) -> float:
	return 0.0 if peers.has(EarSpot.peer(session, local_peer)) else tuning.others_db


func _by(id: StringName, peer: int, db: float) -> void:
	var body: PlayerBody = session.body(peer)
	if body != null:
		out.place(id, body.global_position, db)
