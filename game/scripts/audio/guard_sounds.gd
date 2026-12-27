class_name GuardSounds
extends Node
## la-guardia-y-los-bichos: one per peer, under the run's HUD beside AlarmSounds. Each frame it reads what this peer
## already holds of the hunt and plays what a hidden player listens for:
## - The eye over its own player filling (a loop that grows with it), and the moment they are in cover while a guard
##   is about.
## - A chase that is over with nobody caught.
## - Anybody a soldier takes hold of, and anybody who is free of them again, from where they are.
## - a-la-pelota: the launch that brings a friend back because it has no gas to take them any further (SinGasolina), or
##   the whole party from the station, in place of that freeing; and the bag of food the cook gave this player.
## What a soldier shouts and whistles is his own (CreatureData "Sounds", read by CreatureSounds), and what the boat
## calls is RunSounds'. The first sight of anything makes no sound. It writes nothing to the session, adds no synced
## property and draws no random number, so it never changes the simulation, and it is the same solo and offline.


## What is heard `left_s` from now by itself, from nowhere in particular.
class Later:
	extends RefCounted
	var id: StringName = &""
	var left_s: float = 0.0


var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: GuardSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()

var _body: PlayerBody = null
var _hidden: bool = false
var _hidden_s: float = -INF
# By peer: in a soldier's hands as last seen.
var _captive := ChangeWatch.new()
# a-la-pelota: when the scene of a party that was caught last played; and by peer, when somebody let go as it ended is to
# be heard free, if word does not come first that they were brought back.
var _scene_s: float = -INF
var _freed: Dictionary[int, float] = {}
var _soon: Array[Later] = []
var _launch_s: float = -INF
# Who has just been set ashore, not told yet.
var _ashore: Array[int] = []
# A chase is on, and the seconds since the last guard who ran after somebody.
var _chase: bool = false
var _quiet_s: float = 0.0
var _now_s: float = 0.0
var _bound: bool = false


func _init() -> void:
	name = "GuardSounds"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	out.hush()


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = GuardSoundTuning.standard()
	out.bind(run_session, peer_id)
	_captive.settle_s = tuning.settle_s
	var station := SinGasolina.of(session)
	if not station.set_ashore.is_connected(_on_set_ashore):
		station.set_ashore.connect(_on_set_ashore)
		station.back_from_the_station.connect(_on_brought_back)
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	_step_ashore()
	_step_soon(delta)
	var about: Array[Creature] = guards_about(session)
	var chasing: bool = about.any(func(guard: Creature) -> bool:
		return guard.state_id == (PatrolRoute.State.CHASE if guard.is_patrol() else SearchCapture.State.CHASE))
	_step_eye(not about.is_empty())
	var caught: bool = _step_captives()
	_step_chase(chasing, caught, delta)


## The guards about `run_session`'s island now: the soldiers ashore and the boats in sight.
static func guards_about(run_session: CoopSession) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in run_session.entities.get_children():
		var guard := node as Creature
		if guard == null or guard.data == null or guard.is_queued_for_deletion():
			continue
		if PatrolRoute.is_in_sight_state(guard.state_id) if guard.is_patrol() else guard.data.behavior == CreatureData.Behavior.SEARCH_CAPTURE:
			found.append(guard)
	return found


# --- this player ----------------------------------------------------------------------------------

func _step_eye(about: bool) -> void:
	var body: PlayerBody = session.body(local_peer)
	var hidden: bool = is_instance_valid(body) and body.stealth_state == MovementStep.Stealth.HIDDEN
	if body != _body:
		_body = body
		_hidden = hidden
	var open: bool = is_instance_valid(body) and not hidden and not body.captive and not body.meters.dead and body.spot_shown > 0.0
	out.ask(tuning.eye_id, lerpf(tuning.eye_floor, 1.0, clampf(body.spot_shown, 0.0, 1.0)) if open else 0.0)
	if hidden and not _hidden and about and _now_s - _hidden_s >= tuning.hidden_gap_s:
		_hidden_s = _now_s
		out.play(tuning.hidden_id)
	_hidden = hidden


# --- everybody ------------------------------------------------------------------------------------

# Whether anybody is in their hands now.
func _step_captives() -> bool:
	var any: bool = false
	var here: Array[int] = []
	var scene := CaptureScene.of(session)
	if scene != null and scene.playing:
		_scene_s = _now_s
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body):
			continue
		here.append(peer)
		var now: bool = body.captive or body.taken
		any = any or now
		var change: float = _captive.observe(peer, 1.0 if now else 0.0, _now_s)
		if change > 0.0:
			out.place(tuning.grab_id, body.global_position)
		elif change < 0.0 and not body.meters.dead:
			_freed[peer] = _now_s + (tuning.one_moment_s if _now_s - _scene_s < tuning.one_moment_s else 0.0)
		if _now_s >= _freed.get(peer, INF):
			_freed.erase(peer)
			out.place(tuning.free_id, body.global_position)
	_captive.keep_only(here)
	return any


# --- a-la-pelota: brought back ---------------------------------------------------------------------

# Told in the next step, for one launch may bring two, one word each.
func _on_set_ashore(peer: int, _nth: int, jabita: bool) -> void:
	_let_go(peer)
	if not is_instance_valid(session.body(peer)):
		return
	_ashore.append(peer)
	if peer == local_peer and jabita:
		_later(tuning.jabita_id, tuning.jabita_after_s)


# Every peer reads who it is, wherever they are, so every peer hears it: only its side says where. Whoever is aboard
# hears it as their own.
func _step_ashore() -> void:
	if _ashore.is_empty():
		return
	var aboard: Array[int] = _ashore.duplicate()
	_ashore.clear()
	if _now_s - _launch_s < tuning.one_moment_s:
		return
	_launch_s = _now_s
	var body: PlayerBody = session.body(aboard[0])
	if aboard.has(local_peer):
		out.play(tuning.launch_id)
	elif is_instance_valid(body):
		out.play(tuning.launch_id, tuning.launch_db, out.bearing(body.global_position))


# The whole party, this player with it: a breath later, for what was taken from them is told first (AlarmSounds).
func _on_brought_back() -> void:
	for peer: int in session.peer_ids():
		_let_go(peer)
	_later(tuning.launch_id, tuning.launch_after_s)
	var body: PlayerBody = session.body(local_peer)
	if is_instance_valid(body) and not body.meters.dead:
		_later(tuning.jabita_id, tuning.launch_after_s + tuning.jabita_after_s)


# `peer` is free, and that is told by the launch: a guest may still be sent how they were a moment ago.
func _let_go(peer: int) -> void:
	_captive.forget(peer)
	_freed.erase(peer)


func _later(id: StringName, wait_s: float) -> void:
	var later := Later.new()
	later.id = id
	later.left_s = wait_s
	_soon.append(later)


func _step_soon(delta: float) -> void:
	for later: Later in _soon.duplicate():
		later.left_s -= delta
		if later.left_s <= 0.0:
			_soon.erase(later)
			out.play(later.id)


# A chase ends when no guard has run after anybody for a while; with somebody caught there is nothing to be glad of.
func _step_chase(chasing: bool, caught: bool, delta: float) -> void:
	if caught:
		_chase = false
		return
	if chasing:
		_chase = true
		_quiet_s = 0.0
		return
	if not _chase:
		return
	_quiet_s += delta
	if _quiet_s < tuning.lost_after_s:
		return
	_chase = false
	if is_instance_valid(_body) and not _body.meters.dead:
		out.play(tuning.lost_id)
