class_name AlBate
extends Node
## al-bate (coop-networking "Batting"): a ball or a coconut thrown to a friend who has a stick in hand is a
## pitch. If they press the attack button as it arrives they bat it, and whoever stands where it comes down
## catches it: out. If they do not swing they catch it, as any other throw, so giving a drink to somebody
## with a stick is never spoiled. The host decides everything; a client's press is allowed the time its
## connection takes. The ball always ends in somebody's bag or on ground they can reach. A
## child of the session under the same name on every peer. Solo: nobody to pitch.

## Host: a pitch was settled for `batter`'s player.
signal settled(batter: int, result: Result)
## a-la-pelota, sound only: every peer, as it is drawn: a pitch is on its way to `batter`; they swung and missed (`out`:
## the third time); they hit it, and it flies to `spot` (session coordinates); and `catcher` has it, out. A pitch that
## was let by is told to nobody: it is in the batter's bag.
signal pitched(pitcher: int, batter: int, item_id: StringName)
signal missed(batter: int, out: bool)
signal batted(batter: int, item_id: StringName, spot: Vector2, fly_s: float, result: Result)
signal caught(catcher: int)

enum Result { TAKEN, STRIKE, FOUL, HIT, HOMER }

const NODE_NAME: StringName = &"AlBate"
const SOURCE: StringName = &"al_bate"
const NOT_SWUNG: float = INF
## No connection is allowed more than this, in seconds.
const MOST_LAG_S: float = 0.4
## la-gente-tambien: a stick for a batter whose own this peer does not know (only the host and they do); how many
## dots a batted ball trails; and how long after a long one its batter jumps.
const ANY_BAT: StringName = &"driftwood"
const TRAILS: Dictionary[Result, int] = {Result.FOUL: 1, Result.HIT: 2, Result.HOMER: 3}
const JUMP_S: float = 0.35


## Host: one ball in the air.
class Ball:
	extends RefCounted
	var item_id: StringName = &""
	var uses_left: int = -1
	var spoil_left_s: float = -1.0
	var pitcher: int = 0
	var batter: int = 0
	## Where the pitch was thrown from, and where the batter last stood (session coordinates).
	var from: Vector2 = Vector2.ZERO
	var at: Vector2 = Vector2.ZERO
	var age_s: float = 0.0
	## Seconds from the pitch's arrival to the swing.
	var swung_s: float = NOT_SWUNG
	var batted: bool = false
	var spot: Vector2 = Vector2.ZERO
	var fly_s: float = 0.0


var tuning: AlBateTuning = AlBateTuning.standard()
var session: CoopSession = null

var _balls: Array[Ball] = []
# Who has a stick in hand, as last told to every peer.
var _with_bat: Dictionary[int, bool] = {}
# Host: strikes against each batter, when each was last cheered up, and how many lines were said.
var _strikes: Dictionary[int, int] = {}
var _lifted_at_s: Dictionary[int, float] = {}
var _said: int = 0
# Every peer: the pitch on its way to each batter, as it is drawn.
var _pitches: Dictionary[int, BallFly] = {}
# When the pitch on its way to this peer's own player is past, on this peer's clock.
var _coming_until_s: float = -INF


static func of(run_session: CoopSession) -> AlBate:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as AlBate
	if keeper == null:
		keeper = AlBate.new()
		keeper.name = NODE_NAME
		keeper.session = run_session
		run_session.add_child(keeper)
	return keeper


## Whether `item_id` thrown to `to` is a pitch: a ball, to somebody on dry land with a stick in a free hand.
func would_pitch(item_id: StringName, to: PlayerBody) -> bool:
	if not tuning.balls.has(item_id) or to == null or not Toss.catches(to):
		return false
	return _has_bat(to) and (to.terrain == null or not TerrainQuery.is_water(to.terrain.terrain_at(to.cell())))


# What a player has in hand only the host knows, and that player's own peer; the others go by what the host
# last said (`receive_bat`).
func _has_bat(body: PlayerBody) -> bool:
	if not multiplayer.is_server() and body != session.body(multiplayer.get_unique_id()):
		return _with_bat.get(session.peer_of(body), false)
	var held := ToolVerbs.held_item(body)
	return held != null and tuning.bats.has(held.id)


## Host: `pitcher`'s player pitches one unit of their slot `slot` to `batter`'s.
func pitch(pitcher: int, slot: int, batter: int) -> void:
	var giver := session.body(pitcher)
	var to := session.body(batter)
	var stack: InventorySlot = giver.inventory.take_one(slot)
	var ball := Ball.new()
	ball.item_id = stack.item_id
	ball.uses_left = stack.uses_left
	ball.spoil_left_s = stack.spoil_left_s
	ball.pitcher = pitcher
	ball.batter = batter
	ball.from = giver.position
	ball.at = to.position
	_balls.append(ball)
	_said += 1
	show_pitch.rpc(pitcher, batter, String(ball.item_id), _said)


## Host: `peer_id`'s player pressed the attack button. Whether a pitch was on its way to them: then it is a
## swing at the ball, and at nothing else. The first swing counts.
func swing(peer_id: int) -> bool:
	for ball: Ball in _balls:
		if ball.batter == peer_id and not ball.batted:
			if ball.swung_s == NOT_SWUNG:
				ball.swung_s = ball.age_s - tuning.pitch_s - lag_s(peer_id)
			return true
	return false


## golpe-al-momento (client): whether a pitch is on its way to this peer's own player. Then a press is a swing at
## the ball, and arm, ball and mark are drawn together as the host tells how it went. The host waits this
## long and as much longer as the connection takes, so both mean the same presses.
func is_coming() -> bool:
	return session.clock.call() < _coming_until_s


## Host: how late `peer_id`'s presses come, counted from when the host sent what they answer.
func lag_s(peer_id: int) -> float:
	return 0.0 if peer_id == CoopSession.HOST_ID else _round_trip_s(peer_id)


# How long after a ball reaches `batter` this peer may still be told of a late swing at it: the host waits as long as
# their line takes, and its word takes as long to come back.
func _answer_s(batter: int) -> float:
	return tuning.foul_s + (lag_s(batter) if multiplayer.is_server() else maxf(_round_trip_s(CoopSession.HOST_ID), Pelea.LINE_SLACK_S))


func _round_trip_s(peer_id: int) -> float:
	var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if peer == null:
		return 0.0
	var line: ENetPacketPeer = peer.get_peer(peer_id)
	return 0.0 if line == null else clampf(line.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME) / 1000.0, 0.0, MOST_LAG_S)


## The longest a pitch nobody swings at can take to be in the batter's bag, in seconds.
func let_by_s() -> float:
	return tuning.pitch_s + tuning.foul_s + MOST_LAG_S


## What a swing `off_s` seconds from the ball's arrival does.
func result_of(off_s: float) -> Result:
	if off_s == NOT_SWUNG:
		return Result.TAKEN
	var off: float = absf(off_s)
	if off <= tuning.homer_s:
		return Result.HOMER
	if off <= tuning.hit_s:
		return Result.HIT
	return Result.FOUL if off <= tuning.foul_s else Result.STRIKE


func _ready() -> void:
	session.join_state_sent.connect(func(peer_id: int) -> void:
		for with_bat: int in _with_bat:
			receive_bat.rpc_id(peer_id, with_bat, _with_bat[with_bat]))


func _physics_process(delta: float) -> void:
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	if peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server():
		_tell_bats()
		step(delta)


# Host: whoever took a stick in hand or put it away since the last look, to every peer.
func _tell_bats() -> void:
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body == null or _has_bat(body) == _with_bat.get(peer_id, false):
			continue
		_with_bat[peer_id] = _has_bat(body)
		for other: int in multiplayer.get_peers():
			if session.roster.has(other):
				receive_bat.rpc_id(other, peer_id, _with_bat[peer_id])


## Clients, from the host: whether `peer_id`'s player has a stick in hand.
@rpc("authority", "call_remote", "reliable")
func receive_bat(peer_id: int, has_one: bool) -> void:
	_with_bat[peer_id] = has_one


## Host: `delta` seconds of every ball in the air.
func step(delta: float) -> void:
	for ball: Ball in _balls.duplicate():
		ball.age_s += delta
		if ball.batted:
			if ball.age_s >= ball.fly_s:
				_come_down(ball)
			continue
		var batter := _standing(ball.batter)
		if batter != null:
			ball.at = batter.position
		if ball.age_s < tuning.pitch_s:
			continue
		if ball.swung_s != NOT_SWUNG or batter == null or ball.age_s >= tuning.pitch_s + tuning.foul_s + lag_s(ball.batter):
			_arrive(ball, batter)


## Host: another island: what was in the air stays behind with the old one.
func on_new_island() -> void:
	_balls.clear()


func _arrive(ball: Ball, batter: PlayerBody) -> void:
	var result: Result = result_of(ball.swung_s) if batter != null else Result.TAKEN
	match result:
		Result.TAKEN:
			_balls.erase(ball)
			_hand_over(ball, batter, ball.at)
		Result.STRIKE:
			_balls.erase(ball)
			_strikes[ball.batter] = _strikes.get(ball.batter, 0) + 1
			_lay(ball, _ground(ball.at, ball.at + ball.from.direction_to(ball.at) * PlayerBody.TILE_SIZE), ball.at)
			_said += 1
			var out: bool = _strikes[ball.batter] >= tuning.strikes_out
			if out:
				_strikes.erase(ball.batter)
			show_strike.rpc(ball.batter, _bat_of(batter), out, _said)
		_:
			_bat(ball, result)
	settled.emit(ball.batter, result)


func _bat(ball: Ball, result: Result) -> void:
	var tiles: float = {Result.HOMER: tuning.homer_tiles, Result.HIT: tuning.hit_tiles, Result.FOUL: tuning.foul_tiles}[result]
	# Early pulls it to one side, late to the other.
	var turn: float = signf(ball.swung_s) * tuning.foul_deg if result == Result.FOUL else ball.swung_s / tuning.hit_s * tuning.pull_deg
	var toward: Vector2 = ball.at.direction_to(ball.from).rotated(deg_to_rad(turn))
	ball.batted = true
	ball.age_s = 0.0
	ball.spot = _ground(ball.at, ball.at + toward * tiles * tuning.balls.get(ball.item_id, 1.0) * PlayerBody.TILE_SIZE)
	ball.fly_s = tuning.fly_s(ball.at.distance_to(ball.spot) / PlayerBody.TILE_SIZE)
	_said += 1
	if result != Result.FOUL:
		_strikes.erase(ball.batter)
		Fechorias.tally(session.body(ball.batter), Fechorias.Deed.BATTED)
		_cheer(ball.batter)
		_cheer(ball.pitcher)
	if session.events != null:
		session.events.make_noise(session.to_global(ball.at), tuning.noise_tiles, SOURCE)
	show_batted.rpc(ball.batter, String(ball.item_id), ball.at, ball.spot, ball.fly_s, _bat_of(session.body(ball.batter)), result, _said)


# Whoever stands where it comes down has it; else it lies there.
func _come_down(ball: Ball) -> void:
	_balls.erase(ball)
	var best: PlayerBody = null
	var best_px: float = tuning.catch_tiles * PlayerBody.TILE_SIZE
	for peer_id: int in session.peer_ids():
		var other := _standing(peer_id)
		if peer_id == ball.batter or other == null or not Toss.catches(other) or other.position.distance_to(ball.spot) > best_px:
			continue
		best = other
		best_px = other.position.distance_to(ball.spot)
	if best != null and _hand_over(ball, best, ball.spot):
		_cheer(session.peer_of(best))
		_said += 1
		show_out.rpc(session.peer_of(best), _said)
	elif best == null:
		_lay(ball, ball.spot)


# Into `to`'s bag, or on the ground at `at` when there is nobody or no room. Whether it went in.
func _hand_over(ball: Ball, to: PlayerBody, at: Vector2) -> bool:
	if to != null and to.inventory.add(ball.item_id, 1, ball.uses_left, ball.spoil_left_s) > 0:
		return true
	_lay(ball, at)
	return false


func _lay(ball: Ball, at: Vector2, from: Vector2 = Vector2.INF) -> void:
	session.spawn_pickup(ball.item_id, 1, at, 0.0, from)


# The first ground on the way back from `to`, so a ball hit out to sea is never lost.
func _ground(from: Vector2, to: Vector2) -> Vector2:
	if session.terrain == null:
		return to
	var spot: Vector2 = Pelea.landing_spot(session.terrain, from, to)
	return spot if spot.is_finite() else from


# The player of `peer_id`, on their feet ashore, or null.
func _standing(peer_id: int) -> PlayerBody:
	var body := session.body(peer_id)
	return body if body != null and HandOver.can_receive(body) and not session.off_island(peer_id) and not session.is_dropped(peer_id) else null


func _cheer(peer_id: int) -> void:
	var body := session.body(peer_id)
	var now_s: float = session.clock.call()
	if body == null or now_s - _lifted_at_s.get(peer_id, -INF) < tuning.animo_every_s:
		return
	_lifted_at_s[peer_id] = now_s
	body.meters.add(DataEnums.Meter.MORALE, tuning.animo)


## What tells the batter to swing, with the key drawn as one; a finger has no key.
func cue_line(locale: String) -> String:
	var key: String = "" if TouchNames.glass() else "[%s]" % InputLabels.label_for(PlayerInput.ATTACK_ACTION, InputLabels.current, null, locale)
	return (SuertesTuning.pair(tuning.cue, locale) % key).strip_edges()


## Every peer: `pitcher` throws, and the batter's own screen says when to swing.
@rpc("authority", "call_local", "reliable")
func show_pitch(pitcher: int, batter: int, item_id: String, nth: int) -> void:
	var giver := session.body(pitcher)
	var to := session.body(batter)
	if giver == null or to == null or item_id.length() > 64:
		return
	_look(giver, giver.position.direction_to(to.position))
	_say(pitcher, tuning.pitch_es, tuning.pitch_en, nth)
	_end_pitch(batter)
	var fly := _draw_fly(StringName(item_id), giver.position + giver.drawn_off, to.position + to.drawn_off, tuning.pitch_s, tuning.hop_px * 0.5, to if batter == multiplayer.get_unique_id() else null)
	fly.batter = to.get_node_or_null(^"Look") as PlayerLook
	fly.stays_s = _answer_s(batter)
	if fly.batter != null:
		var held := ToolVerbs.held_item(to) if multiplayer.is_server() or batter == multiplayer.get_unique_id() else null
		if held == null or not tuning.bats.has(held.id):
			held = GameState.content.get_entry(&"items", ANY_BAT) as ItemData
		fly.stance = BattingStance.take(fly.batter, giver.position - to.position, held)
	_pitches[batter] = fly
	pitched.emit(pitcher, batter, StringName(item_id))
	if batter == multiplayer.get_unique_id():
		_coming_until_s = session.clock.call() + tuning.pitch_s + tuning.foul_s + Pelea.LINE_SLACK_S
		session.leave_swings_to_host()
		session.show_bubble(to, cue_line(_locale()))


@rpc("authority", "call_local", "reliable")
func show_strike(batter: int, bat_id: String, out: bool, nth: int) -> void:
	_end_pitch(batter)
	_swing(batter, Vector2.ZERO, bat_id, false)
	missed.emit(batter, out)
	if out:
		var look := _look_of(batter)
		if look != null:
			look.acts.duel.lose()
		_say(batter, tuning.struck_out_es, tuning.struck_out_en, nth)
	else:
		_say(batter, tuning.strike_es, tuning.strike_en, nth)


@rpc("authority", "call_local", "reliable")
func show_batted(batter: int, item_id: String, from: Vector2, spot: Vector2, fly_s: float, bat_id: String, result: int, nth: int) -> void:
	if item_id.length() > 64 or not from.is_finite() or not spot.is_finite() or not is_finite(fly_s):
		return
	_end_pitch(batter)
	_swing(batter, from.direction_to(spot), bat_id, true)
	batted.emit(batter, StringName(item_id), spot, fly_s, result as Result)
	_draw_fly(StringName(item_id), from, spot, fly_s, tuning.hop_px * (2.0 if result == Result.HOMER else 1.0), null, true).trail = TRAILS.get(result, 0)
	match result:
		Result.HOMER:
			create_tween().tween_callback(func() -> void:
				var look := _look_of(batter)
				if look != null:
					look.cheer()).set_delay(JUMP_S)
			_say(batter, tuning.homer_es, tuning.homer_en, nth)
		Result.HIT:
			_say(batter, tuning.hit_es, tuning.hit_en, nth)
		_:
			_say(batter, tuning.foul_es, tuning.foul_en, nth)


@rpc("authority", "call_local", "reliable")
func show_out(catcher: int, nth: int) -> void:
	caught.emit(catcher)
	_say(catcher, tuning.out_es, tuning.out_en, nth)
	var look: Node = null if session.body(catcher) == null else session.body(catcher).get_node_or_null(^"Look")
	if look != null and look.has_method(&"bounce_take"):
		look.call(&"bounce_take")


# The stick sweeping, as a weapon does.
func _swing(peer_id: int, toward: Vector2, bat_id: String, landed: bool) -> void:
	if peer_id == multiplayer.get_unique_id():
		_coming_until_s = -INF
	if bat_id.length() <= 64:
		session.show_swing(peer_id, toward, landed, bat_id)


# Host: what `body` bats with, as an item id.
static func _bat_of(body: PlayerBody) -> String:
	var held := ToolVerbs.held_item(body)
	return "" if held == null else String(held.id)


func _look(body: PlayerBody, toward: Vector2) -> void:
	var look: Node = null if body == null else body.get_node_or_null(^"Look")
	if look != null and look.has_method(&"bounce_swing"):
		look.call(&"bounce_swing", toward)


func _look_of(peer_id: int) -> PlayerLook:
	var body := session.body(peer_id)
	return body.get_node_or_null(^"Look") as PlayerLook if body != null else null


# The pitch to `batter` is settled: neither it nor the stance is drawn any longer.
func _end_pitch(batter: int) -> void:
	var fly: Variant = _pitches.get(batter)
	_pitches.erase(batter)
	if is_instance_valid(fly):
		(fly as BallFly).leave()


func _draw_fly(item_id: StringName, from: Vector2, to: Vector2, life_s: float, hop_px: float, closes_on: PlayerBody, marks_spot: bool = false) -> BallFly:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData if GameState.content != null else null
	var fly := BallFly.new()
	fly.from = from
	fly.to = to
	fly.life_s = life_s
	fly.hop_px = hop_px
	fly.closes_on = closes_on
	fly.marks_spot = marks_spot
	fly.texture = PlantLooks.shown_icon(item, session) if item != null else null
	session.add_child(fly)
	return fly


func _say(peer_id: int, es: PackedStringArray, en: PackedStringArray, nth: int) -> void:
	var body := session.body(peer_id)
	var line: String = TossTuning.pick(es, en, nth, _locale(), session.is_woman(peer_id))
	if body != null and not line.is_empty():
		session.show_bubble(body, line)


func _locale() -> String:
	return CoopSession.locale_of(session)
