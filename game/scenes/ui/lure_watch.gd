class_name LureWatch
extends Node
## candela-lejos (guardacostas-stealth "The guard drawn by your own fire"): this peer reads on the notice
## row when the guard comes ashore for the players' own smoke or noise and nobody watches the sea, and when
## that ends (the squad back aboard, or somebody spotted). With the fire too near the built raft it says
## that instead. It reads synced state and writes nothing to the run. Someone else's signal fire has lines
## of its own (Humareda) and is left to them. When it ends in a squall (the boat goes to port) or in fog, nobody
## watches the sea: the weather's own line says so (WeatherWatch), and this says nothing.

## recien-llegao, sound only (GuardWord): the line `key` is shown.
signal told(key: StringName)

const LINE_S: float = 6.0
const SMOKE_LINE: StringName = &"humareda_busy"
const NOISE_LINE: StringName = &"lure_noise"
const NEAR_LINE: StringName = &"lure_near"
const SPOTTED_LINE: StringName = &"lure_spotted"
const WATCHING_LINE: StringName = &"humareda_watching"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var words: HudText = HudText.load_default()
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The lines said, in order (tests).
var said: Array[StringName] = []

var _boat: Creature = null
var _open: bool = false


func _init() -> void:
	name = "LureWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session` as `peer_id`'s player from now on, writing on `row`. A squad already ashore says
## nothing.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_boat = LaunchSight.lured_boat(session)
	_open = _is_open()


## One frame of reading: the lines on the frames a lure starts and ends.
func step() -> void:
	if not is_instance_valid(session):
		return
	var was: Creature = _boat if is_instance_valid(_boat) else null
	var was_open: bool = _open
	_boat = LaunchSight.lured_boat(session)
	_open = _is_open()
	if _boat == was:
		return
	# In a squall or fog no boat sees a launch: neither that it is watched nor that the raft shows from there.
	var blind: bool = LaunchSight.blind_in(LaunchSight.weather_of(session))
	if _boat != null:
		if _open:
			_say(NOISE_LINE if PatrolData.ALERT_CAUSES[_boat.alert_cause] == &"noise" else SMOKE_LINE)
		elif Objective.raft_built(session) and not _is_others_fire() and not blind:
			_say(NEAR_LINE)
	elif was_open and not blind:
		_say(WATCHING_LINE if was == null or was.squad_state == PatrolRoute.Squad.NONE else SPOTTED_LINE)


# Whether the lure hides a launch of this island's raft (an island with no raft and no site has none).
func _is_open() -> bool:
	if _boat == null or _is_others_fire():
		return false
	var point: Vector2 = Objective.launch_point(session)
	return point != Vector2.ZERO and LaunchSight.lure_far_from(session, point) != null


func _is_others_fire() -> bool:
	var other := Humareda.of(session)
	return other != null and other.was_lit() and CreatureNav.cell_of(other.fire_px) == _boat.called_to


func _say(key: StringName) -> void:
	if screen_shown or session.off_island(local_peer) or not is_instance_valid(notice):
		return
	said.append(key)
	notice.show_line(words.line(key, CoopSession.locale_of(session)), LINE_S, HudNotice.Priority.ALERT)
	told.emit(key)
