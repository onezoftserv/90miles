class_name FloodWatch
extends Node
## las-noventa-millas "Telling the last tide": how this peer learns that the final bar is going under.
## When this peer's tide keeper takes a flood step, this peer's own player says the step's line in a
## bubble only this peer sees (or, with no standing player of its own, the notice row shows the step's
## hint), and a wave breaks once. While a step holds, `hint()` gives the weather window its text ("Sube
## la marea", "Queda el lomo", "Se fue el banco"). It reads the keeper and writes nothing to the run,
## so it is the same on the host, a client and a solo player, and never changes the simulation.

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Where the cue goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _was_step: int = 0


func _init() -> void:
	name = "FloodWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s island from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak. A step already taken when it binds (a rejoin) is not said again.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_was_step = flood_step()


## The flood's step on this peer's island: 0 before the first, and on an island that does not flood.
func flood_step() -> int:
	var keeper: TideKeeper = _keeper()
	return keeper.bar_step if keeper != null and keeper.bar_floods else 0


## The weather window's text in `locale` while a step holds, or "".
func hint(locale: String = Habla.locale) -> String:
	var keeper: TideKeeper = _keeper()
	if keeper == null or not keeper.bar_floods:
		return ""
	return keeper.flood_hint(keeper.bar_step, locale)


## One frame of reading: a new step is told once; a fall (a new island) is quiet.
func step() -> void:
	var now: int = flood_step()
	if now > _was_step:
		_announce(now)
	_was_step = now


func _announce(now: int) -> void:
	var keeper: TideKeeper = _keeper()
	if keeper == null or keeper.tuning == null:
		return
	var tuning: TideTuning = keeper.tuning
	var out: Node = audio if audio != null else AudioManager
	if not tuning.flood_sound_id.is_empty():
		out.call(&"play_sfx", tuning.flood_sound_id, tuning.flood_sound_db)
	if screen_shown:
		return
	var locale: String = CoopSession.locale_of(session)
	var player: PlayerBody = session.body(local_peer)
	# la-boya: the keeper answers with the island's variant's own lines first (the buoy's swell).
	if player != null and ConditionCheck.can_speak(player):
		last_line = keeper.flood_line(now, locale)
		session.show_bubble(player, last_line, null, tuning.flood_line_s)
	elif is_instance_valid(notice):
		notice.show_line(keeper.flood_hint(now, locale), tuning.flood_line_s)


func _keeper() -> TideKeeper:
	return TideKeeper.of(session) if is_instance_valid(session) else null
