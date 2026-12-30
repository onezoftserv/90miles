class_name Suertes
extends Node
## a-quien-le-toca (coop-networking "Rock, paper, scissors"): two players ashore, side by side, settle whose
## turn it is. One dares the other; when the other answers, both choose a hand in secret and the host shows
## the two at once. A draw is played again. It settles nothing in the rules: the loser says so with a joke,
## and playing lifts both a little now and then. A child of the session under the same name on every peer.
## Nobody is held: walking off, going down or an attack ends it. Solo: there is nobody to dare.

## What this peer shows changed: a dare, a game, its hands or its end.
signal changed
## Every peer, for the drawing (la-gente-tambien): both show their hands, and it is over. What else happens `told` says.
signal hands_shown(one: int, other: int, hand: int, other_hand: int)
signal ended(one: int, other: int)
## Every peer: a game between any two came to `moment`: `one` dares `other`, a round of theirs begins, their hands are
## shown, `one` lost to `other` (0 when this peer joined after their last round began), or nobody did.
signal told(moment: Moment, one: int, other: int)

enum Hand { ROCK, PAPER, SCISSORS }
enum Moment { DARE, ROUND, HANDS, LOST, DRAW }

const NODE_NAME: StringName = &"Suertes"
const TILE_PX: float = 16.0
const NONE: int = -1
## What a hand nobody chose is called in the run's dice (RunDice).
const HAND_ACT: StringName = &"hand"


## Host: two players at it.
class Game:
	extends RefCounted
	var players: Array[int] = []
	var hands: Dictionary[int, int] = {}
	var round_nth: int = 1
	## Seconds left to choose, or to show the hands when `shown`.
	var left_s: float = 0.0
	var shown: bool = false
	var health: Dictionary[int, float] = {}


var tuning: SuertesTuning = SuertesTuning.standard()
var session: CoopSession = null
## This peer's own game: who it is against (0 for none), the seconds left to choose and the hand chosen.
var against: int = 0
var choose_left_s: float = 0.0
var chosen: int = NONE
## Who dares this peer's player (0 for nobody), for `dared_left_s` more.
var dared_by: int = 0
var dared_left_s: float = 0.0

# Every peer: who plays whom, both ways.
var _facing: Dictionary[int, int] = {}
var _games: Array[Game] = []
# Host: whom each player dared, and when.
var _dares: Dictionary[int, int] = {}
var _dared_at_s: Dictionary[int, float] = {}
var _lifted_at_s: Dictionary[int, float] = {}


static func of(run_session: CoopSession) -> Suertes:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as Suertes
	if keeper == null:
		keeper = Suertes.new()
		keeper.name = NODE_NAME
		keeper.session = run_session
		run_session.add_child(keeper)
	return keeper


## Whether `one` beats `other`: 1, 0 for a draw, -1.
static func beats(one: int, other: int) -> int:
	return [0, 1, -1][posmod(one - other, 3)]


## Whether the player of `peer_id` is on their feet ashore.
func may_play(peer_id: int) -> bool:
	var body := session.body(peer_id)
	return body != null and HandOver.can_receive(body) and not session.off_island(peer_id) and not session.is_dropped(peer_id)


## This peer's player dares `peer_id`'s, or takes their dare.
func ask(peer_id: int) -> void:
	request_dare.rpc_id(CoopSession.HOST_ID, peer_id)


## This peer's player shows `hand`.
func choose(hand: int) -> void:
	if against == 0 or chosen != NONE or choose_left_s <= 0.0:
		return
	chosen = hand
	request_hand.rpc_id(CoopSession.HOST_ID, hand)
	changed.emit()


@rpc("any_peer", "call_local", "reliable")
func request_dare(peer_id: int) -> void:
	if multiplayer.is_server() and session.may_ask(_sender()):
		answer_dare(_sender(), peer_id)


@rpc("any_peer", "call_local", "reliable")
func request_hand(hand: int) -> void:
	if multiplayer.is_server() and session.may_ask(_sender()):
		answer_hand(_sender(), hand)


## Host: `peer_id` dares `other`, or takes the dare that stands. Whether anything came of it.
func answer_dare(peer_id: int, other: int) -> bool:
	if peer_id == other or not may_play(peer_id) or not may_play(other) or game_of(peer_id) != null or game_of(other) != null:
		return false
	if session.body(peer_id).position.distance_to(session.body(other).position) > tuning.apart_tiles * TILE_PX:
		return false
	var now_s: float = session.clock.call()
	if _dares.get(other, 0) == peer_id and now_s - _dared_at_s[other] <= tuning.dare_stands_s:
		_begin(other, peer_id)
		return true
	if now_s - _dared_at_s.get(peer_id, -INF) < tuning.dare_every_s:
		return false
	_dares[peer_id] = other
	_dared_at_s[peer_id] = now_s
	show_dare.rpc(peer_id, other)
	return true


## Host: `peer_id` shows `hand`; the first one counts.
func answer_hand(peer_id: int, hand: int) -> bool:
	var game := game_of(peer_id)
	if game == null or game.shown or game.hands.has(peer_id) or not Hand.values().has(hand):
		return false
	game.hands[peer_id] = hand
	return true


func game_of(peer_id: int) -> Game:
	for game: Game in _games:
		if game.players.has(peer_id):
			return game
	return null


func _begin(one: int, other: int) -> void:
	for peer_id: int in [one, other] as Array[int]:
		_dares.erase(peer_id)
	var game := Game.new()
	game.players = [one, other]
	for peer_id: int in game.players:
		game.health[peer_id] = session.body(peer_id).meters.health
	_games.append(game)
	_next_round(game)


func _next_round(game: Game) -> void:
	game.hands.clear()
	game.shown = false
	game.left_s = tuning.choose_s
	show_round.rpc(game.players[0], game.players[1])


func _physics_process(delta: float) -> void:
	# The frame after the host's connection is lost, the peer is still there and answers nothing.
	var peer: MultiplayerPeer = session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	if multiplayer.is_server():
		step(delta)
	_count_down(delta)


func _count_down(delta: float) -> void:
	choose_left_s = maxf(choose_left_s - delta, 0.0)
	if dared_by != 0:
		dared_left_s -= delta
		if dared_left_s <= 0.0:
			dared_by = 0
			changed.emit()


## Host: `delta` seconds of every game.
func step(delta: float) -> void:
	for game: Game in _games.duplicate():
		if not _goes_on(game):
			_end(game)
			continue
		game.left_s -= delta
		if game.shown:
			if game.left_s <= 0.0:
				_after_the_hands(game)
		elif game.left_s <= 0.0 or game.hands.size() == game.players.size():
			_show_hands(game)


# Both on their feet, side by side, and nobody hurting them.
func _goes_on(game: Game) -> bool:
	for peer_id: int in game.players:
		if not may_play(peer_id) or session.body(peer_id).meters.health < game.health[peer_id] - 1.0:
			return false
	return session.body(game.players[0]).position.distance_to(session.body(game.players[1]).position) <= tuning.apart_tiles * TILE_PX


func _show_hands(game: Game) -> void:
	for peer_id: int in game.players:
		if not game.hands.has(peer_id):
			# la-misma-suerte: the hand of whoever chose none is the run's.
			game.hands[peer_id] = RunDice.next(session, session.body(peer_id), HAND_ACT).randi_range(0, Hand.size() - 1)
	game.shown = true
	game.left_s = tuning.show_s
	show_hands.rpc(game.players[0], game.players[1], game.hands[game.players[0]], game.hands[game.players[1]])


func _after_the_hands(game: Game) -> void:
	var one: int = game.players[0]
	var other: int = game.players[1]
	var won: int = beats(game.hands[one], game.hands[other])
	if won == 0 and game.round_nth < tuning.rounds:
		game.round_nth += 1
		_next_round(game)
		return
	var now_s: float = session.clock.call()
	for peer_id: int in game.players:
		if now_s - _lifted_at_s.get(peer_id, -INF) >= tuning.animo_every_s:
			_lifted_at_s[peer_id] = now_s
			session.body(peer_id).meters.add(DataEnums.Meter.MORALE, tuning.animo)
	if won == 0:
		show_draw.rpc(one, other)
	else:
		var lost: int = other if won > 0 else one
		Fechorias.tally(session.body(lost), Fechorias.Deed.LOST_DRAW)
		show_loser.rpc(lost, randi() % tuning.lost_es.size())
	_end(game)


func _end(game: Game) -> void:
	_games.erase(game)
	show_end.rpc(game.players[0], game.players[1])


@rpc("authority", "call_local", "reliable")
func show_dare(peer_id: int, other: int) -> void:
	_say(peer_id, SuertesTuning.pair(tuning.dare, _locale(), session.is_woman(peer_id)))
	told.emit(Moment.DARE, peer_id, other)
	if other == multiplayer.get_unique_id():
		dared_by = peer_id
		dared_left_s = tuning.dare_stands_s
		changed.emit()


@rpc("authority", "call_local", "reliable")
func show_round(one: int, other: int) -> void:
	_facing[one] = other
	_facing[other] = one
	told.emit(Moment.ROUND, one, other)
	var own: int = multiplayer.get_unique_id()
	if own != one and own != other:
		return
	against = other if own == one else one
	dared_by = 0
	chosen = NONE
	choose_left_s = tuning.choose_s
	changed.emit()


@rpc("authority", "call_local", "reliable")
func show_hands(one: int, other: int, hand: int, other_hand: int) -> void:
	_say(one, SuertesTuning.pick(tuning.hands_es, tuning.hands_en, hand, _locale(), session.is_woman(one)))
	_say(other, SuertesTuning.pick(tuning.hands_es, tuning.hands_en, other_hand, _locale(), session.is_woman(other)))
	hands_shown.emit(one, other, hand, other_hand)
	told.emit(Moment.HANDS, one, other)
	if against != 0 and [one, other].has(multiplayer.get_unique_id()):
		choose_left_s = 0.0
		changed.emit()


@rpc("authority", "call_local", "reliable")
func show_loser(peer_id: int, index: int) -> void:
	_say(peer_id, SuertesTuning.pick(tuning.lost_es, tuning.lost_en, index, _locale(), session.is_woman(peer_id)))
	told.emit(Moment.LOST, peer_id, _facing.get(peer_id, 0))


@rpc("authority", "call_local", "reliable")
func show_draw(one: int, other: int) -> void:
	_say(one, SuertesTuning.pair(tuning.drawn, _locale(), session.is_woman(one)))
	told.emit(Moment.DRAW, one, other)


@rpc("authority", "call_local", "reliable")
func show_end(one: int, other: int) -> void:
	ended.emit(one, other)
	_facing.erase(one)
	_facing.erase(other)
	if [one, other].has(multiplayer.get_unique_id()):
		against = 0
		chosen = NONE
		choose_left_s = 0.0
		changed.emit()


func _say(peer_id: int, line: String) -> void:
	var body := session.body(peer_id)
	if body != null and not line.is_empty():
		session.show_bubble(body, line)


func _locale() -> String:
	return CoopSession.locale_of(session)


func _sender() -> int:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender if sender != 0 else multiplayer.get_unique_id()
