class_name Lectura
extends Node
## el-diario-y-el-sobre (npcs-dialogue "Found texts"): reading a found text. A child named "Lectura"
## of the run's IslandTravel on every peer, so it outlives an island and the host's one message finds
## it at the same path (BotellaKeeper's way).
## Host: a player's read of a found text (a TextData's READ use: ItemUser emits the session's
## `text_read`, which this node listens to, so no inventory script names a run node) picks the pages
## the text shows (`pages_for`), gives the reader the text's Ánimo and its read effects the first
## time they read it this run, and tells the reader's peer which pages (`receive_pages`; the host's
## own player at once). Reading spends nothing and may be repeated.
## Every peer: the pages open one at a time in this peer's sign-note card, on an unseen paper that
## follows the reader, each after the one before is put away with interact. Pause, going down, leaving
## the island or a screen ends the reading. Nobody but the reader sees the pages.
## letra-fresca: the pages this peer's player was shown go with the lines they heard (RecuerdosKeeper, the
## profile's `heard_lines`) as `<text>_<page>`, so a text read a page at a time goes on where the runs before
## left it, for each reader on their own.
## Solo is the same with nothing sent.

## Every peer: this peer's player was given pages of `item_id` to read (tests read it).
signal pages_received(item_id: StringName, entry_ids: PackedStringArray)

const NODE_NAME: StringName = &"Lectura"
const HOST_ID: int = CoopSession.HOST_ID
## The Ánimo's cause (SurvivalMeters.add).
const MORALE_CAUSE: StringName = &"lectura"
## A sanity bound on the pages one message may carry.
const MAX_PAGES: int = 16
const PAPER_NAME: StringName = &"ReadingPaper"
const PAUSE_ACTION: StringName = &"pause"

var travel: IslandTravel
var session: CoopSession
## This peer's sign-note card; found on the run's HUD when not set (tests set it).
var sign_note: SignNote = null
## Host: the messages it sent (tests read it).
var sent_count: int = 0
## Host: peer id -> {text id -> Array of the entry ids that peer's player has read}. A text id present
## means the player has read that text this run, so its Ánimo is spent.
var read_by: Dictionary[int, Dictionary] = {}

# Host: peer id -> {text id -> reads so far}, the random page's dice.
var _reads: Dictionary[int, Dictionary] = {}
# This peer's pages still to open, in order, already in this peer's language.
var _queue: Array[String] = []
var _paper: IslandSign = null


## Makes the reading of `to`'s run.
static func attach(to: IslandTravel) -> Lectura:
	var lectura := Lectura.new()
	lectura.name = NODE_NAME
	lectura.travel = to
	lectura.session = to.session
	to.add_child(lectura)
	to.session.text_read.connect(lectura._on_text_read)
	to.session.player_rebound.connect(lectura._on_player_rebound)
	return lectura


## The reading of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> Lectura:
	var lectura_travel := IslandTravel.of(of_session) if of_session != null else null
	if lectura_travel == null:
		return null
	return lectura_travel.get_node_or_null(NodePath(NODE_NAME)) as Lectura


## The pages of `text` whose conditions hold for `reader` (all of them with no reader), in order.
static func eligible(text: TextData, reader: PlayerBody) -> Array[TextEntryData]:
	var pages: Array[TextEntryData] = []
	if text == null:
		return pages
	for entry: TextEntryData in text.entries:
		if entry != null and (entry.conditions.is_empty() or (reader != null and ConditionCheck.all_hold(entry.conditions, reader))):
			pages.append(entry)
	return pages


## The pages a read of `text` by `reader` shows, by the text's pick mode, among the eligible pages:
## ALL_IN_ORDER all of them; NEXT_UNREAD, of those whose id is not in `seen` (the reader's pages read
## this run, all of them again once every one is), the first the reader never read in the runs before, or the
## one read longest ago (letra-fresca); RANDOM_ONE one drawn by weight with `rng` (a page of weight 0 never).
static func pages_for(text: TextData, reader: PlayerBody, seen: Array, rng: RandomNumberGenerator) -> Array[TextEntryData]:
	var pages: Array[TextEntryData] = eligible(text, reader)
	var picked: Array[TextEntryData] = []
	if pages.is_empty() or text.pick_mode == TextData.PickMode.ALL_IN_ORDER:
		return pages
	if text.pick_mode == TextData.PickMode.NEXT_UNREAD:
		picked.append(_next_page_of(text, reader, pages, seen))
		return picked
	var total: float = 0.0
	for entry: TextEntryData in pages:
		total += maxf(entry.weight, 0.0)
	if total <= 0.0:
		return picked
	var roll: float = rng.randf() * total
	for entry: TextEntryData in pages:
		var weight: float = maxf(entry.weight, 0.0)
		if weight > 0.0 and roll < weight:
			picked.append(entry)
			return picked
		roll -= weight
	# Rounding left the roll past the end: the last page with a weight.
	for index: int in range(pages.size() - 1, -1, -1):
		if pages[index].weight > 0.0:
			picked.append(pages[index])
			return picked
	return picked


# letra-fresca: the page of `pages` a reader who has read `seen` this run gets next.
static func _next_page_of(text: TextData, reader: PlayerBody, pages: Array[TextEntryData], seen: Array) -> TextEntryData:
	var left: Array[TextEntryData] = pages.filter(func(entry: TextEntryData) -> bool: return not seen.has(entry.id))
	if left.is_empty():
		left = pages
	var key: int = reader.get_instance_id() if is_instance_valid(reader) else 0
	var next: TextEntryData = left[0]
	for entry: TextEntryData in left:
		if YaDicho.place_for(key, page_key(text.id, entry.id)) < YaDicho.place_for(key, page_key(text.id, next.id)):
			next = entry
	return next


## letra-fresca: what page `entry_id` of the text `text_id` is remembered by.
static func page_key(text_id: StringName, entry_id: StringName) -> StringName:
	return StringName("%s_%s" % [text_id, entry_id])


## A page as the sign-note card shows it in `locale`: its heading on the first line, then its body
## (clean when this install asked for soft speech).
static func page_text(entry: TextEntryData, locale: String) -> String:
	if entry == null:
		return ""
	var heading: String = Habla.both(entry.heading_es, entry.heading_en, locale)
	var body: String = entry.body_in(locale)
	return body if heading.is_empty() else "%s\n%s" % [heading, body]


## The page of `text` with id `entry_id`, or null.
static func entry_of(text: TextData, entry_id: StringName) -> TextEntryData:
	if text == null:
		return null
	for entry: TextEntryData in text.entries:
		if entry != null and entry.id == entry_id:
			return entry
	return null


## Host: `reader` reads `text` from their inventory: the pages it shows, the first read's Ánimo and
## read effects, and the message to the reader's peer. Returns the pages shown.
func read(reader: PlayerBody, text: TextData) -> Array[TextEntryData]:
	var shown: Array[TextEntryData] = []
	if reader == null or text == null or not is_host():
		return shown
	var peer: int = _peer_of(reader)
	var memory: Dictionary = read_by.get(peer, {})
	var first: bool = not memory.has(text.id)
	var seen: Array = memory.get(text.id, [])
	shown = pages_for(text, reader, seen, _dice(peer, text))
	# NEXT_UNREAD: every page read, so the text starts over from its first.
	if text.pick_mode == TextData.PickMode.NEXT_UNREAD and not shown.is_empty() and seen.has(shown[0].id):
		seen.clear()
	for entry: TextEntryData in shown:
		if not seen.has(entry.id):
			seen.append(entry.id)
	memory[text.id] = seen
	read_by[peer] = memory
	if first:
		_first_read(reader, text)
	if not shown.is_empty():
		_tell(peer, text.id, _ids(shown))
	return shown


# Host, lo-que-ya-llevaba: a player who rejoins has read what they had read: the first read's Ánimo and
# effects are not theirs twice, and a text read page by page goes on from the next.
func _on_player_rebound(old_peer: int, new_peer: int, _rebound: PlayerBody) -> void:
	PeerBook.move(read_by, old_peer, new_peer)
	PeerBook.move(_reads, old_peer, new_peer)


## Whether `peer`'s player has read `text_id` this run (host).
func has_read(peer: int, text_id: StringName) -> bool:
	var memory: Dictionary = read_by.get(peer, {})
	return memory.has(text_id)


## Every peer: this peer's player reads pages `entry_ids` of `item_id`: they open one at a time, after
## any pages still open.
func show_pages(item_id: StringName, entry_ids: PackedStringArray) -> void:
	var text := GameState.content.get_entry(&"items", item_id) as TextData
	if text == null:
		return
	var locale: String = CoopSession.locale_of(session)
	for id: String in entry_ids:
		var entry: TextEntryData = entry_of(text, StringName(id))
		if entry != null:
			_queue.append(page_text(entry, locale))
			OtrosOjos.keep(session, page_key(item_id, entry.id))
	pages_received.emit(item_id, entry_ids)
	if not is_reading():
		_next_page()


## Clients: the host gives this peer's player pages of `item_id` to read.
@rpc("authority", "call_remote", "reliable")
func receive_pages(item_id: StringName, entry_ids: PackedStringArray) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	apply_pages(item_id, entry_ids)


## The checks and the change of `receive_pages`: a found text of the catalog, at most MAX_PAGES
## pages, each one of its own.
func apply_pages(item_id: StringName, entry_ids: PackedStringArray) -> void:
	var text := GameState.content.get_entry(&"items", item_id) as TextData
	if text == null or entry_ids.is_empty() or entry_ids.size() > MAX_PAGES:
		return
	for id: String in entry_ids:
		if entry_of(text, StringName(id)) == null:
			return
	show_pages(item_id, entry_ids)


## Whether a page of a found text is open on this peer.
func is_reading() -> bool:
	return is_instance_valid(_paper)


## The pages still waiting on this peer, after the one open.
func waiting() -> int:
	return _queue.size()


## This peer's reading ends: the open page closes and the rest are dropped.
func stop() -> void:
	_queue.clear()
	var note: SignNote = _note_card()
	if note != null and is_instance_valid(_paper) and note.sign_node == _paper:
		_drop_paper()
		note.close()
	_drop_paper()


func is_host() -> bool:
	if not is_inside_tree() or session == null:
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


# Host: the session says `player` read `text_id` from their inventory.
func _on_text_read(player: PlayerBody, text_id: StringName) -> void:
	read(player, GameState.content.get_entry(&"items", text_id) as TextData)


func _process(_delta: float) -> void:
	if not is_instance_valid(_paper):
		return
	var body: PlayerBody = _local_body()
	if body != null:
		_paper.global_position = body.global_position


# Host: the first read of `text` by `reader` this run: the text's Ánimo, then its read effects.
func _first_read(reader: PlayerBody, text: TextData) -> void:
	if text.morale_on_first_read != 0 and reader.meters != null:
		reader.meters.add(DataEnums.Meter.MORALE, float(text.morale_on_first_read), MORALE_CAUSE)
	for effect: EffectData in text.read_effects:
		if effect != null:
			EffectApplier.apply(effect, reader, reader)


# Host: the dice of `peer`'s next read of `text` (only a RANDOM_ONE text rolls them): the run seed,
# the text, the reader and how many times they have read it.
func _dice(peer: int, text: TextData) -> RandomNumberGenerator:
	var counts: Dictionary = _reads.get(peer, {})
	var count: int = int(counts.get(text.id, 0))
	counts[text.id] = count + 1
	_reads[peer] = counts
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([travel.run_seed() if travel != null else 0, String(text.id), peer, count])
	return rng


# Host: `peer`'s player reads `ids` of `item_id`: on this peer at once, on a client by message.
func _tell(peer: int, item_id: StringName, ids: PackedStringArray) -> void:
	if peer == multiplayer.get_unique_id():
		show_pages(item_id, ids)
	elif multiplayer.get_peers().has(peer):
		receive_pages.rpc_id(peer, item_id, ids)
		sent_count += 1


# The next page opens on the sign-note card, or the reading ends when none waits or it cannot open.
func _next_page() -> void:
	var note: SignNote = _note_card()
	var body: PlayerBody = _local_body()
	if _queue.is_empty() or note == null or body == null or not _may_read(body):
		stop()
		return
	if not is_instance_valid(_paper):
		_paper = IslandSign.new()
		_paper.name = PAPER_NAME
		# Only the page's text: never drawn, never offered to the picker.
		_paper.visible = false
		_paper.enabled = false
		add_child(_paper)
		_paper.enabled = false
	_paper.global_position = body.global_position
	var page: String = _queue.pop_front()
	_paper.line_es = page
	_paper.line_en = page
	if not note.closed.is_connected(_on_note_closed):
		note.closed.connect(_on_note_closed)
	note.open(_paper)
	if not note.is_open() or note.sign_node != _paper:
		stop()


# The page was put away: the next one opens, unless pause put it away or the reader may not read on.
func _on_note_closed() -> void:
	if not is_instance_valid(_paper):
		return
	if _queue.is_empty() or Input.is_action_pressed(PAUSE_ACTION) or Input.is_action_pressed(InputLabels.CANCEL_ACTION):
		stop()
		return
	_next_page()


func _may_read(body: PlayerBody) -> bool:
	return not (body.downed or body.left_island or (body.meters != null and body.meters.dead))


func _drop_paper() -> void:
	if is_instance_valid(_paper):
		_paper.queue_free()
	_paper = null


func _note_card() -> SignNote:
	if is_instance_valid(sign_note):
		return sign_note
	var libreta := LibretaKeeper.of(session)
	if libreta == null or not is_instance_valid(libreta.card) or libreta.card.get_parent() == null:
		return null
	return libreta.card.get_parent().get(&"sign_note") as SignNote


func _local_body() -> PlayerBody:
	if not is_instance_valid(session) or not session.is_inside_tree():
		return null
	return session.body(session.multiplayer.get_unique_id())


func _peer_of(body: PlayerBody) -> int:
	return session.peer_of(body) if session != null else HOST_ID


static func _ids(pages: Array[TextEntryData]) -> PackedStringArray:
	var ids := PackedStringArray()
	for entry: TextEntryData in pages:
		ids.append(String(entry.id))
	return ids
