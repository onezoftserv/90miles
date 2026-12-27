class_name GuardWord
extends RefCounted
## recien-llegao: what the patrol's news is to the ear, one word for one moment. RunSounds hands it each call of a boat
## (a new alert serial) and the lines this peer's player reads about who watches the sea (LureWatch, Humareda), and
## plays what it answers:
## - Somebody was seen: the alarm. Nobody was found, the hour, a launch reporting in: the all-clear.
##   que-la-musica-respire: that one a moment later, and not at all if a boat has raised the alarm by then or still hunts.
## - The squad went ashore after something else and nobody watches the sea: the sea opens, a breath after the alarm that
##   brought them. When it ends the sea shuts, and that is heard in place of the all-clear that falls on it. The party's
##   own smoke or noise holds the guard until somebody is seen; somebody else's signal fire until its squad has been
##   back aboard for a while, whoever is seen meanwhile (LaunchSight).
##   lo-que-acaba-de-pasar: in a squall the guard goes back to port and watches nothing, so the sea is not heard to shut.
## - The boat goes on its way with a friend aboard: they are rowed off, in place of the all-clear, once for each.
## While the scene of a party that was caught plays, the boat's going says nothing. It reads what this peer already
## holds and writes nothing.

var tuning: GuardSoundTuning = null
var bank: SoundBank = null
## Whoever is aboard in the first seconds was taken before this peer came, and is no news.
var settle_s: float = 0.0

var _session: CoopSession = null
var _peer: int = 0
var _now_s: float = 0.0
var _since_s: float = 0.0
# The sea was heard to open, or is about to be; whether somebody else's signal fire opened it; and else the boat that was
# drawn away, once it was seen.
var _open: bool = false
var _open_at_s: float = INF
var _others_fire: bool = false
var _drawn: bool = false
var _boat: Creature = null
# When the sea is to be heard shut; and when a word that stands in for the all-clear and an alarm were last heard.
var _shut_at_s: float = INF
var _said_s: float = -INF
var _alert_s: float = -INF
# que-la-musica-respire: when the all-clear that a boat called is to be heard.
var _calm_at_s: float = INF
# By boat (instance id): its squad as last seen. The boat's call comes as the squad is back, not before.
var _squads: Dictionary[int, int] = {}
# By peer: the boat that hauled them out of the water, for as long as they are not free.
var _hauled: Dictionary[int, int] = {}
# The friends aboard who were told of, or whom no boat of this island took.
var _told: Array[int] = []
# la-mar-con-lo-suyo: whoever went for the first time with the boat whose call was read last.
var _went: Array[int] = []


func bind(run_session: CoopSession, peer_id: int, now_s: float = 0.0) -> void:
	_session = run_session
	_peer = peer_id
	_now_s = now_s
	_since_s = now_s
	if tuning == null:
		tuning = GuardSoundTuning.standard()


## A line about the guard is shown to this peer's player, by the keeper of somebody else's signal fire (`others_fire`)
## or for what the party did.
func told(key: StringName, others_fire: bool = false) -> void:
	if tuning.open_lines.has(key):
		_forget_the_sea()
		_open_at_s = _now_s + tuning.sea_after_s
		_others_fire = others_fire
	elif key == tuning.shut_line or key == tuning.spotted_line:
		_shut(key == tuning.spotted_line)


## One frame, before the boats are read: whether the guard that was drawn away still is.
func look(now_s: float) -> void:
	_now_s = now_s
	if not _open and _open_at_s == INF and _shut_at_s == INF:
		return
	# The launch went, or this player is not there to care.
	if _session.off_island(_peer):
		_forget_the_sea()
		return
	if _shut_at_s < INF:
		return
	if _others_fire:
		# Only the end of it counts there: a sighting ends the lure and leaves the squad where it is.
		var fire := Humareda.of(_session)
		if fire == null:
			_forget_the_sea()
		elif not fire.busy:
			_shut(false)
		return
	var now: Creature = LaunchSight.lured_boat(_session)
	if now != null:
		_drawn = true
		_boat = now
	elif _drawn and is_instance_valid(_boat) and not _boat.is_queued_for_deletion():
		_shut(_boat.squad_state != PatrolRoute.Squad.NONE)
	elif _drawn:
		_forget_the_sea()


## What `boat`'s new call is heard as, empty for nothing.
func of_call(boat: Creature) -> StringName:
	_went.clear()
	if PatrolRoute.is_alert_state(boat.state_id):
		_alert_s = _now_s
		_shut_at_s = INF
		_calm_at_s = INF
		return bank.patrol_alert_id
	if _in_scene():
		return &""
	var gone: bool = false
	for peer: int in _aboard(boat):
		if not _told.has(peer):
			_told.append(peer)
			_went.append(peer)
			gone = true
	if gone:
		_forget_the_sea()
		_said_s = _now_s
		_calm_at_s = INF
		return tuning.rowed_off_id
	# This is the boat whose squad was away, whether the line that says so came before it or is still to come.
	# un-texto-a-la-vez: at somebody else's fire the guard is back at sea a while after its squad (Humareda.back_after_s):
	# the boat's call is its all-clear, and the sea is heard to shut with the line that says so.
	var still_away: bool = _others_fire and Humareda.of(_session) != null and Humareda.of(_session).busy
	if (_open or _shut_at_s < INF) and not still_away and not LaunchSight.in_port(_session) and boat.squad_state == PatrolRoute.Squad.NONE and _was_out(boat):
		_forget_the_sea()
		_said_s = _now_s
		_calm_at_s = INF
		return tuning.sea_shut_id
	if _shut_at_s == INF and _now_s - _said_s >= tuning.one_moment_s:
		_calm_at_s = minf(_calm_at_s, _now_s + tuning.one_moment_s)
	return &""


## la-mar-con-lo-suyo: whether the call read last is that of the boat that goes off with this peer's own player.
func goes_with_me() -> bool:
	return _went.has(_peer)


## la-mar-con-lo-suyo: the ears have left the island: an all-clear about to be heard is not kept for the landing.
func drop_calm() -> void:
	_calm_at_s = INF


## After the boats were read: what is due now, empty for nothing.
func due(boats: Array[Creature]) -> StringName:
	_remember(boats)
	if _in_scene():
		_forget_the_sea()
		_calm_at_s = INF
	if _now_s >= _shut_at_s:
		_shut_at_s = INF
		_said_s = _now_s
		_calm_at_s = INF
		return tuning.sea_shut_id
	if _now_s >= _calm_at_s:
		_calm_at_s = INF
		if not _hunting(boats):
			return bank.patrol_calm_id
	if _now_s >= _open_at_s:
		_open_at_s = INF
		_open = true
		return tuning.sea_open_id
	return &""


# The sea is watched again. `spotted`: because somebody was seen, whose alarm or shout comes first.
func _shut(spotted: bool) -> void:
	if _shut_at_s < INF:
		return
	# What was not heard to open is not heard to shut: then the boat's own call says it all.
	var heard: bool = _open
	_forget_the_sea()
	# lo-que-acaba-de-pasar: in a squall there is no sea watched to be shut: the boat's own all-clear stands.
	var port: bool = LaunchSight.in_port(_session)
	if spotted or (heard and not port):
		_calm_at_s = INF
	if not heard or port:
		return
	if not spotted:
		# The boat's call may be a moment behind, and it may have a friend aboard.
		_shut_at_s = _now_s + tuning.one_moment_s
	elif _now_s - _alert_s >= tuning.one_moment_s:
		_shut_at_s = _now_s + tuning.sea_after_s


func _forget_the_sea() -> void:
	_open = false
	_open_at_s = INF
	_shut_at_s = INF
	_others_fire = false
	_drawn = false
	_boat = null


# The whole party was caught, and the scene of it plays.
func _in_scene() -> bool:
	var scene := CaptureScene.of(_session)
	return scene != null and scene.playing


# Whether any of `boats` is after somebody now. One that waits for its squad says nothing of its own.
func _hunting(boats: Array[Creature]) -> bool:
	return boats.any(func(boat: Creature) -> bool:
		return boat.state_id in [PatrolRoute.State.ALERT_LOCK, PatrolRoute.State.ALERT_SEARCH, PatrolRoute.State.CHASE])


# Whether the squad of `boat` was still away at the last look.
func _was_out(boat: Creature) -> bool:
	return _squads.get(boat.get_instance_id(), PatrolRoute.Squad.NONE) != PatrolRoute.Squad.NONE


# The players `boat` goes off with: rowed out to it by its squad, or hauled out of the water by it.
func _aboard(boat: Creature) -> Array[int]:
	var found: Array[int] = []
	var key: int = boat.get_instance_id()
	var rowed: bool = _was_out(boat)
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if is_instance_valid(body) and (_hauled.get(peer, 0) == key or body.taken and rowed):
			found.append(peer)
	return found


# Whoever is free again can be taken again; and whoever the cutter took at sea (no squad is out, and no boat here
# hauled them) is not this boat's news.
func _remember(boats: Array[Creature]) -> void:
	_squads.clear()
	var out: bool = false
	for boat: Creature in boats:
		_squads[boat.get_instance_id()] = boat.squad_state
		out = out or boat.squad_state != PatrolRoute.Squad.NONE
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if not is_instance_valid(body) or not (body.captive or body.taken):
			_told.erase(peer)
			_hauled.erase(peer)
			continue
		if body.captive_aboard and not _hauled.has(peer) and not boats.is_empty():
			_hauled[peer] = _nearest(boats, body.global_position).get_instance_id()
		if _told.has(peer):
			continue
		# In the soldiers' hands ashore they are not gone yet, and whoever comes then will see them go.
		var before: bool = _now_s - _since_s < settle_s and (body.taken or body.captive_aboard)
		if before or body.taken and not out and not _hauled.has(peer):
			_told.append(peer)


static func _nearest(boats: Array[Creature], at: Vector2) -> Creature:
	var best: Creature = boats[0]
	for boat: Creature in boats:
		if boat.global_position.distance_squared_to(at) < best.global_position.distance_squared_to(at):
			best = boat
	return best
