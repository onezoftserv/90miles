class_name WorkRadio
extends Node
## radio-de-faena: one per peer, under the run's HUD beside RunSounds and DangerMusic. By day, while
## somebody works near camp (a tick of work, as this peer's WorkFx reports it, within reach of a
## fire, a bench, a build site or a raft), a tinny radio bed plays from the camp: full beside it,
## fading with the listener's distance, and for a while after the last tick. It stops when the
## music's danger state turns (DangerState, read from this peer's DangerMusic), while the patrol
## layer is heard, on a crossing, and at dusk and night: silence at night means "be quiet".
## It reads state this peer already holds, writes nothing to the session, adds no synced property
## or RPC and draws no random number, so it never changes the simulation; no creature, soldier or
## boat hears it. Solo and offline it works the same: one player's work is work.

const TILE_PX: float = 16.0
## Seconds between looks for the camp things (they change rarely).
const CAMP_SCAN_S: float = 0.5

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: WorkRadioTuning = null
## Where the level goes: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## The danger state behind this peer's music (DangerMusic.state), or null: never in danger.
var danger_state: DangerState = null
## The music's patrol layer level now (DangerMusic.patrol_level), when given.
var patrol_source: Callable = Callable()
## This peer's sky, read each frame; tests replace it.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()

var _bound: bool = false
var _now_s: float = 0.0
var _last_work_s: float = -INF
var _camp_at: Vector2 = Vector2.ZERO
var _camps: Array[Vector2] = []
var _scan_in_s: float = 0.0
var _sent: float = -1.0
## la-vitrola: the programme on the air (an index of WorkRadioTuning.programmes, -1 before the first), and the
## seconds left of it.
var _on: int = -1
var _left_s: float = 0.0


func _init() -> void:
	name = "WorkRadio"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	if _bound and tuning != null:
		_send(0.0)


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = load(WorkRadioTuning.STANDARD_PATH) as WorkRadioTuning
	_last_work_s = -INF
	_scan_in_s = 0.0
	_bound = true
	step(0.0)


## A tick of work landed at `at` (WorkFx.ticked). Work away from every camp thing is not camp work.
func note_work(at: Vector2, _material: StringName = &"") -> void:
	if not _bound or tuning == null:
		return
	_scan_camps()
	var reach_px: float = tuning.camp_tiles * TILE_PX
	var nearest_px: float = INF
	for camp: Vector2 in _camps:
		var gap_px: float = camp.distance_to(at)
		if gap_px <= reach_px and gap_px < nearest_px:
			nearest_px = gap_px
			_camp_at = camp
	if is_finite(nearest_px):
		_last_work_s = _now_s


## One frame: the radio's level for this peer now.
func step(delta: float) -> void:
	if not _bound or tuning == null or not is_instance_valid(session):
		return
	_now_s += delta
	_scan_in_s -= delta
	var level: float = level_now()
	if level > 0.0:
		_follow_the_programme(delta)
	_send(level)


## la-vitrola: the loop on the air, &"" before the first.
func programme() -> StringName:
	return tuning.programmes[_on] if _on >= 0 and _on < tuning.programmes.size() else &""


# The next programme when the radio comes on anew or the one on the air has played once through. While
# another music has the turn the radio waits where it was, so its time does not run.
func _follow_the_programme(delta: float) -> void:
	var out: Node = _out()
	if tuning.programmes.is_empty() or not is_instance_valid(out):
		return
	if _sent > 0.0:
		if not (out.has_method(&"turn_taken") and bool(out.call(&"turn_taken", programme()))):
			_left_s -= delta
		if _left_s > 0.0:
			return
	_send(0.0)
	_on = (_on + 1) % tuning.programmes.size() if _on >= 0 else _first()
	var bank := out.get(&"bank") as SoundBank
	var sound: SoundData = bank.entry(programme()) if bank != null else null
	_left_s = sound.stream.get_length() if sound != null and sound.stream != null else tuning.linger_s


# The programme a run begins with: another one another run, from the run's own seed.
func _first() -> int:
	var run_seed: Variant = session.world_state.get("run_seed", 0)
	return posmod(run_seed if run_seed is int else 0, tuning.programmes.size())


## The level asked of the radio now (0 to 1).
func level_now() -> float:
	if not working() or quieted():
		return 0.0
	var ear: Variant = EarSpot.at(session, local_peer)
	if ear == null or not _hears_the_camp():
		return 0.0
	return tuning.level_at((ear as Vector2).distance_to(_camp_at) / TILE_PX)


## True while camp work was heard within the linger.
func working() -> bool:
	return _now_s - _last_work_s <= tuning.linger_s


## True while the radio must be silent whatever the work: not a day phase, danger, the patrol near.
func quieted() -> bool:
	if not tuning.plays_in(phase_source.call()):
		return true
	if danger_state != null and danger_state.danger:
		return true
	if tuning.patrol_quiets and patrol_source.is_valid() and float(patrol_source.call()) > 0.0:
		return true
	return false


## The camp things this peer has now, in world pixels (for checks).
func camps() -> Array[Vector2]:
	_scan_in_s = 0.0
	_scan_camps()
	return _camps.duplicate()


# The camp things of this peer's world: every fire, bench, build site and raft that offers an
# interactable. Looked for at most every CAMP_SCAN_S.
func _scan_camps() -> void:
	if _scan_in_s > 0.0 or not is_inside_tree() or not is_instance_valid(session):
		return
	_scan_in_s = CAMP_SCAN_S
	_camps.clear()
	var seen: Dictionary[int, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var point := node as Interactable
		if point == null or point.is_queued_for_deletion() or point.multiplayer != session.multiplayer:
			continue
		var thing := point.get_parent() as Node2D
		if thing == null or seen.has(thing.get_instance_id()):
			continue
		if thing is Fire or thing is Workbench or thing is BuildSite or thing is Raft:
			seen[thing.get_instance_id()] = true
			_camps.append(thing.global_position)


func _send(level: float) -> void:
	if is_equal_approx(level, _sent):
		return
	_sent = level
	var out: Node = _out()
	if is_instance_valid(out) and out.has_method(&"has_loop") and out.call(&"has_loop", programme()):
		out.call(&"set_loop_level", programme(), level)


func _out() -> Node:
	return audio if audio != null else AudioManager


# Whether this peer's player, or whoever they watch, can hear the camp: alive, with a body, on an island.
# la-orilla-del-cangrejo: a crab is ashore, whomever its player watched.
func _hears_the_camp() -> bool:
	if EarSpot.as_crab(session, local_peer):
		return true
	var body: PlayerBody = EarSpot.body(session, local_peer)
	if not is_instance_valid(body) or body.meters == null or body.meters.dead or body.left_island:
		return false
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() and crossing.peers().has(EarSpot.peer(session, local_peer)):
			return false
	return true
