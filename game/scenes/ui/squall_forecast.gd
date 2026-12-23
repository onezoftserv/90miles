class_name SquallForecast
extends Node
## squall-pressure "The forecast": how this peer learns a squall is on its way before the horizon
## line shows. When the sky's forecast flag goes up, this peer's own player says one of the
## tuning's lines in a bubble only this peer sees (or, with no standing player of its own, the
## notice row shows the short hint), and a far rumble plays once. While the forecast lasts and
## no squall falls, `hint()` gives the weather window its short line. It reads the sky this peer
## already holds and writes nothing to the run, so it is the same on the host, a client and a
## solo player, and never changes the simulation.

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var tuning: SquallPressureTuning = preload("res://resources/squall_pressure.tres")
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests and for never repeating it at once.
var last_line: String = ""

var _was_forecast: bool = false
var _said: int = 0


func _init() -> void:
	name = "SquallForecast"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s sky from now on as `peer_id`'s player, writing on `row` when that
## player cannot speak.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	step()


## True while a squall is felt coming and has not started.
func is_forecast() -> bool:
	var sky: WorldSky = _sky()
	return sky != null and sky.weather.forecast


## The weather window's line in `locale` while the forecast lasts, or "".
func hint(locale: String = Habla.locale) -> String:
	return tuning.hint(locale) if is_forecast() else ""


## One frame of reading.
func step() -> void:
	var now: bool = is_forecast()
	if now and not _was_forecast:
		_announce()
	_was_forecast = now


## Which line comes next: from the run seed, the day and this player, and never the one before.
func next_index() -> int:
	var count: int = tuning.line_count()
	if count <= 0:
		return 0
	var sky: WorldSky = _sky()
	var run_seed: Variant = session.world_state.get("run_seed", 0) if is_instance_valid(session) else 0
	var day: int = sky.clock.day if sky != null else 1
	var index: int = posmod(hash([run_seed if run_seed is int else 0, day, local_peer]) + _said, count)
	if count > 1 and tuning.line(index) == last_line:
		index = posmod(index + 1, count)
	# con-otros-ojos: one this player never said, in this run or an earlier one, or the one said longest ago.
	return OtrosOjos.next_of(session, _ids(), index)


# The ids the lines are remembered by.
func _ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for at: int in tuning.line_count():
		ids.append(StringName("propia_turbonada_%d" % (at + 1)))
	return ids


func _announce() -> void:
	if not is_instance_valid(session):
		return
	var out: Node = audio if audio != null else AudioManager
	if not tuning.forecast_sound_id.is_empty():
		out.call(&"play_sfx", tuning.forecast_sound_id, tuning.forecast_sound_db)
	if screen_shown:
		return
	var locale: String = CoopSession.locale_of(session)
	var player: PlayerBody = session.body(local_peer)
	if player != null and ConditionCheck.can_speak(player):
		var index: int = next_index()
		last_line = tuning.line(index)
		_said += 1
		OtrosOjos.keep(session, _ids()[index])
		session.show_bubble(player, tuning.line(index, locale), null, tuning.line_s)
	elif is_instance_valid(notice):
		notice.show_line(tuning.hint(locale), tuning.line_s, HudNotice.Priority.ALERT)


func _sky() -> WorldSky:
	if is_instance_valid(session) and session.sky != null:
		return session.sky
	return null
