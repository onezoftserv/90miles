class_name GuardSounds
extends Node
## la-guardia-y-los-bichos: one per peer, under the run's HUD beside AlarmSounds. Each frame it reads what this peer
## already holds of the hunt and plays what a hidden player listens for:
## - The eye over its own player filling (a loop that grows with it), and the moment they are in cover while a guard
##   is about.
## - A chase that is over with nobody caught.
## - Anybody a soldier takes hold of, and anybody who is free of them again, from where they are.
## What a soldier shouts and whistles is his own (CreatureData "Sounds", read by CreatureSounds), and what the boat
## calls is RunSounds'. The first sight of anything makes no sound. It writes nothing to the session, adds no synced
## property and draws no random number, so it never changes the simulation, and it is the same solo and offline.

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
var _captive: Dictionary[int, bool] = {}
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
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	var about: bool = false
	var chasing: bool = false
	for node: Node in session.entities.get_children():
		var guard := node as Creature
		if guard == null or guard.data == null or guard.is_queued_for_deletion():
			continue
		if guard.is_patrol():
			about = about or PatrolRoute.is_in_sight_state(guard.state_id)
			chasing = chasing or guard.state_id == PatrolRoute.State.CHASE
		elif guard.data.behavior == CreatureData.Behavior.SEARCH_CAPTURE:
			about = true
			chasing = chasing or guard.state_id == SearchCapture.State.CHASE
	_step_eye(about)
	var caught: bool = _step_captives()
	_step_chase(chasing, caught, delta)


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
	var here: Dictionary[int, bool] = {}
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body):
			continue
		here[peer] = true
		var now: bool = body.captive or body.taken
		var was: bool = _captive.get(peer, now)
		_captive[peer] = now
		any = any or now
		if now and not was:
			out.place(tuning.grab_id, body.global_position)
		elif was and not now and not body.meters.dead:
			out.place(tuning.free_id, body.global_position)
	for peer: int in _captive.keys():
		if not here.has(peer):
			_captive.erase(peer)
	return any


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
