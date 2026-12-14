class_name MareaWatch
extends Node
## la-marea-roja: this peer's own player says once that the water smells of the red tide, when the
## run flag MareaRoja.FLAG turns on (the host sets it on a covered reef; it reaches every client),
## and (la-marea-viva) once before each king tide comes in on this peer's island (TideKeeper).
## In a bubble only this peer sees, or on the notice row when the player cannot speak. Drawing only:
## it writes nothing to the run.

const LINE_S: float = 5.0

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var text: HudText = HudText.load_default()
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _was_on: bool = false
var _viva_was: bool = false


func _init() -> void:
	name = "MareaWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session` as `peer_id`'s player from now on, writing on `row` when that player
## cannot speak.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_was_on = false
	step()


## One frame of reading: says the line on the frame the flag turns on.
func step() -> void:
	if not is_instance_valid(session) or session.run_record == null:
		return
	var on: bool = session.run_record.has_flag(MareaRoja.FLAG)
	if on and not _was_on:
		var player: PlayerBody = session.body(local_peer)
		if player == null:
			return
		_say(player, text.line(&"marea_roja_smell", CoopSession.locale_of(session)))
	_was_on = on
	# la-marea-viva: once before each king tide comes in, on this peer's island.
	var keeper := TideKeeper.of(session)
	var coming: bool = keeper != null and keeper.king_coming()
	if coming and not _viva_was:
		var body: PlayerBody = session.body(local_peer)
		if body != null:
			_say(body, text.line(&"marea_viva_coming", CoopSession.locale_of(session)))
	_viva_was = coming


func _say(player: PlayerBody, line: String) -> void:
	last_line = line
	if screen_shown or line.is_empty():
		return
	if ConditionCheck.can_speak(player):
		session.show_bubble(player, line, null, LINE_S)
	elif is_instance_valid(notice):
		notice.show_line(line, LINE_S, HudNotice.Priority.ALERT)
