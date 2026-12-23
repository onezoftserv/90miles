class_name HostWatch
extends Node
## vuelve-a-entrar (coop-networking "A silent host is said"): while the host has said nothing for
## PlayerNet.SILENCE_S, or nothing of this peer's gets there and its player stands still for it
## (donde-ibas), this peer's notice row says so, for as long as it lasts, and once that it is back.
## Never on the host nor solo, where there is no line to lose; nor while the host's phone is away, which has
## a window of its own (me-estan-llamando). Reads only.

## How long the standing line is given at a time; it is shown again as it runs out.
const STANDS_S: float = 1.0
const SILENT: StringName = &"host_silent"
const BACK: StringName = &"host_back"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var waiting: bool = false

var _text: HudText = HudText.load_default()


func _init() -> void:
	name = "HostWatch"


func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row


func _process(_delta: float) -> void:
	step()


## One frame of reading.
func step() -> void:
	if not is_instance_valid(session) or not is_instance_valid(notice):
		return
	var player: PlayerBody = session.body(local_peer)
	var waits: bool = player != null and player.net.is_cut_off() and not session.host_away
	var locale: String = CoopSession.locale_of(session)
	var line: String = _text.line(SILENT, locale)
	if waits and notice.shown_text() != line:
		notice.show_line(line, STANDS_S)
	elif waiting and not waits:
		notice.drop_line(line)
		notice.show_line(_text.line(BACK, locale), HudNotice.AUTO_S, HudNotice.Priority.NEWS)
	waiting = waits
