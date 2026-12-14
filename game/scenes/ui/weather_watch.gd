class_name WeatherWatch
extends Node
## el-caloron: this peer's own player says once the start line of a weather that has one
## (WeatherData.start_line), on the frame that weather starts on the one sky. In a bubble only this
## peer sees, or on the notice row when the player cannot speak. Drawing only: it writes nothing to
## the run.

const LINE_S: float = 5.0

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _was: StringName = &""


func _init() -> void:
	name = "WeatherWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session` as `peer_id`'s player from now on, writing on `row` when that player
## cannot speak. The weather already falling says nothing.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_was = _current_id()
	step()


## One frame of reading: says the line on the frame a weather with one starts.
func step() -> void:
	if not is_instance_valid(session):
		return
	var now: StringName = _current_id()
	if now == _was:
		return
	_was = now
	var weather := WeatherManager.sky.weather.current if WeatherManager.sky != null else null
	if weather == null or weather.start_line.is_empty():
		return
	var player: PlayerBody = session.body(local_peer)
	if player != null:
		var locale: String = CoopSession.locale_of(session)
		_say(player, weather.start_line[1] if locale == "en" and weather.start_line.size() > 1 else weather.start_line[0])


func _current_id() -> StringName:
	if WeatherManager.sky == null or WeatherManager.sky.weather == null or WeatherManager.sky.weather.current == null:
		return &""
	return WeatherManager.sky.weather.current.id


func _say(player: PlayerBody, line: String) -> void:
	last_line = line
	if screen_shown or line.is_empty():
		return
	if ConditionCheck.can_speak(player):
		session.show_bubble(player, line, null, LINE_S)
	elif is_instance_valid(notice):
		notice.show_line(line, LINE_S, HudNotice.Priority.ALERT)
