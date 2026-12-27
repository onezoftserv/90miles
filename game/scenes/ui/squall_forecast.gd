class_name SquallForecast
extends Node
## squall-pressure "The forecast": how this peer learns a squall is on its way before the horizon
## line shows. When the sky's forecast flag goes up, this peer's own player says one of the
## tuning's lines in a bubble only this peer sees (or, with no standing player of its own, the
## notice row shows the short hint), and a far rumble plays once. While the forecast lasts and
## no squall falls, `hint()` gives the weather window its short line, shown when no countdown
## holds that window (RunHud.refresh_weather). It reads the sky this peer
## already holds and writes nothing to the run, so it is the same on the host, a client and a
## solo player, and never changes the simulation.
## un-texto-a-la-vez: the rumble is heard at once; the words wait for a talk or another bubble to end, and go
## unsaid if the squall is here by then. a-su-hora: and for a sleeper to open their eyes.
## la-hija-del-diablo: once a run, when the squall's first drops fall on them with the noon sun still out,
## the player says so: it rains, and the sun burns as before until the squall itself is here.

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var tuning: SquallPressureTuning = preload("res://resources/squall_pressure.tres")
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## a-su-hora: whether this peer's screen is anything but clear now, as with a sleeper's eyes closed (RunHud answers): the
## words wait for it.
var covered: Callable = func() -> bool: return false
## The line said last ("" before the first), for tests and for never repeating it at once.
var last_line: String = ""

var _was_forecast: bool = false
# un-texto-a-la-vez: the forecast's words are still to be said.
var _untold: bool = false
var _said: int = 0
var _said_sunshower: bool = false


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
		_rumble()
		_untold = not screen_shown
	_was_forecast = now
	_untold = _untold and now
	if screen_shown or covered.call():
		return
	if _untold and not OwnVoice.must_wait(session, local_peer):
		_untold = false
		_announce()
	# lo-que-ya-no-es-suyo: nor over a talk, nor over what they are saying.
	if not _said_sunshower and _in_a_sunshower() and not OwnVoice.must_wait(session, local_peer):
		_say_sunshower()


## Which line comes next: from the run seed, the day and this player, and never the one before.
## lo-que-acaba-de-pasar: of those true now: with a norte blowing nobody says that the air is still.
func next_index() -> int:
	var sky: WorldSky = _sky()
	var holding: PackedInt32Array = tuning.holding(sky != null and sky.norte > 0)
	var count: int = holding.size()
	if count <= 0:
		return 0
	var run_seed: Variant = session.world_state.get("run_seed", 0) if is_instance_valid(session) else 0
	var day: int = sky.clock.day if sky != null else 1
	var index: int = posmod(hash([run_seed if run_seed is int else 0, day, local_peer]) + _said, count)
	if count > 1 and tuning.line(holding[index]) == last_line:
		index = posmod(index + 1, count)
	# con-otros-ojos: one this player never said, in this run or an earlier one, or the one said longest ago.
	var ids: Array[StringName] = _ids()
	var fit: Array[StringName] = []
	for at: int in holding:
		fit.append(ids[at])
	return holding[OtrosOjos.next_of(session, fit, index)]


# The ids the lines are remembered by.
func _ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for at: int in tuning.line_count():
		ids.append(StringName("propia_turbonada_%d" % (at + 1)))
	return ids


func _rumble() -> void:
	var out: Node = audio if audio != null else AudioManager
	if not tuning.forecast_sound_id.is_empty():
		out.call(&"play_sfx", tuning.forecast_sound_id, tuning.forecast_sound_db)


func _announce() -> void:
	var locale: String = CoopSession.locale_of(session)
	var player: PlayerBody = session.body(local_peer)
	if player != null and ConditionCheck.can_speak(player):
		var index: int = next_index()
		last_line = tuning.line(index)
		_said += 1
		OtrosOjos.keep(session, _ids()[index])
		session.say_in_turn(player, tuning.line(index, locale), tuning.line_s)
	elif is_instance_valid(notice):
		notice.show_line(tuning.hint(locale), tuning.line_s, HudNotice.Priority.ALERT)


# This peer's player stands at noon in the open, on land or on a deck, and the first drops are falling.
func _in_a_sunshower() -> bool:
	var sky: WorldSky = _sky()
	if sky == null or not sky.climate.midday or not sky.climate.direct_sun or not StormRamp.first_drops(sky.weather):
		return false
	# ni-los-cangrejos: a hurricane's first drops fall under a green sky, and what is wanted then is a roof.
	# la-ultima-lectura: and under a norte's grey sky there is no sun to speak of.
	if sky.weather.pending.id != tuning.weather_id or NorteTuning.standard().clouds(sky.norte):
		return false
	var player: PlayerBody = session.body(local_peer)
	if player == null or player.terrain == null or not ConditionCheck.can_speak(player):
		return false
	return not player.terrain.is_shaded(player.cell()) and not TerrainQuery.is_water(player.terrain.terrain_at(player.cell()))


func _say_sunshower() -> void:
	_said_sunshower = true
	var ids: Array[StringName] = []
	for at: int in tuning.sunshower_es.size():
		ids.append(StringName("propia_agua_con_sol_%d" % (at + 1)))
	var index: int = OtrosOjos.next_of(session, ids, 0)
	OtrosOjos.keep(session, ids[index])
	last_line = tuning.sunshower(index)
	session.say_in_turn(session.body(local_peer), tuning.sunshower(index, CoopSession.locale_of(session)), tuning.line_s)


func _sky() -> WorldSky:
	if is_instance_valid(session) and session.sky != null:
		return session.sky
	return null
