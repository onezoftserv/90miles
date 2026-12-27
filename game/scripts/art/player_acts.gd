class_name PlayerActs
extends RefCounted
## la-gente-tambien: the parts of a player's drawn body that other people have a hand in, in one place beside
## PlayerLook, which asks it once a frame: a soldier who caught them (CaptiveLook), a teammate who raised them
## (they get up in two steps, and the one beside them reaches out), whoever they drag or are dragged by
## (DragLook), a rope thrown to them (`haul`), a table they sit down to (DominoTable), what they say in quick
## chat (ChatGesture), whom they play rock, paper, scissors with (DuelGesture) and what lands on them when a
## friend throws it and their hands are busy. Drawing only, from what every peer has.

## Getting up: sitting, then on bent knees, then standing.
const SIT_UP_S: float = 0.18
const KNEES_S: float = 0.16
const STAND_KICK: float = -0.14
const NEAR_TILES: float = 1.75
## How fast they come to their seat at a table.
const SEAT_PX_S: float = 60.0
## A roped swimmer's place jumping farther than this in one frame is the rope, and how long it takes to see.
const ROPE_JUMP_PX: float = 10.0
const ROPED_S: float = 0.4
## What a body does in the water a rope brings it out of.
const WET: Array[MovementStep.Move] = [MovementStep.Move.SWIM, MovementStep.Move.FLOAT, MovementStep.Move.DIVE]

var captive: CaptiveLook = CaptiveLook.new()
var chat: ChatGesture = ChatGesture.new()
var duel: DuelGesture = DuelGesture.new()
## The stance it waits for a pitch in, while one is on its way (AlBate).
var batting: BattingStance = null
var drag: DragLook = null
## A frame the figure is held in while it gets up (&"": none).
var held: StringName = &""
var held_frame: int = 0
## Whether both hands are before it: led on a rope, or dragging somebody.
var hands_full: bool = false
## How far the figure is drawn from its place (whole pixels), and how that ends.
var aside: Vector2 = Vector2.ZERO
## How far this frame's drawing was moved for it: what else is in its hands goes along (HeldLight).
var off_px: Vector2 = Vector2.ZERO
## The dominoes' table it sits at, and how far it has come to its seat there.
var table: DominoTable = null
var _seat: Vector2 = Vector2.ZERO
## The last place it was in the water, and how long ago; how long a rope thrown to it may still bring it in.
var wet_at: Vector2 = Vector2.ZERO
var wet_age_s: float = INF
var roped_s: float = 0.0
var _was_down: bool = false
var _up_s: float = INF
var _haul_from: Vector2 = Vector2.ZERO
var _haul_s: float = 0.0
var _haul_age_s: float = 0.0
var _seen_at: Vector2 = Vector2.INF
var _hears: bool = false
# Each signal of the session it listens to, with what it does then.
var _heard: Array[Array] = []
## Seconds until what was thrown at it comes down on it (INF: nothing).
var _knock_in_s: float = INF


## One frame, once the pose is picked: what others do to `body` changes what `look` draws.
func step(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	_listen(look, body)
	_step_rope(delta, look, body)
	_step_captive(delta, look, body)
	_step_rise(delta, look, body)
	_step_table(delta, look, body)
	duel.step(delta, body)
	_step_knock(delta, look)
	if drag == null and body.is_inside_tree():
		drag = DragLook.new()
		look.add_child(drag)
	if drag != null:
		drag.step(delta, look, body)
	hands_full = captive.led or (drag != null and drag.pulls)
	var tug: Vector2 = drag.tug + drag.behind if drag != null else Vector2.ZERO
	var lean: Vector2 = table.lean_px(body) if table != null else Vector2.ZERO
	aside = tug + captive.seat_px + _seat.round() + lean + Vector2(chat.step(delta), 0.0) + _hauled(delta)


## The rope brings the figure from `from_px` off its place, in `seconds`.
func haul(from_px: Vector2, seconds: float) -> void:
	_haul_from = from_px
	_haul_s = maxf(seconds, 0.001)
	_haul_age_s = 0.0


## Where the figure of `body` is drawn, in absolute pixels.
func drawn_at(body: PlayerBody) -> Vector2:
	return body.global_position + body.drawn_off + aside


## Puts the figure where it is drawn, after the look's own frame.
func place(look: PlayerLook) -> void:
	off_px = Vector2.ZERO
	if aside == Vector2.ZERO:
		look.shadow.position = PersonLife.SHADOW
		return
	# It is the rope that brings them in, whatever else moves the look off its body meanwhile.
	# se-ve-al-preso: but for the place beside a hull that it comes to.
	var off: Vector2 = aside - (look.position.round() - captive.apart_px if _haul_age_s < _haul_s else Vector2.ZERO)
	off_px = off
	look.sprite.position += off
	look.shadow.position = PersonLife.SHADOW + Vector2(off.x, 0.0 if captive.seated else off.y)


# Remembers where it swam; with a rope on it, a jump ashore is drawn as the way there.
func _step_rope(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	var here: Vector2 = body.global_position
	var gone: Vector2 = here - _seen_at if _seen_at != Vector2.INF else Vector2.ZERO
	roped_s = maxf(roped_s - delta, 0.0)
	if roped_s > 0.0 and gone.length() > ROPE_JUMP_PX:
		haul(aside - gone, ROPED_S)
		BeastFx.stamp(body, body.position - gone, BeastFx.Kind.SPLASH)
	_seen_at = here
	wet_age_s += delta
	if body.movement_state in WET or body.stealth_state == MovementStep.Stealth.SUBMERGED:
		wet_at = here
		wet_age_s = 0.0


func _step_captive(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	captive.step(delta, body, look.facing.moving())
	if captive.caught:
		look.bounce.kick(look.bounce.tuning.hit_kick)
		look.gesture.play(BodyGesture.HURT)
	if captive.seated:
		look.pose = PlayerPose.Pose.SITTING
		look.facing.turn(Vector2.DOWN)


# At the dominoes they sit round the board, facing it: a few steps from their own place at most.
func _step_table(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	table = DominoTable.of(body) if body.rest_state == PlayerBody.REST_TABLE else null
	_seat = _seat.move_toward(table.seat_px(body) if table != null else Vector2.ZERO, SEAT_PX_S * delta)
	if table != null:
		look.facing.turn(table.facing_of(body))


# On their feet again: they sit up, get on their knees and stand; a step cuts it short, so nobody waits for it.
func _step_rise(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	held = &""
	var down: bool = look.pose == PlayerPose.Pose.DOWNED or look.pose == PlayerPose.Pose.DRAGGED
	if _was_down and look.pose == PlayerPose.Pose.STANDING:
		_up_s = 0.0
		_reach_out(look, body)
	_was_down = down
	if look.pose != PlayerPose.Pose.STANDING or look.facing.moving():
		_up_s = INF
	if _up_s >= SIT_UP_S + KNEES_S:
		return
	var row: StringName = Facing.row_name(look.facing.dir)
	held = StringName("%s_%s" % ["sit" if _up_s < SIT_UP_S else "crouch", row])
	held_frame = 0
	_up_s += delta
	if _up_s >= SIT_UP_S + KNEES_S:
		look.bounce.kick(STAND_KICK)


# The nearest teammate on their feet beside one who gets up had a hand in it: theirs goes out.
func _reach_out(look: PlayerLook, body: PlayerBody) -> void:
	var best: PlayerLook = null
	var best_px: float = NEAR_TILES * IslandLayout.TILE
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var mate := node as PlayerBody
		if mate == null or mate == body or mate.multiplayer != body.multiplayer or mate.left_island:
			continue
		var mates_look := mate.get_node_or_null(^"Look") as PlayerLook
		var gap: float = mate.global_position.distance_to(body.global_position)
		if mates_look != null and mates_look.pose == PlayerPose.Pose.STANDING and gap <= best_px:
			best = mates_look
			best_px = gap
	if best != null:
		best.bounce.kick(best.bounce.tuning.take_kick)
		best.gesture.play(BodyGesture.TAKE, look.global_position - best.global_position)


# What is left of the way the rope brings them: fast at first.
func _hauled(delta: float) -> Vector2:
	if _haul_age_s >= _haul_s:
		return Vector2.ZERO
	_haul_age_s += delta
	var left: float = 1.0 - clampf(_haul_age_s / _haul_s, 0.0, 1.0)
	return (_haul_from * left * left).round()


# The session's phrases reach every peer; each look hears its own body's.
func _listen(look: PlayerLook, body: PlayerBody) -> void:
	if _hears:
		return
	var session := CoopSession.of(body)
	if session == null:
		return
	_hears = true
	_hear(session.quick_chat_shown, func(peer_id: int, slot: int) -> void:
		if is_instance_valid(look) and is_instance_valid(body) and session.body(peer_id) == body:
			chat.begin(phrase_id(session, slot), look))
	_hear(session.item_tossed, func(from_peer: int, to_peer: int, _item_id: StringName, caught: bool) -> void:
		if not caught and is_instance_valid(look) and is_instance_valid(body) and session.body(to_peer) == body and session.body(from_peer) != null:
			_knock_in_s = TossTuning.standard().fly_s(session.body(from_peer).global_position.distance_to(body.global_position)))
	# sin-gasolina: the coast guard rows them back.
	_hear(SinGasolina.of(session).set_ashore, func(peer_id: int, _nth: int, _jabita: bool) -> void:
		if is_instance_valid(look) and is_instance_valid(body) and session.body(peer_id) == body:
			DinghyDrop.bring(body, look))
	_listen_to_duels(look, body, session, Suertes.of(session))


func _hear(told: Signal, heard: Callable) -> void:
	told.connect(heard)
	_heard.append([told, heard])


## The look leaves the tree: the session outlives it, and must not call on a body that is gone. One that comes
## back listens again.
func stop_listening() -> void:
	for pair: Array in _heard:
		var told: Signal = pair[0]
		if is_instance_valid(told.get_object()) and told.is_connected(pair[1] as Callable):
			told.disconnect(pair[1] as Callable)
	_heard.clear()
	_hears = false


# a-quien-le-toca: both players' bodies play, on every screen.
func _listen_to_duels(look: PlayerLook, body: PlayerBody, session: CoopSession, game: Suertes) -> void:
	# This body's opponent among `one` and `other`, or null when it is neither.
	var against := func(one: int, other: int) -> PlayerBody:
		if not is_instance_valid(look) or not is_instance_valid(body):
			return null
		if session.body(one) == body:
			return session.body(other)
		return session.body(one) if session.body(other) == body else null
	_hear(game.told, func(moment: Suertes.Moment, one: int, other: int) -> void:
		if moment == Suertes.Moment.LOST:
			_end_duel(look, body, session, one)
			return
		var foe: PlayerBody = against.call(one, other) if moment == Suertes.Moment.ROUND else null
		if foe != null:
			duel.begin(foe))
	_hear(game.hands_shown, func(one: int, other: int, hand: int, other_hand: int) -> void:
		if against.call(one, other) != null:
			var first: bool = session.body(one) == body
			duel.show_hand(hand if first else other_hand, other_hand if first else hand, look))
	_hear(game.ended, func(one: int, other: int) -> void:
		if against.call(one, other) != null:
			duel.end())


# `loser` lost a round: this body, or the one it plays against.
func _end_duel(look: PlayerLook, body: PlayerBody, session: CoopSession, loser: int) -> void:
	if not is_instance_valid(look) or not is_instance_valid(body) or duel.against() == null:
		return
	if session.body(loser) == body:
		duel.lose()
	elif session.body(loser) == duel.against():
		duel.win(look)


# ahi-te-va: a thing thrown to somebody whose hands are busy comes down on them first.
func _step_knock(delta: float, look: PlayerLook) -> void:
	if _knock_in_s == INF:
		return
	_knock_in_s -= delta
	if _knock_in_s <= 0.0:
		_knock_in_s = INF
		look.bounce.kick(look.bounce.tuning.hit_kick)
		look.gesture.play(BodyGesture.HURT)


## The id of the phrase in `slot` of the session's list.
static func phrase_id(session: CoopSession, slot: int) -> StringName:
	return session.phrases.line_id(slot) if session.phrases != null else &""
