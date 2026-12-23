class_name BallSounds
extends RefCounted
## a-la-pelota: what a game of ball on the beach is to the ear, from where each thing happens (AlBate). CompanySounds
## steps it. One moment, one sound:
## - The pitch leaves the hand. One nobody swings at is caught as any throw is, and the peers read that off the batter's
##   bag, for nobody says it (PitchWatch). The swing itself is the stick's own (CreatureSounds, SwingArc).
## - A strike comes down behind the batter; the third one is called in its place.
## - A hit is heard as the stick is seen to meet the ball: a foul, a hit, or one that leaves the cay, which is told by
##   itself. Then the catch that makes an out, or the ball that falls on the sand with nobody under it.
## With somebody on the ground it is no time for a band: what makes fun of it is left out.
## Alone nobody pitches, and none of it is heard. It writes nothing and draws no random number.

const TILE_PX: float = 16.0


## A ball that was hit and is still up.
class Ball:
	extends RefCounted
	var item_id: StringName = &""
	## Whose doing it is, for how loud it is told.
	var players: Array[int] = []
	## Where it comes down (session coordinates).
	var spot: Vector2 = Vector2.ZERO
	## Seconds until it is given up.
	var left_s: float = 0.0


## What is heard at `at` (global pixels), `left_s` from now.
class Later:
	extends RefCounted
	var id: StringName = &""
	var at: Vector2 = Vector2.ZERO
	var db: float = 0.0
	var left_s: float = 0.0


var tuning: CompanySoundTuning = null

var _session: CoopSession = null
var _peer: int = 0
var _out: CueOut = null
var _pitches := PitchWatch.new()
var _balls: Array[Ball] = []
var _soon: Array[Later] = []
# What has just come to lie on the ground, not looked at yet.
var _laid: Array[WeakRef] = []


## Follows `run_session` from now on as `peer_id`'s player, heard through `cue_out`.
func bind(run_session: CoopSession, peer_id: int, cue_out: CueOut) -> void:
	_session = run_session
	_peer = peer_id
	_out = cue_out
	_pitches.bind(run_session)
	var bate := AlBate.of(_session)
	if bate.pitched.is_connected(_on_pitched):
		return
	bate.pitched.connect(_on_pitched)
	bate.missed.connect(_on_missed)
	bate.batted.connect(_on_batted)
	bate.caught.connect(_on_caught)
	_session.pickups.child_entered_tree.connect(_on_laid)


## One frame, `delta` seconds of the listener's after the last.
func step(delta: float) -> void:
	for later: Later in _soon.duplicate():
		later.left_s -= delta
		if later.left_s <= 0.0:
			_soon.erase(later)
			_out.place(later.id, later.at, later.db)
	for ref: WeakRef in _laid:
		var item := ref.get_ref() as WorldItem
		if item != null and not item.is_queued_for_deletion():
			_land(item)
	_laid.clear()
	for pitch: PitchWatch.Pitch in _pitches.step(delta):
		_by(tuning.caught_id, pitch.batter, _part_db([pitch.pitcher, pitch.batter]))
	for ball: Ball in _balls.duplicate():
		ball.left_s -= delta
		if ball.left_s <= 0.0:
			_balls.erase(ball)


func _on_pitched(pitcher: int, batter: int, item_id: StringName) -> void:
	_pitches.add(pitcher, batter, item_id, tuning.ball_late_s)
	_by(tuning.throw_id, pitcher, _part_db([pitcher, batter]))


# It lies behind them already, and is drawn flying there.
func _on_missed(batter: int, out: bool) -> void:
	var pitch: PitchWatch.Pitch = _pitches.swung(batter)
	var players: Array[int] = [batter]
	if pitch != null:
		players.append(pitch.pitcher)
	var db: float = _part_db(players)
	var body: PlayerBody = _session.body(batter)
	if body == null:
		return
	# The old baseball is thrown to hit, and is down sooner than a coconut.
	var ball: ItemData = GameState.content.get_entry(&"items", pitch.item_id) as ItemData if pitch != null else null
	var down_s: float = WorldItem.THROW_S if WorldItem.is_thrown_kind(ball) else WorldItem.FLY_S
	if out and not _somebody_lies():
		_later(tuning.struck_out_id, body.global_position, db, down_s)
	else:
		_later(tuning.ball_falls_id, body.global_position, db + tuning.ball_falls_db, down_s)


func _on_batted(batter: int, item_id: StringName, spot: Vector2, fly_s: float, result: AlBate.Result) -> void:
	var ball := Ball.new()
	ball.item_id = item_id
	ball.players = _take_swung(batter)
	ball.spot = spot
	ball.left_s = fly_s + tuning.ball_late_s
	_balls.append(ball)
	var body: PlayerBody = _session.body(batter)
	if body == null:
		return
	var id: StringName = tuning.hit_id
	if result == AlBate.Result.FOUL:
		id = tuning.foul_id
	elif result == AlBate.Result.HOMER and not _somebody_lies():
		id = tuning.homer_id
	_later(id, body.global_position, _part_db(ball.players), SwingArc.until_blow(_session, body.global_position))


# Of the balls that are up, the one that came down where `catcher` stands.
func _on_caught(catcher: int) -> void:
	var body: PlayerBody = _session.body(catcher)
	if body == null:
		return
	var players: Array[int] = [catcher]
	var down: Ball = null
	for ball: Ball in _balls:
		if down == null or ball.spot.distance_to(body.position) < down.spot.distance_to(body.position):
			down = ball
	if down != null:
		players.append_array(down.players)
		_balls.erase(down)
	_by(tuning.caught_id if _somebody_lies() else tuning.ball_out_id, catcher, _part_db(players))


func _on_laid(node: Node) -> void:
	if node is WorldItem:
		_laid.append(weakref(node))


# `item` has just come to lie there: whether it is one of the balls. A strike's is drawn flying, and was told already.
func _land(item: WorldItem) -> void:
	if item.fly_from.is_finite() or item.set_down:
		return
	for ball: Ball in _balls:
		if ball.item_id == item.item_id and _is_near(item, ball.spot):
			_balls.erase(ball)
			_fall(item, ball.players)
			return
	# One that was let by with no room for it in the bag.
	for pitch: PitchWatch.Pitch in _pitches.flying:
		var body: PlayerBody = _session.body(pitch.batter)
		if pitch.item_id == item.item_id and body != null and _is_near(item, body.position):
			_pitches.flying.erase(pitch)
			_fall(item, [pitch.pitcher, pitch.batter])
			return


func _is_near(item: WorldItem, spot: Vector2) -> bool:
	return item.position.distance_to(spot) <= tuning.ball_tiles * TILE_PX


func _fall(item: WorldItem, players: Array[int]) -> void:
	_out.place(tuning.ball_falls_id, item.global_position, _part_db(players) + tuning.ball_falls_db)


# Whose doing the ball is that `batter` has just swung at, which is no longer waited for: theirs, and whoever pitched it.
func _take_swung(batter: int) -> Array[int]:
	var players: Array[int] = [batter]
	var pitch: PitchWatch.Pitch = _pitches.swung(batter)
	if pitch != null:
		players.append(pitch.pitcher)
	return players


# Whether anybody is down, or fights not to be.
func _somebody_lies() -> bool:
	return _session.peer_ids().any(func(peer: int) -> bool:
		var body: PlayerBody = _session.body(peer)
		return is_instance_valid(body) and not body.meters.dead and (body.meters.downed or body.meters.last_stand))


# 0 when the listener is one of `players`, else softer.
func _part_db(players: Array[int]) -> float:
	return 0.0 if players.has(EarSpot.peer(_session, _peer)) else tuning.others_db


func _by(id: StringName, peer: int, db: float) -> void:
	var body: PlayerBody = _session.body(peer)
	if body != null:
		_out.place(id, body.global_position, db)


func _later(id: StringName, at: Vector2, db: float, wait_s: float) -> void:
	if wait_s <= 0.0:
		_out.place(id, at, db)
		return
	var later := Later.new()
	later.id = id
	later.at = at
	later.db = db
	later.left_s = wait_s
	_soon.append(later)
