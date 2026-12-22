class_name PrySpot
extends Interactable
## la-trocha-y-el-alicate (island-generation "Nails pried from the freighter"; coop-networking "The
## freighter's nails on every peer"): what a tool pries out of a POI (PoiData.pry, a PryData: the
## freighter hull's nailed deck plates). PoiFittings stands it on its POI's cell, on every peer, under
## the same name. It works only with the tool in hand: a tool whose verb fits the data's kind
## (tool_verbs.tres: the pliers' PRY_NAILS, a 4 s hold that wears the pliers one use). Bare hands, or
## another tool, read what it needs and a press does nothing. Each pull gives the player up to the
## data's count (what fits in their bag; what does not fit stays in the plate), until the plate's
## `pulls × per_pull` units are gone for the stay. The host keeps what is left; every client in the run
## hears it on each change, and a joiner with the join state. It draws a few nail heads on a rusted
## plate while any are left; drawing never changes the simulation. Solo: the peer is the host and
## nothing is sent.

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Pry_"
const HOST_ID: int = CoopSession.HOST_ID
## Prompts: with the tool (its verb's own prompt, `pry_nails`), without it, and once it is bare.
const PROMPT_NO_TOOL: StringName = &"pry_no_tool"
const PROMPT_STRIPPED: StringName = &"pry_stripped"
## The plate it draws, from its point: a rust-brown 10×4 strip with up to 4 nail heads on it.
const PLATE_OFFSET := Vector2(-5.0, -3.0)
const PLATE_SIZE := Vector2(10.0, 4.0)
const PLATE := Color(0.48, 0.27, 0.17, 1.0)
const NAIL := Color(0.78, 0.78, 0.74, 1.0)
const NAIL_HEADS: int = 4

var words: HudText = HudText.load_default()
var poi: PoiData = null
var data: PryData = null
## The units still in the plate: the host's, which every client hears.
var left: int = 0
## Host: pulls made (tests), and messages sent to clients.
var pulled: int = 0
var sent_count: int = 0

var _session: CoopSession = null
var _drawn_heads: int = -1


## Every peer: follows `of_poi`'s pry data in `session`. Call once, with this node in the session. With
## no session (unit tests) it keeps its state as the host and sends nothing.
func setup(session: CoopSession, of_poi: PoiData) -> void:
	_session = session
	poi = of_poi
	data = of_poi.pry if of_poi != null else null
	left = full()
	# Its own hold is none: only a tool's verb (with its own hold) does anything here.
	hold_time_s = 0.0
	tool_kind = data.tool_kind if data != null else &""
	prompt_id = PROMPT_NO_TOOL
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


## The units the plate holds when the island is built.
func full() -> int:
	if data == null:
		return 0
	return maxi(data.pulls, 0) * maxi(data.per_pull, 0)


## Whether every unit has been pried out this stay.
func is_stripped() -> bool:
	return left <= 0


## The tool's verb's prompt with the tool in hand, what it needs without it, and its bare plate.
func prompt_id_for(by: Node) -> StringName:
	if is_stripped():
		return PROMPT_STRIPPED
	var verb := tool_verb_for(by)
	if verb == null:
		return PROMPT_NO_TOOL
	return verb.prompt_id if not verb.prompt_id.is_empty() else PROMPT_NO_TOOL


## The tool's hold with the tool in hand; none without it or once stripped (a press does nothing).
func hold_time_for(by: Node) -> float:
	if is_stripped():
		return 0.0
	return super(by)


## The label its POI gives the prompt (`pry_nails.casco_carguero`: "al casco"), else the prompt's own.
func prompt_target(by: Node, locale: String) -> String:
	var id: StringName = prompt_id_for(by)
	if poi != null:
		var own: String = words.prompt_label(StringName("%s.%s" % [id, poi.id]), locale)
		if not own.is_empty():
			return own
	return words.prompt_label(id, locale)


func _physics_process(_delta: float) -> void:
	var heads: int = heads_shown()
	if heads != _drawn_heads:
		_drawn_heads = heads
		queue_redraw()


## The nail heads it draws: as many of NAIL_HEADS as the share of the plate still in it, at least one
## while any are left.
func heads_shown() -> int:
	var whole: int = full()
	if whole <= 0 or left <= 0:
		return 0
	return clampi(ceili(float(NAIL_HEADS) * float(left) / float(whole)), 1, NAIL_HEADS)


func _draw() -> void:
	if data == null:
		return
	draw_rect(Rect2(PLATE_OFFSET, PLATE_SIZE), PLATE)
	for i: int in heads_shown():
		draw_rect(Rect2(PLATE_OFFSET + Vector2(1.0 + float(i) * 2.5, 1.0), Vector2(1.0, 1.0)), NAIL)


## no-te-cabe: what a pull gives a player with the tool in hand.
func bag_item(by: Node) -> StringName:
	return data.item_id if data != null and not is_stripped() and tool_verb_for(by) != null else &""


# Host: a hold completed. Only a tool's verb pries (`used_verb`, set while this signal is emitted); the
# player takes what fits of a pull and the rest stays in the plate.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or data == null or not _is_host():
		return
	if used_verb == null or is_stripped():
		return
	var added: int = player.inventory.add(data.item_id, mini(maxi(data.per_pull, 0), left))
	if added <= 0:
		return
	pulled += 1
	_set_left(left - added)


# Host: the units left change, and every client in the run hears it.
func _set_left(value: int) -> void:
	left = clampi(value, 0, full())
	if _session == null or not is_inside_tree():
		return
	for peer: int in _peers_in_run():
		receive_left.rpc_id(peer, left)
		sent_count += 1


## Clients: the host's plate holds `value` units.
@rpc("authority", "call_remote", "reliable")
func receive_left(value: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	left = clampi(value, 0, full())


# Host: a joiner or a rejoined player hears what is left, after the world state that loads its island.
func _send_to(peer: int) -> void:
	if _is_host() and is_inside_tree() and multiplayer.get_peers().has(peer):
		receive_left.rpc_id(peer, left)
		sent_count += 1


# Connected clients with a player in the session (a peer still joining hears it when admitted).
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers


func _is_host() -> bool:
	return not is_inside_tree() or multiplayer.is_server()
