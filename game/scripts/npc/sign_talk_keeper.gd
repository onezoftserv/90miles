class_name SignTalkKeeper
extends NpcRole
## pies-secos (npcs-dialogue "Talk about a sign that was read", coop-networking "A sign's exchange on
## every peer"): a POI may name who talks about its sign (`PoiData.sign_talk_npcs`: the piling's board,
## Tomás and then Ramón).
## - Host: remembers who read the sign on this island. Once a reader is within earshot of the first
##   named NPC with a living body here (standing, or walking with the party), it tells every peer to
##   play their exchange (`play`), once a run for each POI.
## - Every peer: shows the lines of that NPC's state `call_sign_<poi id>` in turn, the NPC's as a call
##   over them, the player's as a bubble over the reader, each after the one before has had its time.
##   They wait while this peer's HUD shows a screen, a note or a panel, and go when a speaker does.
## Words only: nothing in the run changes. Works the same with exactly one player offline.

## This peer: a line of an exchange was shown, over the NPC or over `peer`'s player (0: the NPC).
signal line_spoken(line_id: StringName, peer: int)

## The dialogue state that holds the exchange about POI `%s`'s sign.
const STATE: String = "call_sign_%s"
const PLAYER_SPEAKER: StringName = &"player"
const POIS: StringName = &"pois"
## The reader and the NPC talk within this many tiles.
const EARSHOT_TILES: float = 8.0

## This peer: the ids of the lines shown, in order (tests read them).
var said: Array[StringName] = []
# Host: POI id -> the players who read its sign on this island, in order.
var _readers: Dictionary[StringName, Array] = {}
# Host: the POIs whose exchange has been told this run.
var _told: Dictionary[StringName, bool] = {}
# This peer: the lines still to show, who says them, and the seconds before the next.
var _lines: Array[DialogueLineData] = []
var _npc_id: StringName = &""
var _reader_peer: int = 0
var _wait_s: float = 0.0
var _hud: RunHud = null


func node_name() -> StringName:
	return &"SignTalk"


func open(hud: RunHud) -> void:
	_hud = hud


## The island is loaded: what was read or was being said on the last one is over, and this island's
## signs with someone to talk about them are heard.
func island_ready() -> void:
	_readers.clear()
	_lines.clear()
	for node: Node in session().get_children():
		var sign_node := node as IslandSign
		if sign_node == null or sign_node.is_queued_for_deletion() or _speakers_of(sign_node.poi_id).is_empty():
			continue
		var heard: Callable = _on_sign_read.bind(sign_node.poi_id)
		if not sign_node.was_read.is_connected(heard):
			sign_node.was_read.connect(heard)


func _physics_process(_delta: float) -> void:
	if not _readers.is_empty() and is_host():
		_start_due()


func _process(delta: float) -> void:
	step(delta)


## The lines NPC `npc` says about POI `poi_id`'s sign, the player's among them; none when its dialogue
## has no such state.
static func lines_of(npc: NpcData, poi_id: StringName, catalog: ContentCatalog) -> Array[DialogueLineData]:
	var none: Array[DialogueLineData] = []
	if npc == null or npc.dialogue_id.is_empty() or not catalog.has_entry(&"dialogue", npc.dialogue_id):
		return none
	var dialogue := catalog.get_entry(&"dialogue", npc.dialogue_id) as DialogueData
	if dialogue == null:
		return none
	for state: DialogueStateData in dialogue.states:
		if state != null and state.state == StringName(STATE % poi_id):
			return state.lines
	return none


# --- when it starts (host) -------------------------------------------------------------------------

func _on_sign_read(reader: PlayerBody, poi_id: StringName) -> void:
	if not is_host() or _told.has(poi_id):
		return
	var readers: Array = _readers.get_or_add(poi_id, [])
	if not readers.has(reader):
		readers.append(reader)


# Starts each exchange whose reader is within earshot of whoever talks about that sign.
func _start_due() -> void:
	for poi_id: StringName in _readers.keys():
		var npc_id: StringName = _speaker(poi_id)
		if npc_id.is_empty():
			continue
		var speaker: Node2D = _body_of(npc_id)
		for reader: Variant in _readers[poi_id]:
			# Untyped until checked: a reader who dropped is a freed body.
			if not is_instance_valid(reader) or not _hears(reader as PlayerBody, speaker):
				continue
			_told[poi_id] = true
			_readers.erase(poi_id)
			play.rpc(String(poi_id), String(npc_id), session().peer_of(reader as PlayerBody))
			break


## Whether `reader` can talk with `speaker` now: alive, standing, free, on the island and in earshot.
static func _hears(reader: PlayerBody, speaker: Node2D) -> bool:
	if speaker == null or not can_act(reader) or not ConditionCheck.can_speak(reader) or reader.captive or reader.taken:
		return false
	return reader.global_position.distance_to(speaker.global_position) <= EARSHOT_TILES * PlayerBody.TILE_SIZE


# The first NPC named for `poi_id`'s sign with a living body on this island, or "".
func _speaker(poi_id: StringName) -> StringName:
	for npc_id: StringName in _speakers_of(poi_id):
		if _body_of(npc_id) != null:
			return npc_id
	return &""


func _speakers_of(poi_id: StringName) -> Array[StringName]:
	if poi_id.is_empty() or not GameState.content.has_entry(POIS, poi_id):
		return [] as Array[StringName]
	return (GameState.content.get_entry(POIS, poi_id) as PoiData).sign_talk_npcs


# This peer's body of NPC `npc_id`: walking with the party (alive), or standing on the island; or null.
func _body_of(npc_id: StringName) -> Node2D:
	var companion: CompanionBody = keeper.companions.body_of(npc_id)
	if companion != null:
		return companion if companion.alive else null
	return keeper.body_of(npc_id)


# --- how it is shown (every peer) ------------------------------------------------------------------

## Every peer, from the host: NPC `npc_id` and the player of `peer` talk about POI `poi_id`'s sign.
@rpc("authority", "call_local", "reliable")
func play(poi_id: String, npc_id: String, peer: int) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or not _speakers_of(StringName(poi_id)).has(id):
		return
	_lines = lines_of(GameState.content.get_entry(NpcKeeper.CONTENT_TYPE, id) as NpcData, StringName(poi_id), GameState.content).duplicate()
	_npc_id = id
	_reader_peer = peer
	_wait_s = 0.0


## `delta` seconds of the exchange on this peer: shows the next line once the last has had its time.
func step(delta: float) -> void:
	if _lines.is_empty() or not is_instance_valid(session()) or not session().is_inside_tree():
		return
	var speaker: Node2D = _body_of(_npc_id)
	var reader: PlayerBody = session().body(_reader_peer)
	if speaker == null or not can_act(reader) or session().off_island(session().multiplayer.get_unique_id()):
		_lines.clear()
		return
	if _held():
		return
	_wait_s -= delta
	if _wait_s > 0.0:
		return
	var line: DialogueLineData = _lines[0]
	var text: String = line.text_in(CoopSession.locale_of(session()), false, reader.is_woman())
	var by_player: bool = line.speaker_id == PLAYER_SPEAKER
	if by_player:
		# Another line over the reader (a meter's, the tide's) has its time first.
		if reader.has_node(NodePath(CoopSession.BUBBLE_NAME)):
			return
		session().show_bubble(reader, text)
		_wait_s = maxf(SpeechBubble.SHOW_S, SpeechBubble.READ_BASE_S + SpeechBubble.READ_S_PER_GLYPH * text.length())
	else:
		session().call_shown.emit(speaker, text)
		_wait_s = CallWindows.show_s(text)
	_lines.remove_at(0)
	said.append(line.id)
	line_spoken.emit(line.id, _reader_peer if by_player else 0)


# This peer's HUD shows something over the run: a menu, the board's own note, a talk.
func _held() -> bool:
	return is_instance_valid(_hud) and (_hud.screen_shown or _hud.list_open)
