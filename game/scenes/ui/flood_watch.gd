class_name FloodWatch
extends Node
## las-noventa-millas "Telling the last tide": how this peer learns that the final bar is going under.
## When this peer's tide keeper takes a flood step, this peer's own player says the step's line in a
## bubble only this peer sees (or, with no standing player of its own, the notice row shows the step's
## hint), and a wave breaks once. `hint()` gives the weather window its text: how long the sand has left
## from the landing on ("Marea 6:00", la-marea-avisada), with the step that holds ("Sube la marea 3:00",
## "Queda el lomo 1:30"), and last "Se fue el banco". A step that comes while this peer's screen is
## covered is told after it, as the tide then stands. un-texto-a-la-vez: whoever the raft floated off with at the
## last step reads about it aboard, so they say that, and not that it is the raft or the water. It reads the keeper and writes nothing to the run,
## so it is the same on the host, a client and a solo player, and never changes the simulation.

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is said while a screen is over the run; the line waits for it to go.
var screen_shown: bool = false
## la-marea-avisada: whether this peer's screen is anything but clear now (RunHud answers).
var covered: Callable = func() -> bool: return false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _was_step: int = 0
# The step whose line is still to be said (0: none).
var _untold: int = 0
# por-encima-de-lo-dicho: this peer's player had left the island by the last look. The last step, which floats a
# loose raft off with them, is still theirs.
var _was_away: bool = false


func _init() -> void:
	name = "FloodWatch"


func _process(_delta: float) -> void:
	step(not covered.call())


## Follows `run_session`'s island from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak. A step already taken when it binds (a rejoin) is not said again.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_was_step = flood_step()
	_was_away = false
	_untold = 0


## The flood's step on this peer's island: 0 before the first, and on an island that does not flood.
func flood_step() -> int:
	var keeper: TideKeeper = _keeper()
	return keeper.bar_step if keeper != null and keeper.bar_floods else 0


## The weather window's text in `locale` on an island that floods, or "". lo-que-no-cupo: `short`, only "Marea" and the
## time: beside the friends' window there is no room for a step's own words.
func hint(locale: String = Habla.locale, short: bool = false) -> String:
	var keeper: TideKeeper = _keeper()
	if keeper == null or not keeper.bar_floods:
		return ""
	var left: float = keeper.bar_left_s()
	var word: String = "" if short and left >= 0.0 else keeper.flood_hint(keeper.bar_step, locale)
	return word if left < 0.0 or keeper.tuning == null else keeper.tuning.flood_window(word, left, locale)


## la-cuenta-no-se-tapa: whether the bar still has time left, which the hint counts.
func is_counting() -> bool:
	var keeper: TideKeeper = _keeper()
	return keeper != null and keeper.bar_floods and keeper.bar_left_s() >= 0.0


## One frame of reading: a new step breaks its wave at once and is told once, when the picture is `clear`
## and no screen is over the run; a fall (a new island) is quiet, and so is a step on a bar already left.
func step(clear: bool = true) -> void:
	var now: int = flood_step()
	if now > _was_step and not _was_away:
		_untold = now
		_break_wave()
	elif now < _was_step:
		_untold = 0
	_was_step = now
	# la-tropa-entera: for whoever died, where the friend they watch is.
	_was_away = is_instance_valid(session) and session.view_off_island(local_peer)
	if _untold > 0 and clear and not screen_shown:
		_untold = 0
		_announce(now)


func _break_wave() -> void:
	var keeper: TideKeeper = _keeper()
	if keeper == null or keeper.tuning == null or keeper.tuning.flood_sound_id.is_empty():
		return
	var out: Node = audio if audio != null else AudioManager
	out.call(&"play_sfx", keeper.tuning.flood_sound_id, keeper.tuning.flood_sound_db)


func _announce(now: int) -> void:
	var keeper: TideKeeper = _keeper()
	if keeper == null or keeper.tuning == null:
		return
	var tuning: TideTuning = keeper.tuning
	var locale: String = CoopSession.locale_of(session)
	var player: PlayerBody = session.body(local_peer)
	# la-boya: the keeper answers with the island's variant's own lines first (the buoy's swell).
	if player != null and ConditionCheck.can_speak(player):
		var afloat: bool = now >= tuning.flood_at.size() and session.off_island(local_peer) and not keeper.off_line(locale).is_empty()
		last_line = OtrosOjos.say(session, keeper.off_key() if afloat else keeper.flood_key(now), keeper.off_line(locale) if afloat else keeper.flood_line(now, locale), locale)
		session.say_in_turn(player, last_line, tuning.flood_line_s, true)
	elif is_instance_valid(notice):
		notice.show_line(keeper.flood_hint(now, locale), tuning.flood_line_s, HudNotice.Priority.ALERT)


func _keeper() -> TideKeeper:
	return TideKeeper.of(session) if is_instance_valid(session) else null
