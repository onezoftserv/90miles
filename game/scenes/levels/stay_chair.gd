class_name StayChair
extends Interactable
## los-que-se-quedan (island-generation "The chair on the family's porch", coop-networking "Staying is
## everyone's word"): the empty chair beside a POI that names a stay (PoiData.stay, a StayData: the storm
## key's family's house). Once the run holds the flags its data asks for, a player who holds interact on it
## says they stay to live there; when every living player of the run has said so and is still near it, the
## run ends there (IslandTravel.end_stayed): no landing and no loss.
## The host decides everything. One who walks away, goes down, is caught, dies or drops takes the word
## back, so nobody is ever kept by the others: a downed or dropped player holds the party until they are up
## again or gone. PoiFittings stands it on every peer under the same name; each peer hears whose word was
## given or taken back. One player offline: their own hold is the whole party's, and nothing is sent.

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Stay_"
const PROMPT: StringName = &"stay_here"
const HOST_ID: int = CoopSession.HOST_ID
const SAID: StringName = &"stay_said"
const SAID_OTHER: StringName = &"stay_said_other"
## de-a-dos: for whoever reads it as the last one who has not said it, as a friend is in a party of two.
const SAID_LAST: StringName = &"stay_said_last"
const TAKEN_BACK: StringName = &"stay_taken_back"
## quien-fue: for the others, whatever took the word back.
const TAKEN_BACK_OTHER: StringName = &"stay_taken_back_other"
const ART: Texture2D = preload("res://assets/art/endings/silla.png")
const ART_FOOT_PX: float = 6.0

var words: HudText = HudText.load_default()
var poi: PoiData = null
var stay: StayData = null
## Who has said they stay, by peer id: the host's, which every client hears.
var said: Dictionary[int, bool] = {}
## The run ended here.
var ended: bool = false

var _session: CoopSession = null


## Every peer: follows `data`'s stay in `session`. Call once, with this node in the session.
func setup(session: CoopSession, data: PoiData) -> void:
	_session = session
	poi = data
	stay = data.stay if data != null else null
	hold_time_s = stay.hold_s if stay != null else 1.0
	prompt_id = PROMPT
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


## The cell the chair of `of_stay` stands on for a POI at `anchor` in `built`: the first of its offsets
## on dry open ground, else the first that is not water, else the anchor. The same on every peer.
static func cell_for(of_stay: StayData, built: IslandLayout, anchor: Vector2i) -> Vector2i:
	for offset: Vector2i in of_stay.cell_offsets:
		if built.is_open_ground(anchor + offset):
			return anchor + offset
	for offset: Vector2i in of_stay.cell_offsets:
		if IslandLayout.OPEN_GROUND.has(built.terrain.terrain_at(anchor + offset)):
			return anchor + offset
	return anchor


## Whether the run holds every flag the chair waits for.
func is_open() -> bool:
	if stay == null or _session == null or ended:
		return false
	for flag: StringName in stay.needs_flags:
		if not _session.run_record.has_flag(flag):
			return false
	return true


## Offered to a player who could say it now and has not yet.
func usable_by(by: Node) -> bool:
	var player := by as PlayerBody
	return player != null and is_open() and _may_say(player) and not said.has(_session.peer_of(player))


## Whether `player`'s word holds: alive, on their feet, free and on the island.
static func _may_say(player: PlayerBody) -> bool:
	if player == null or player.meters.dead or player.meters.downed or player.meters.last_stand:
		return false
	return not player.captive and not player.taken and not player.left_island


func _physics_process(_delta: float) -> void:
	step()


## Host: words are taken back by whoever cannot keep them, and the run ends once every living player's
## holds.
func step() -> void:
	if ended or said.is_empty() or _session == null or not multiplayer.is_server():
		return
	for peer: int in said.keys():
		if not _keeps_word(peer):
			said.erase(peer)
			_tell(peer, false)
	if everyone_stays():
		_end()


# Host: `peer`'s player can still say it, is connected, and is near the chair.
func _keeps_word(peer: int) -> bool:
	var player := _session.body(peer)
	if not _may_say(player) or _session.is_dropped(peer):
		return false
	return player.global_position.distance_to(global_position) <= stay.within_tiles * IslandLayout.TILE


## Host: whether every living player of the run has said they stay (at least one).
func everyone_stays() -> bool:
	return not said.is_empty() and missing() == 0


## How many living players have not said it.
func missing() -> int:
	var count: int = 0
	for peer: int in _session.peer_ids():
		var player := _session.body(peer)
		if player != null and not player.meters.dead and not said.has(peer):
			count += 1
	return count


# Host: a player's hold is done: their word is given.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or _session == null or not multiplayer.is_server() or not usable_by(player):
		return
	var peer: int = _session.peer_of(player)
	said[peer] = true
	if everyone_stays():
		_end()
	else:
		_tell(peer, true)


# Host: every peer hears `peer`'s word given or taken back.
func _tell(peer: int, stays: bool) -> void:
	var body := _session.body(peer)
	var died: bool = body != null and body.meters.dead
	_say(peer, stays, missing(), died)
	for other: int in CoopSession.run_peers(self):
		receive_word.rpc_id(other, peer, stays, missing(), died)


## Clients, from the host: `peer`'s word was given (`stays`) or taken back; `left` have not said it. quien-fue:
## `died` says that a death took it back, which this peer's copy of that body may not know yet.
@rpc("authority", "call_remote", "reliable")
func receive_word(peer: int, stays: bool, left: int, died: bool = false) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	if stays:
		said[peer] = true
	else:
		said.erase(peer)
	_say(peer, stays, clampi(left, 0, _session.peer_ids().size() if _session != null else 0), died)


## The line this peer reads (Spanish, English): its own word waits for the others, a teammate's names
## them (and says so when only this peer's is missing), and so does a teammate's word taken back. Whatever took it
## back (they walked off, fell, or the guard has them) the words hold, but for a death (`died`), told as a death.
func line_for(peer: int, stays: bool, left: int, died: bool = false) -> Array[String]:
	var own: bool = peer == multiplayer.get_unique_id()
	if not stays and died:
		return ["", ""]
	if not stays and own:
		return [words.line(TAKEN_BACK, "es"), words.line(TAKEN_BACK, "en")]
	if own:
		return [words.line(SAID, "es") % left, words.line(SAID, "en") % left]
	var who: String = _session.player_name(peer)
	if not stays:
		return [words.line(TAKEN_BACK_OTHER, "es") % who, words.line(TAKEN_BACK_OTHER, "en") % who]
	var line: StringName = SAID_LAST if left == 1 and _may_say(_session.body(multiplayer.get_unique_id())) and not said.has(multiplayer.get_unique_id()) else SAID_OTHER
	return [words.line(line, "es") % who, words.line(line, "en") % who]


func _say(peer: int, stays: bool, left: int, died: bool = false) -> void:
	if _session == null:
		return
	var line: Array[String] = line_for(peer, stays, left, died)
	if not line[0].is_empty():
		NoteLabel.show_read(_session, line[1] if CoopSession.locale_of(_session).begins_with("en") else line[0])


# Host: the whole party stays: every peer ends the run here.
func _end() -> void:
	for other: int in CoopSession.run_peers(self):
		receive_end.rpc_id(other)
	_end_here()


## Clients, from the host: the whole party stays; the run ends here.
@rpc("authority", "call_remote", "reliable")
func receive_end() -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		_end_here()


func _end_here() -> void:
	ended = true
	var travel := IslandTravel.of(_session)
	if travel != null:
		travel.end_stayed()


func _draw() -> void:
	var size: Vector2 = ART.get_size()
	draw_texture(ART, Vector2(-floorf(size.x * 0.5), ART_FOOT_PX - size.y))
