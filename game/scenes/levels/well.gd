class_name Well
extends Interactable
## el-faro (island-generation "The lighthouse well"): unlimited, slow water. The bucket holds one cup
## while it is up; holding interact takes that cup (the POI's water item: a well cup) into the
## player's inventory, and the bucket is up again the POI's seconds per cup later. A player with no
## room takes nothing and the cup stays. It never runs dry, the island's stage never thins it and a
## party draws at the same pace as a lone player. The host keeps the bucket; every client in the run
## hears it go up or down on each change, and a joiner with the join state, so the prompt shows the
## wait. PoiFittings stands it on its POI's cell, on every peer, under the same name.

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Well_"
## Seconds of holding to draw a cup.
const HOLD_S: float = 1.0
const PROMPT_DRAW: StringName = &"draw_water"
const PROMPT_WAIT: StringName = &"wait_bucket"
const HOST_ID: int = CoopSession.HOST_ID
## Its looks: the bucket up on the curb, or the rope down the shaft.
const ART: SpriteFrames = preload("res://assets/art/structures/well_frames.tres")
const ART_FOOT_PX: float = 2.0
const LOOK_UP: StringName = &"up"
const LOOK_DOWN: StringName = &"down"

var words: HudText = HudText.load_default()
var poi: PoiData = null
## The item one draw gives (PoiData.water_item_id).
var item_id: StringName = &""
## Seconds the bucket takes to come up again after a draw (PoiData.seconds_per_cup).
var seconds_per_cup: float = 20.0
## The bucket is up with a cup in it: the host's, which every client hears.
var bucket_up: bool = true
## Seconds until the bucket is up again: the host counts it, and a client counts its own from the
## host's message, for its prompt.
var wait_s: float = 0.0
## Host: cups drawn (tests).
var drawn: int = 0
## Host: bucket messages sent to clients (tests).
var sent_count: int = 0

var _session: CoopSession = null
var _drawn_look: StringName = &""


## Every peer: follows `data` (its water item and seconds per cup) in `session`. Call once, with this
## node in the session.
func setup(session: CoopSession, data: PoiData) -> void:
	_session = session
	poi = data
	item_id = data.water_item_id
	seconds_per_cup = maxf(data.seconds_per_cup, 0.0)
	hold_time_s = HOLD_S
	prompt_id = PROMPT_DRAW
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	advance(delta)
	var now: StringName = look()
	if now != _drawn_look:
		_drawn_look = now
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## The look: the bucket up or down.
func look() -> StringName:
	return LOOK_UP if bucket_up else LOOK_DOWN


## `delta` seconds pass: the bucket comes up once its wait is over (the host decides, and tells).
func advance(delta: float) -> void:
	if bucket_up:
		return
	wait_s = maxf(wait_s - delta, 0.0)
	if wait_s <= 0.0 and _is_host():
		_set_bucket(true, 0.0)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_DRAW if bucket_up else PROMPT_WAIT


## While the bucket is down the prompt names the seconds left ("(sube en 12 s)"); up, its label.
func prompt_target(_by: Node, locale: String) -> String:
	if bucket_up:
		return ""
	return words.line(&"bucket_wait", locale) % maxi(1, ceili(wait_s))


## The name of the item one draw gives, in `locale` (tests and tooltips).
func item_name(locale: String) -> String:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	return item.get_display_name(locale) if item != null else String(item_id)


# Host: a player drew. The cup goes into their inventory if it fits; the bucket goes down.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or not bucket_up or not _is_host() or item_id.is_empty():
		return
	if player.inventory.add(item_id, 1) <= 0:
		return
	drawn += 1
	_set_bucket(false, seconds_per_cup)


# Host: the bucket goes up or down, and every client in the run hears it.
func _set_bucket(up: bool, wait: float) -> void:
	bucket_up = up
	wait_s = wait
	if _session == null or not is_inside_tree():
		return
	for peer: int in _peers_in_run():
		receive_bucket.rpc_id(peer, up, wait)
		sent_count += 1


## Clients: the host's bucket is up (`up`) or down with `wait` seconds left.
@rpc("authority", "call_remote", "reliable")
func receive_bucket(up: bool, wait: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	bucket_up = up
	wait_s = clampf(wait, 0.0, seconds_per_cup)


# Host: a joiner or a rejoined player hears the bucket, after the world state that loads its island.
func _send_to(peer: int) -> void:
	if _is_host() and is_inside_tree() and multiplayer.get_peers().has(peer):
		receive_bucket.rpc_id(peer, bucket_up, wait_s)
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
