class_name NorteWatch
extends Node
## el-norte "Telling the norte": how this peer learns that the island's sea is building. When the
## norte level on the sky this peer holds (the host writes it, the sky's state carries it) rises,
## this peer's own player says the new level's line in a bubble only this peer sees (or, with no
## standing player of its own, the notice row shows the level's hint), and a far rumble plays once.
## While a level holds, `hint()` gives the weather window its text ("Mar picado", "Norte nublado",
## "Norte duro"). It reads the sky and writes nothing to the run, so it is the same on the host, a
## client and a solo player, and never changes the simulation.
## las-noventa-millas: on a flooding island (the final bar) it says nothing and gives no hint: the last
## tide speaks there (FloodWatch), and two voices about the sea at once is one too many.
## un-texto-a-la-vez: the rumble is heard at once; the words wait for a talk or another bubble to end, and the level
## that takes the sun waits for the rain to stop too (nobody misses the still in a downpour) and has words of its own by
## night. A level that rises meanwhile speaks in its place.
## a-su-hora: they wait for a sleeper to open their eyes as well, and so does the level before the clouds for the rain:
## nobody sees them on their way from under them.

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var tuning: NorteTuning = NorteTuning.standard()
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## a-su-hora: whether this peer's screen is anything but clear now, as with a sleeper's eyes closed (RunHud answers): the
## words wait for it.
var covered: Callable = func() -> bool: return false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _was_level: int = 0
# un-texto-a-la-vez: the level still to be said, 0 with none.
var _untold: int = 0


func _init() -> void:
	name = "NorteWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s sky from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak. A level already up when it binds (a rejoin) is not said again.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_was_level = level()
	_untold = 0


## The island's norte level as this peer's sky has it (0 calm, or with no sky).
func level() -> int:
	var sky: WorldSky = _sky()
	return sky.norte if sky != null else 0


## The weather window's text in `locale` while a level holds, or "".
func hint(locale: String = Habla.locale) -> String:
	return "" if floods() else tuning.hint(level(), locale)


## One frame of reading: a rise is told once; a fall (a new island) is quiet.
func step() -> void:
	var now: int = level()
	if now > _was_level and not floods() and is_instance_valid(session):
		_rumble()
		_untold = 0 if screen_shown else now
	elif now < _was_level:
		_untold = 0
	_was_level = now
	# a-su-hora: what waited is about staying or going, and they went.
	if is_instance_valid(session) and session.off_island(local_peer):
		_untold = 0
	if _untold == 0 or screen_shown or covered.call() or not is_instance_valid(session) or OwnVoice.must_wait(session, local_peer):
		return
	if _untold <= tuning.cloud_from_level and _raining():
		return
	var told: int = _untold
	_untold = 0
	_announce(told)


## las-noventa-millas: whether this peer's island floods (the final bar).
func floods() -> bool:
	var keeper := TideKeeper.of(session) if is_instance_valid(session) else null
	return keeper != null and keeper.bar_floods


func _rumble() -> void:
	var out: Node = audio if audio != null else AudioManager
	if not tuning.sound_id.is_empty():
		out.call(&"play_sfx", tuning.sound_id, tuning.sound_db)


func _raining() -> bool:
	var sky: WorldSky = _sky()
	return sky != null and sky.weather.current != null and sky.weather.current.rain


func _announce(now: int) -> void:
	var locale: String = CoopSession.locale_of(session)
	var player: PlayerBody = session.body(local_peer)
	if player != null and ConditionCheck.can_speak(player):
		var dark: bool = tuning.closes_at_night(now, session.climate != null and session.climate.phase == DataEnums.DayPhase.NIGHT)
		var key := StringName(("norte_%d_noche" if dark else "norte_%d") % now)
		last_line = OtrosOjos.say(session, key, tuning.night_line(locale) if dark else tuning.line(now, locale), locale)
		session.say_in_turn(player, last_line, tuning.line_s)
	elif is_instance_valid(notice):
		notice.show_line(tuning.hint(now, locale), tuning.line_s)


func _sky() -> WorldSky:
	if is_instance_valid(session) and session.sky != null:
		return session.sky
	return null
