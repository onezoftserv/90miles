class_name CompanySounds
extends Node
## los-pasos-ajenos: one per peer, under the run's HUD beside GuardSounds. Until now only this peer's own player made a
## sound as they walked. Each frame it reads where everybody else is and plays:
## - A step for each stride of the nearest few who walk near this peer's player: a soldier's boots, a teammate's and a
##   companion's own feet on the ground under them, and the small feet of a dead friend who came back as a crab.
##   con-el-oido-puesto: and a stroke for each few tiles a teammate swims. cuando-toca-el-agua: one drawn on their feet in
##   the shallows wades, as this peer's own player does (PatrolCues).
## - A snore now and then for each player asleep, this one's own as well. quien-toca-se-oye: but not this one's while
##   they lie with one eye open, waiting for a friend (con-un-ojo-abierto): the first comes as the eyes close. And nobody
##   snores over the bells of a death.
## - What friends do together (entre-socios), as every peer is told of it: a throw, and the catch or the bonk where it
##   lands; the hand game's dare, count, hands and end; and somebody new, hidden aboard or at the door.
## - a-la-pelota: a game of ball on the beach (BallSounds).
## - What befalls a friend beside them (al-lado): a blow they take, and what they eat, drink or put on a wound. What
##   MetersHud tells, of this peer's own player or of the friend a dead one watches, is left to it.
## - recien-llegao: what a dead friend's crab carried, as it puts it down beside the living.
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


## recien-llegao: what a crab carries (empty for nothing) and where it is; and, once it no longer does, how long it may
## take to be seen on the ground there.
class Laid:
	extends RefCounted
	var item_id: StringName = &""
	var at: Vector2 = Vector2.ZERO
	var left_s: float = 0.0


## One player's meters as last seen, to tell a blow and a meal from what goes on slowly.
class Friend:
	extends RefCounted
	const MEALS: Array[DataEnums.Meter] = [DataEnums.Meter.HEALTH, DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.ENERGY]
	var body: PlayerBody = null
	var watches: Dictionary[DataEnums.Meter, MeterWatch] = {}
	var cures := StatusWatch.new()
	var was_down: bool = false
	## What this look found: how hard they were hit, whether they are better at once, and which wounds are gone.
	var hit: float = 0.0
	var better: bool = false
	var cured: int = 0
	## A blow read and not told yet: how hard, 0 with none, and when.
	var blow: float = 0.0
	var blow_s: float = -INF
	## When they were better at once with nothing yet to say why, whether a wound was part of it, and whether it got
	## them up off the ground.
	var better_s: float = -INF
	var by_cure: bool = false
	var got_up: bool = false

	func _init(of: PlayerBody) -> void:
		body = of
		var cues: HurtCueTuning = HurtCues.tuning()
		for meter: DataEnums.Meter in MEALS:
			watches[meter] = MeterWatch.of_health() if meter == DataEnums.Meter.HEALTH else MeterWatch.new(cues.change_margin, cues.steady_forget_s)

	func look(delta: float) -> void:
		var meters: SurvivalMeters = body.meters
		hit = 0.0
		better = false
		for meter: DataEnums.Meter in MEALS:
			var change: MeterWatch.Change = MeterWatch.sort_health(watches[meter], meters, delta) if meter == DataEnums.Meter.HEALTH else watches[meter].observe(meters.value(meter), meters.dead, delta)
			better = better or change == MeterWatch.Change.JUMP
			if change == MeterWatch.Change.HIT and meter == DataEnums.Meter.HEALTH:
				hit = -watches[meter].last_change
		cured = cures.observe(meters.status_flags, meters.dead)


var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: CompanySoundTuning = null
## Which step each ground gives, as this player's own (PatrolCues).
var ground: PatrolCueTuning = null
## What each use sounds like, and how much softer a friend's is, as this player's own hands (HandSounds).
var hands: HandSoundTuning = null
## The wounds whose end is told (AlarmSounds).
var alarms: AlarmSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()
## a-la-pelota: the ball that is thrown to somebody with a stick.
var ball := BallSounds.new()

var _dice := RandomNumberGenerator.new()
# By node: where they were last frame, the part of a stride walked since the last step, and the foot it falls on.
var _last_at: Dictionary[int, Vector2] = {}
var _strides: Dictionary[int, float] = {}
var _other_foot: Dictionary[int, bool] = {}
# By peer: seconds to a sleeper's next snore.
var _snores: Dictionary[int, float] = {}
# quien-toca-se-oye: how many the island's rest counted a look ago, and until when nobody snores because there are fewer.
var _resters: int = 0
var _hushed_until_s: float = -INF
var _soon: Array[Later] = []
# By peer: their meters as last seen; since when each is here; what went out of the bags; and the listener's last blow.
var _friends: Dictionary[int, Friend] = {}
var _here := ChangeWatch.new()
var _meals := MealWatch.new()
var _own_blow_s: float = -INF
# recien-llegao: what each crab carries, by its player's peer, and what was just put down.
var _loads: Dictionary[int, Laid] = {}
var _laid: Array[Laid] = []
var _now_s: float = 0.0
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
	if hands == null:
		hands = HandSoundTuning.standard()
	if alarms == null:
		alarms = AlarmSoundTuning.standard()
	_here.settle_s = tuning.settle_s
	_meals.keep_s = tuning.meal_within_s
	_meals.actions = tuning.meal_actions
	out.bind(run_session, peer_id)
	ball.tuning = tuning
	ball.bind(run_session, peer_id, out)
	if not session.item_tossed.is_connected(_on_tossed):
		session.item_tossed.connect(_on_tossed)
		session.item_handed.connect(_on_handed)
		session.item_sipped.connect(_on_handed)
		Suertes.of(session).told.connect(_on_told)
		Llegadas.of(session).arrived.connect(_on_arrived)
		AlBate.of(session).pitched.connect(_on_pitched)
	_bound = true
	step(0.0)


## The dice's seed, for a check that wants the same night twice.
func seed_dice(value: int) -> void:
	_dice.seed = value


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	_step_soon(delta)
	ball.step(delta)
	var own: PlayerBody = EarSpot.body(session, local_peer)
	if not is_instance_valid(own):
		_last_at.clear()
		_friends.clear()
		return
	_step_walkers(own)
	_step_crabs(delta)
	_step_sleepers(own, delta)
	_step_friends(own, delta)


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


# Everybody but this peer's own player who is on their feet ashore, and the teammates who swim.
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
		elif peer != local_peer and is_instance_valid(body) and _swims(body):
			var water: BodyWater = BodyWater.of(body)
			if water != null and water.passage.aloft():
				continue
			var wades: bool = water != null and water.passage.wading()
			var db: float = ground.ground_level_db(body.movement_state, false) if wades else tuning.swim_db
			var swimmer: Walker = _walker(body, ground.step_wading_sound_id if wades else ground.water_cue_id, tuning.friend_db + db, tuning.friend_tiles)
			if not wades:
				swimmer.stride = tuning.swim_stride_tiles
			swimmer.at += body.drawn_off
			found.append(swimmer)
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
	return _moves_alone(body) and not StepNoise.in_water(body.movement_state) and body.movement_state != MovementStep.Move.DRAGGED


# con-el-oido-puesto: not whoever only floats, whom the current carries, nor whoever is under the water.
static func _swims(body: PlayerBody) -> bool:
	return _moves_alone(body) and body.movement_state == MovementStep.Move.SWIM


static func _moves_alone(body: PlayerBody) -> bool:
	return not (body.left_island or body.downed or body.captive or body.taken or (body.meters != null and body.meters.dead))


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
		out.play(walker.id, walker.db + float(lost) + (ground.other_foot_db if other else 0.0), side, ground.other_foot_pitch if other else 1.0, CueOut.others(walker.id))


# recien-llegao: a crab that carries nothing any more, or that went away loaded, has put it down, once it is seen lying
# there: the host says the two by different ways, and what it carried to another island is nowhere.
func _step_crabs(delta: float) -> void:
	var crabs: Cangrejos = _crabs()
	var now: Dictionary[int, Laid] = {}
	if crabs != null:
		for peer: int in crabs.looks:
			now[peer] = Laid.new()
			now[peer].item_id = crabs.looks[peer].item_id
			now[peer].at = crabs.looks[peer].target
	for peer: int in _loads:
		var was: Laid = _loads[peer]
		if was.item_id.is_empty() or (now.has(peer) and not now[peer].item_id.is_empty()):
			continue
		if now.has(peer):
			was.at = now[peer].at
		was.left_s = tuning.laid_within_s
		_laid.append(was)
	_loads = now
	for laid: Laid in _laid.duplicate():
		var item: WorldItem = _lying(laid)
		laid.left_s -= delta
		if item != null:
			out.place(tuning.laid_id, item.global_position, tuning.laid_db)
		if item != null or laid.left_s <= 0.0:
			_laid.erase(laid)


func _lying(laid: Laid) -> WorldItem:
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == laid.item_id and not item.is_queued_for_deletion() and item.position.distance_to(laid.at) <= tuning.laid_tiles * TILE_PX:
			return item
	return null


# --- sleep ----------------------------------------------------------------------------------------

func _step_sleepers(own: PlayerBody, delta: float) -> void:
	var rest := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var one_eye_open: bool = rest != null and rest.waits_for_friends()
	var resters: int = rest.needed if rest != null else 0
	if resters < _resters:
		# Somebody died, or left. The eyes may close by that alone, but nobody lay down: every sleeper begins again.
		_snores.clear()
		_hushed_until_s = _now_s + tuning.snore_after_s
	_resters = resters
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body) or not ASLEEP.has(body.rest_state) or (body.meters != null and body.meters.dead):
			_snores.erase(peer)
			continue
		if peer == local_peer and one_eye_open:
			_snores[peer] = maxf(tuning.eyes_shut_snore_s, _hushed_until_s - _now_s)
			continue
		if not _snores.has(peer):
			_snores[peer] = tuning.snore_after_s + _dice.randf() * (tuning.snore_gap_s.y - tuning.snore_gap_s.x)
			continue
		_snores[peer] -= delta
		if _snores[peer] > 0.0:
			continue
		_snores[peer] = _dice.randf_range(tuning.snore_gap_s.x, tuning.snore_gap_s.y)
		var pitch: float = tuning.snore_pitch + tuning.snore_pitch_step * float(posmod(body.look_slot, 4))
		pitch *= HabladeraTuning.standard().body_pitch(body.look_slot, body.is_woman())
		if body == own:
			out.play(tuning.snore_id, tuning.own_snore_db, 0.0, pitch)
		else:
			out.place(tuning.snore_id, body.global_position, 0.0, 0.0, pitch)


# --- what befalls a friend ------------------------------------------------------------------------

func _step_friends(own: PlayerBody, delta: float) -> void:
	var here: Array[int] = []
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body) or body.meters == null:
			continue
		here.append(peer)
		_here.observe(peer, 0.0, _now_s)
		if not _friends.has(peer) or _friends[peer].body != body:
			_friends[peer] = Friend.new(body)
		_friends[peer].look(delta)
		_meals.look(peer, body.inventory, _now_s)
		if body == own and _friends[peer].hit > 0.0:
			_own_blow_s = _now_s
	for peer: int in _friends.keys():
		if not here.has(peer):
			_friends.erase(peer)
	_here.keep_only(here)
	_meals.keep_only(here)
	# Everybody's own bag first: what is left then went into somebody else.
	var fed: Array[int] = []
	for own_bag: bool in [true, false]:
		for peer: int in here:
			if not fed.has(peer) and _step_meal(peer, own, own_bag):
				fed.append(peer)
	for peer: int in here:
		_step_blow(peer, own, fed.has(peer))
		_friends[peer].was_down = _is_down(_friends[peer].body)


# The blow `peer`'s player took, told a moment after it is read: on a guest one blow to two players may be read off the
# friend first and off the listener a few frames later, and it is the listener's own then. `ate`: food that hurt.
func _step_blow(peer: int, own: PlayerBody, ate: bool) -> void:
	var friend: Friend = _friends[peer]
	if friend.hit > 0.0 and friend.blow <= 0.0:
		friend.blow_s = _now_s
	friend.blow = maxf(friend.blow, friend.hit)
	if ate or friend.body == own or not _is_told(peer) or _own_blow_s >= friend.blow_s - tuning.one_blow_s:
		friend.blow = 0.0
	if friend.blow <= 0.0 or _now_s - friend.blow_s < tuning.blow_wait_s:
		return
	var big: bool = friend.blow >= HurtCues.tuning().big_hit - MeterBar.EPSILON
	friend.blow = 0.0
	out.place(tuning.hurt_id, friend.body.global_position, tuning.hurt_big_db if big else tuning.hurt_db, 0.0, tuning.hurt_big_pitch if big else 1.0)


# Whether what happens to `peer`'s player is news: they are here a while, in play, and no other sound says it.
func _is_told(peer: int) -> bool:
	var body: PlayerBody = _friends[peer].body
	return _here.settled(peer, _now_s) and not body.left_island and not body.taken and not body.meters.dead and not _is_down(body)


static func _is_down(body: PlayerBody) -> bool:
	return body.meters.downed or body.meters.last_stand


# Whether `peer`'s player has just had something out of their own bag (`own_bag`), or out of one beside them.
func _step_meal(peer: int, own: PlayerBody, own_bag: bool) -> bool:
	var friend: Friend = _friends[peer]
	if own_bag:
		var dressed: bool = friend.cured != 0 and alarms.cured.any(func(status: int) -> bool: return (friend.cured & (1 << status)) != 0)
		if friend.better or dressed:
			friend.better_s = _now_s
			friend.by_cure = dressed
			friend.got_up = friend.was_down
	if _now_s - friend.better_s > tuning.meal_within_s:
		return false
	var gone: MealWatch.Went = _meals.take(peer) if own_bag else _meals.take_from(_beside(peer))
	if gone == null:
		return false
	friend.better_s = -INF
	# Whoever gives it hears their own hands do it, and whoever is got up with it is heard getting up.
	if friend.body != own and gone.peer != local_peer and not friend.got_up and _is_told(peer):
		var id: StringName = hands.use_ids.get(_meals.use_of(gone.item, friend.by_cure), &"")
		out.place(id, friend.body.global_position, hands.mate_db, 0.0, 1.0, CueOut.others(id))
	return true


# The players near enough to `peer`'s to feed them.
func _beside(peer: int) -> Array[int]:
	var near: Array[int] = []
	for other: int in _friends:
		if other != peer and _friends[other].body.global_position.distance_to(_friends[peer].body.global_position) <= PlayerBody.HOLD_REACH_PX:
			near.append(other)
	return near


# --- what friends do together ---------------------------------------------------------------------

# What is given away has gone from a bag and nobody ate it.
func _on_handed(from_peer: int, _to_peer: int, item_id: StringName) -> void:
	_meals.give(from_peer, item_id, _now_s)


func _on_tossed(from_peer: int, to_peer: int, item_id: StringName, caught: bool) -> void:
	_meals.give(from_peer, item_id, _now_s)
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


func _on_pitched(pitcher: int, _batter: int, item_id: StringName) -> void:
	_meals.give(pitcher, item_id, _now_s)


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
