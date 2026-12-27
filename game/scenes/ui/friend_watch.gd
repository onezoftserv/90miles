class_name FriendWatch
extends Node
## amigo-sin-senal (coop-networking "A silent teammate is said"): the notice row says once when a
## teammate's signal goes, and once when it is back. Their row in the teammate list says "Sin señal"
## meanwhile (RunHud.state_word). A teammate given up as disconnected gets no line here: their row's
## "Sin conexión" says it. One whose phone took them out of the game (me-estan-llamando) is said to be on it, and
## to be back. Solo has no teammates. Reads only.
## quien-fue: one given up who takes their body back is said to be back as well, and one who is not back when the
## wait for them ends is said not to be: their body and their row go then.

const SILENT: StringName = &"friend_silent"
const BACK: StringName = &"friend_back"
const AWAY: StringName = &"friend_away"
const HOME: StringName = &"friend_home"
const WAIT_OVER: StringName = &"friend_wait_over"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null

var _text: HudText = HudText.load_default()
# The teammates now silent, or given up as gone, by peer.
var _silent: Dictionary[int, bool] = {}
# The teammates whose phone took them away, by peer.
var _away: Dictionary[int, bool] = {}


func _init() -> void:
	name = "FriendWatch"


func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_silent.clear()
	_away.clear()
	if session != null and not session.player_rebound.is_connected(_on_player_rebound):
		session.player_rebound.connect(_on_player_rebound)
		session.removal_recorded.connect(_on_removal_recorded)


# A crashed friend who comes back before the host gave their old connection up has a new peer id: the
# others still read that they are back, and not a second time that they are gone.
func _on_player_rebound(old_peer: int, new_peer: int, _body: PlayerBody) -> void:
	PeerBook.move(_silent, old_peer, new_peer)
	PeerBook.move(_away, old_peer, new_peer)


# quien-fue: the wait for a dropped friend is over. One who died meanwhile was told as a death.
func _on_removal_recorded(peer_id: int, friend: String) -> void:
	if peer_id == local_peer or not is_instance_valid(notice) or session.removed_causes().back() != DeathCause.REMOVED:
		return
	notice.show_line(_text.line(WAIT_OVER, CoopSession.locale_of(session)) % friend, HudNotice.AUTO_S, HudNotice.Priority.ALERT)


func _process(_delta: float) -> void:
	step()


## One frame of reading.
func step() -> void:
	if not is_instance_valid(session) or not is_instance_valid(notice):
		return
	var locale: String = CoopSession.locale_of(session)
	var present: Array[int] = session.peer_ids()
	for peer_id: int in _silent.keys():
		if not present.has(peer_id):
			_silent.erase(peer_id)
	for peer_id: int in _away.keys():
		if not present.has(peer_id):
			_away.erase(peer_id)
	for peer_id: int in present:
		if peer_id == local_peer:
			continue
		_tell(_away, peer_id, session.is_away(peer_id), AWAY, HOME, locale)
		if session.is_away(peer_id):
			_silent.erase(peer_id)
		elif session.is_dropped(peer_id):
			# quien-fue: nothing is said now; that their signal is back is, once they are.
			_silent[peer_id] = true
		else:
			_tell(_silent, peer_id, session.is_silent(peer_id), SILENT, BACK, locale)


# Says once that `peer_id` is `now` gone, in `told`'s sense, and once that they are back.
func _tell(told: Dictionary[int, bool], peer_id: int, now: bool, gone_id: StringName, back_id: StringName, locale: String) -> void:
	if now == told.has(peer_id):
		return
	var gone: String = _text.line(gone_id, locale) % session.player_name(peer_id)
	if now:
		told[peer_id] = true
		notice.show_line(gone, HudNotice.AUTO_S, HudNotice.Priority.ALERT)
	else:
		told.erase(peer_id)
		notice.drop_line(gone)
		notice.show_line(_text.line(back_id, locale) % session.player_name(peer_id), HudNotice.AUTO_S, HudNotice.Priority.NEWS)
