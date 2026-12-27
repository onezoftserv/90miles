class_name LightningWatch
extends Node
## los-rayos (weather-daynight "A strike that falls close is said once"): the first bolt that falls
## within the tuning's reach of this peer's own player on an island makes that player say the line
## that teaches the counter, once on that island: in a bubble only this peer sees, or on the notice
## row when the player cannot speak. la-ola-manda: at sea the counter is for a bolt on the mast; one that falls in the
## water near the raft gets a word of its own, once a crossing. It follows the keeper of the island this peer stands on by name
## (LightningKeeper.of), or of the crossing it rides (SeaLightning.ridden), so a new one starts it over; it writes nothing to the run, and is the same
## on the host, a client and a solo player.

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var tuning: LightningTuning = LightningTuning.standard()
## How many times the line was said, and the line said last ("" before the first), for tests.
var said: int = 0
var last_line: String = ""

var _keeper: LightningKeeper = null
var _keeper_id: int = 0
var _said_here: bool = false
# la-ola-manda: whether a bolt in the water has been spoken of on this crossing.
var _said_water: bool = false


func _init() -> void:
	name = "LightningWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s island from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_keeper = null
	_keeper_id = 0
	_said_here = false
	_said_water = false


## Finds the island's keeper: a new island's (or none) starts the line over.
func step() -> void:
	if not is_instance_valid(session):
		return
	# el-rayo-en-el-palo: at sea, the lightning of the crossing this peer rides.
	var keeper: LightningKeeper = SeaLightning.ridden(session, local_peer)
	if keeper == null:
		keeper = LightningKeeper.of(session)
	var id: int = keeper.get_instance_id() if keeper != null else 0
	if id == _keeper_id:
		return
	if _keeper_id != 0 and is_instance_valid(_keeper) and _keeper.fell.is_connected(_on_fell):
		_keeper.fell.disconnect(_on_fell)
	_keeper = keeper
	_keeper_id = id
	_said_here = false
	_said_water = false
	if keeper != null:
		keeper.fell.connect(_on_fell)


func _on_fell(point: Vector2, _strike: int) -> void:
	if _said_here or not is_instance_valid(session):
		return
	var player: PlayerBody = session.body(local_peer)
	# la-tropa-entera: the dead have no body to throw down.
	if player == null or player.meters.dead or player.position.distance_to(point) > tuning.near_line_tiles * LightningKeeper.TILE:
		return
	if _keeper is SeaLightning and not (_keeper as SeaLightning).is_aboard(local_peer):
		return
	# la-ola-manda: at sea a bolt strikes only by the mast. One in the water is a sight: nobody has to get down, and
	# the lesson is still to be said if the mast is hit.
	var in_water: bool = _keeper is SeaLightning and not (_keeper as SeaLightning).is_mast(point)
	if in_water and _said_water:
		return
	_said_water = true
	_said_here = not in_water
	said += 1
	var line: String = tuning.water_line(CoopSession.locale_of(session)) if in_water else tuning.near_line(CoopSession.locale_of(session))
	if ConditionCheck.can_speak(player):
		line = OtrosOjos.say(session, &"rayo_al_agua" if in_water else &"rayo", line, CoopSession.locale_of(session))
		last_line = line
		session.show_bubble(player, line, null, tuning.line_s)
	elif is_instance_valid(notice):
		last_line = line
		notice.show_line(line, tuning.line_s)
