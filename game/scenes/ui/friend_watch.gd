class_name FriendWatch
extends Node
## amigo-sin-senal (coop-networking "A silent teammate is said"): the notice row says once when a
## teammate's signal goes, and once when it is back. Their row in the teammate list says "Sin señal"
## meanwhile (RunHud.state_word). A teammate given up as disconnected gets no line here: their row's
## "Desconectado" says it. Solo has no teammates. Reads only.

const SILENT: StringName = &"friend_silent"
const BACK: StringName = &"friend_back"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null

var _text: HudText = HudText.load_default()
# The teammates now silent, by peer.
var _silent: Dictionary[int, bool] = {}


func _init() -> void:
	name = "FriendWatch"


func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_silent.clear()
	if session != null and not session.player_rebound.is_connected(_on_player_rebound):
		session.player_rebound.connect(_on_player_rebound)


# A crashed friend who comes back before the host gave their old connection up has a new peer id: the
# others still read that they are back, and not a second time that they are gone.
func _on_player_rebound(old_peer: int, new_peer: int, _body: PlayerBody) -> void:
	PeerBook.move(_silent, old_peer, new_peer)


func _process(_delta: float) -> void:
	step()


## One frame of reading.
func step() -> void:
	if not is_instance_valid(session) or not is_instance_valid(notice):
		return
	var locale: String = CoopSession.locale_of(session)
	var present: Array[int] = session.peer_ids()
	for peer_id: int in _silent.keys():
		if not present.has(peer_id) or session.is_dropped(peer_id):
			_silent.erase(peer_id)
	for peer_id: int in present:
		if peer_id == local_peer or session.is_silent(peer_id) == _silent.has(peer_id):
			continue
		var gone: String = _text.line(SILENT, locale) % session.player_name(peer_id)
		if _silent.has(peer_id):
			_silent.erase(peer_id)
			notice.drop_line(gone)
			notice.show_line(_text.line(BACK, locale) % session.player_name(peer_id), HudNotice.AUTO_S, HudNotice.Priority.NEWS)
		else:
			_silent[peer_id] = true
			notice.show_line(gone, HudNotice.AUTO_S, HudNotice.Priority.ALERT)
