class_name ToldGains
extends RefCounted
## a-la-pelota: what this peer's player gains that another sound tells already, so that neither the bag's blip
## (RunSounds) nor the meters' cue (MetersHud) is heard over it: what a friend threw and they caught (entre-socios), a
## pitch they let by, an out, the hit that cheers them up, a deal, and what the station's cook gave them. Word of it
## and the gain itself reach a guest by two ways, one a moment after the other. It reads what every peer is told and
## writes nothing.

## A gain this long after word of it is still the one that was told, in seconds.
const TOLD_S: float = 0.5

var _session: CoopSession = null
var _peer: int = 0
var _now_s: float = 0.0
# Until when a gain of the bag's, and one of the meters', is told by another sound.
var _bag_until_s: float = -INF
var _meters_until_s: float = -INF
# The ball on its way to this peer's player, how many they had of it, and until when it can still come.
var _ball: StringName = &""
var _had: int = 0
var _ball_until_s: float = -INF
# By batter: who threw what is on its way to them.
var _pitchers: Dictionary[int, int] = {}
var _trade: WeakRef = null


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	_session = run_session
	_peer = peer_id
	if _session.item_tossed.is_connected(_on_tossed):
		return
	_session.item_tossed.connect(_on_tossed)
	var bate := AlBate.of(_session)
	bate.pitched.connect(_on_pitched)
	bate.missed.connect(_on_missed)
	bate.batted.connect(_on_batted)
	bate.caught.connect(_on_out)
	SinGasolina.of(_session).set_ashore.connect(_on_set_ashore)
	SinGasolina.of(_session).back_from_the_station.connect(_tell_all)


## One frame, `now_s` on the listener's clock.
func step(now_s: float) -> void:
	_now_s = now_s
	_follow_trade()


## Whether what has just come into the bag is told by another sound. One word is good for one gain.
func takes_bag() -> bool:
	if _ball_came():
		_ball_until_s = -INF
		return true
	var told: bool = _now_s <= _bag_until_s
	_bag_until_s = -INF
	return told


## Whether what the meters gained at once just now is told by another sound.
func has_meters() -> bool:
	return _now_s <= _meters_until_s


func _ball_came() -> bool:
	if _now_s > _ball_until_s:
		return false
	var body: PlayerBody = _session.body(_peer)
	return is_instance_valid(body) and body.inventory.count_id(_ball) > _had


func _tell_bag() -> void:
	_bag_until_s = _now_s + TOLD_S


func _tell_meters() -> void:
	_meters_until_s = _now_s + TOLD_S


func _tell_all() -> void:
	_tell_bag()
	_tell_meters()


func _on_tossed(_from_peer: int, to_peer: int, _item_id: StringName, caught: bool) -> void:
	if caught and to_peer == _peer:
		_tell_bag()


func _on_pitched(pitcher: int, batter: int, item_id: StringName) -> void:
	_pitchers[batter] = pitcher
	var body: PlayerBody = _session.body(_peer)
	if batter != _peer or not is_instance_valid(body):
		return
	_ball = item_id
	_had = body.inventory.count_id(item_id)
	_ball_until_s = _now_s + AlBate.of(_session).let_by_s() + TOLD_S


func _on_missed(batter: int, _out: bool) -> void:
	if batter == _peer:
		_ball_until_s = -INF


# A hit cheers up whoever batted it and whoever threw it.
func _on_batted(batter: int, _item_id: StringName, _spot: Vector2, _fly_s: float, result: AlBate.Result) -> void:
	_on_missed(batter, false)
	if result != AlBate.Result.FOUL and _shows([batter, _pitchers.get(batter, 0)]):
		_tell_meters()


func _on_out(catcher: int) -> void:
	_on_both(catcher)


func _on_set_ashore(peer: int, _nth: int, _jabita: bool) -> void:
	_on_both(peer)


# `peer`'s bag and meters have gained at once.
func _on_both(peer: int) -> void:
	if peer == _peer:
		_tell_bag()
	if _shows([peer]):
		_tell_meters()


# Whether the meters on this screen are those of one of `peers`: a dead player reads the friend's they watch.
func _shows(peers: Array[int]) -> bool:
	return peers.has(EarSpot.peer(_session, _peer))


# The island's people come and go with it, and their keeper of trades with them.
func _follow_trade() -> void:
	var people := NpcKeeper.of(_session)
	var trade: TradeKeeper = people.trade if people != null else null
	if trade == (_trade.get_ref() if _trade != null else null):
		return
	_trade = weakref(trade) if trade != null else null
	if trade != null and not trade.answered.is_connected(_on_answered):
		trade.answered.connect(_on_answered)


func _on_answered(_npc_id: StringName, answer: int) -> void:
	if answer == TradeRules.Answer.OK:
		_tell_all()
