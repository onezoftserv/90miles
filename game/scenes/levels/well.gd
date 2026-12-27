class_name Well
extends Interactable
## el-faro (island-generation "The lighthouse well"): unlimited, slow water. The bucket holds one cup
## while it is up; holding interact takes that cup (the POI's water item: a well cup) into the
## player's inventory, and the bucket is up again the POI's seconds per cup later. A player with no
## room takes nothing and the cup stays. It never runs dry, the island's stage never thins it and a
## party draws at the same pace as a lone player. The host keeps the bucket; every client in the run
## hears it go up or down on each change, and a joiner with the join state, so the prompt shows the
## wait. PoiFittings stands it on its POI's cell, on every peer, under the same name.
## el-faro-apagado (island-generation "Fixing the broken well"): on a chain variant that lists it as
## broken (the dark lighthouse) its bucket rope has rotted and it gives nothing until a player with the
## POI's fix item (a rope) holds interact for the POI's fix hold (6 s; a companion who mends faster,
## Papo, divides it by his REPAIR_SPEED). The host spends the rope and the well works from then on;
## every client in the run hears the fix, and a joiner, whose own island starts it broken, with the
## join state before the bucket. A player with no rope reads what it needs and a press does nothing.
## la-cantera (island-generation "The quarry's flooded pit"): a POI with a capacity (the quarry's pit,
## 20 cups) runs dry: each draw takes one of its cups, and after the last the well is dry for the rest
## of the stay (its look and prompt say so, a press does nothing, nothing fills it again). A POI with
## no time per cup gives the next cup at once. The cups left ride in the bucket message and the join
## state. A POI may give the fitting its own frames (PoiData.fitting_frames) and its prompts their own
## words (`<prompt>.<poi id>` in the HUD's labels: "de la cantera").

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Well_"
## Seconds of holding to draw a cup.
const HOLD_S: float = 1.0
const PROMPT_DRAW: StringName = &"draw_water"
const PROMPT_WAIT: StringName = &"wait_bucket"
## el-faro-apagado: the broken well's prompts, with the fix item and without it.
const PROMPT_FIX: StringName = &"fix_well"
const PROMPT_NO_FIX: StringName = &"well_no_rope"
const HOST_ID: int = CoopSession.HOST_ID
## Its looks: the bucket up on the curb, or the rope down the shaft.
const ART: SpriteFrames = preload("res://assets/art/structures/well_frames.tres")
const ART_FOOT_PX: float = 2.0
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"
## los-trastos-del-monte: a fitting that lies in the ground (PoiData.fitting_flat) is drawn under the
## actors and their shadows.
const FLAT_Z: int = -8
const LOOK_UP: StringName = &"up"
const LOOK_DOWN: StringName = &"down"
## la-candela-viva: the bucket on its way between the two, a picture every WAY_S: over the water, and going
## under. Drawing only: the cup and the wait are the bucket's own. Frames without them (the pit's) skip them.
const WAY: Array[StringName] = [LOOK_UP, &"hangs", &"dips", LOOK_DOWN]
const WAY_S: float = 0.14
## el-faro-apagado: the pulley with a frayed rope end and no bucket.
const LOOK_BROKEN: StringName = &"broken"
## la-cantera: a well with a capacity drawn to its last cup, and its prompt.
const LOOK_DRY: StringName = &"dry"
const PROMPT_DRY: StringName = &"well_dry"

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
## el-faro-apagado: the bucket rope has rotted and nothing comes up until it is fixed: the host's, which
## every client hears.
var broken: bool = false
## Host: fixes made (tests).
var fixed_count: int = 0
## la-cantera: the cups it holds when the island is built (PoiData.water_capacity_cups); 0, endless.
var capacity: int = 0
## la-cantera: the cups still in it while it has a capacity: the host's, which every client hears.
var cups_left: int = 0

var _session: CoopSession = null
var _drawn_look: StringName = &""
# Seconds since the picture changed.
var _way_s: float = 0.0
# It stood broken when the island was built: a joiner, whose island builds it broken, hears the fix.
var _started_broken: bool = false


## Every peer: follows `data` (its water item and seconds per cup) in `session`. Call once, with this
## node in the session. el-faro-apagado: `starts_broken` when the island's chain variant lists it.
## la-cantera: with no session (unit tests) it keeps its state as the host and sends nothing.
func setup(session: CoopSession, data: PoiData, starts_broken: bool = false) -> void:
	_session = session
	poi = data
	item_id = data.water_item_id
	seconds_per_cup = maxf(data.seconds_per_cup, 0.0)
	capacity = maxi(data.water_capacity_cups, 0)
	cups_left = capacity
	hold_time_s = HOLD_S
	prompt_id = PROMPT_DRAW
	z_index = FLAT_Z if data.fitting_flat else 0
	# los-trastos-del-monte: a well with its frame is two people tall. Loaded and not named: SeeThrough knows the
	# players, whose scripts reach this one.
	if not data.fitting_flat:
		(load(SEE_THROUGH_PATH) as GDScript).call(&"over", self)
	broken = starts_broken
	_started_broken = starts_broken
	if broken:
		bucket_up = false
		wait_s = 0.0
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	advance(delta)
	_way_s += delta
	var now: StringName = next_look()
	if now != _drawn_look:
		_drawn_look = now
		_way_s = 0.0
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, frames(), _drawn_look if not _drawn_look.is_empty() else look(), ART_FOOT_PX)


## la-candela-viva: the picture drawn now ("" before the first).
func drawn_look() -> StringName:
	return _drawn_look


## la-candela-viva: the picture after the one drawn now: the look's own, or the next one of the bucket's way
## to it. A rope just mended brings its bucket up from the bottom.
func next_look() -> StringName:
	var goal: int = WAY.find(look())
	var at: int = WAY.find(_drawn_look if _drawn_look != LOOK_BROKEN else LOOK_DOWN)
	if goal < 0 or at < 0 or goal == at or not frames().has_animation(WAY[1]):
		return look()
	return WAY[at + signi(goal - at)] if _way_s >= WAY_S else _drawn_look


## Where its picture is round it, for it to open round whoever stands behind (SeeThrough.PICTURE).
func picture_rect() -> Rect2:
	return PropLook.rect_of(frames(), look(), ART_FOOT_PX)


## la-cantera: the frames it draws: its POI's own (the quarry's pit), else the lighthouse well's.
func frames() -> SpriteFrames:
	return poi.fitting_frames if poi != null and poi.fitting_frames != null else ART


## The look: the bucket up or down; el-faro-apagado: broken, the frayed rope and no bucket; la-cantera:
## dry (`down` on frames that have no dry look).
func look() -> StringName:
	if broken:
		return LOOK_BROKEN
	if is_dry():
		return LOOK_DRY if frames().has_animation(LOOK_DRY) else LOOK_DOWN
	return LOOK_UP if bucket_up else LOOK_DOWN


## la-cantera: whether it had a capacity and every cup of it was drawn.
func is_dry() -> bool:
	return capacity > 0 and cups_left <= 0


## `delta` seconds pass: the bucket comes up once its wait is over (the host decides, and tells). A
## broken well's bucket stays at the bottom; la-cantera: so does a dry one's.
func advance(delta: float) -> void:
	if bucket_up or broken or is_dry():
		return
	wait_s = maxf(wait_s - delta, 0.0)
	if wait_s <= 0.0 and _is_host():
		_set_bucket(true, 0.0)


func prompt_id_for(by: Node) -> StringName:
	if broken:
		return PROMPT_FIX if carries_fix(by) else PROMPT_NO_FIX
	if is_dry():
		return PROMPT_DRY
	return PROMPT_DRAW if bucket_up else PROMPT_WAIT


## el-faro-apagado: broken, the fix's hold for a player with the fix item (the POI's at the player's own
## repair pace, RepairWork: their trade, the pliers in hand, a companion near the well) and none without
## it (a press does nothing); else the draw's.
func hold_time_for(by: Node) -> float:
	if broken:
		if not carries_fix(by):
			return 0.0
		return RepairWork.hold_s(poi.fix_hold_s, by, self)
	if is_dry():
		return 0.0
	return super(by)


## While the bucket is down the prompt names the seconds left ("(sube en 12 s)"); up, its label;
## broken, its label. la-cantera: the label its POI gives that prompt (`draw_water.cantera`: "de la
## cantera"), else the prompt's own.
func prompt_target(by: Node, locale: String) -> String:
	if bucket_up or broken or is_dry():
		return _own_label(prompt_id_for(by), locale)
	return words.line(&"bucket_wait", locale) % maxi(1, ceili(wait_s))


## no-te-cabe: a cup, while the bucket is up and there is water.
func bag_item(_by: Node) -> StringName:
	return item_id if bucket_up and not broken and not is_dry() else &""


func pours() -> bool:
	return true


# la-cantera: the label this POI gives `id`, or "" (the prompt's own label then shows).
func _own_label(id: StringName, locale: String) -> String:
	if poi == null or id.is_empty():
		return ""
	return words.prompt_label(StringName("%s.%s" % [id, poi.id]), locale)


## el-faro-apagado: whether `by` carries what fixes this well (the POI's fix item: a rope).
func carries_fix(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or player.inventory == null or poi == null or poi.fix_item_id.is_empty():
		return false
	return player.inventory.count_id(poi.fix_item_id) > 0


## The name of the item one draw gives, in `locale` (tests and tooltips).
func item_name(locale: String) -> String:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	return item.get_display_name(locale) if item != null else String(item_id)


# Host: a player drew. The cup goes into their inventory if it fits (no-te-cabe: else they drink it there);
# the bucket goes down.
# el-faro-apagado: on a broken well, the hold was the fix.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or not _is_host():
		return
	if broken:
		_fix(player)
		return
	if not bucket_up or item_id.is_empty() or is_dry():
		return
	if player.inventory.add(item_id, 1) <= 0 and not BagRoom.sip(item_id, player):
		return
	drawn += 1
	# la-cantera: a well with a capacity loses the cup; the last leaves it dry, its bucket down for good.
	if capacity > 0:
		cups_left = maxi(cups_left - 1, 0)
	if is_dry():
		_set_bucket(false, 0.0)
	elif seconds_per_cup <= 0.0:
		_set_bucket(true, 0.0)
	else:
		_set_bucket(false, seconds_per_cup)


# Host, el-faro-apagado: `player` held the fix with the fix item. One is spent from their inventory,
# the well is whole from now on and every client in the run hears it, then the bucket comes up full.
func _fix(player: PlayerBody) -> void:
	if not carries_fix(player) or not player.inventory.remove_id(poi.fix_item_id, 1):
		return
	broken = false
	fixed_count += 1
	if _session != null and is_inside_tree():
		for peer: int in _peers_in_run():
			receive_fixed.rpc_id(peer)
	_set_bucket(true, 0.0)


# Host: the bucket goes up or down, and every client in the run hears it (la-cantera: with the cups
# left).
func _set_bucket(up: bool, wait: float) -> void:
	bucket_up = up
	wait_s = wait
	if _session == null or not is_inside_tree():
		return
	for peer: int in _peers_in_run():
		receive_bucket.rpc_id(peer, up, wait, cups_left)
		sent_count += 1


## Clients: the host's bucket is up (`up`) or down with `wait` seconds left; la-cantera: `left` cups
## are still in it (its capacity's; ignored on an endless well).
@rpc("authority", "call_remote", "reliable")
func receive_bucket(up: bool, wait: float, left: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	bucket_up = up
	wait_s = clampf(wait, 0.0, seconds_per_cup)
	if capacity > 0:
		cups_left = clampi(left, 0, capacity)


## Clients, el-faro-apagado: the host's well was fixed (the bucket follows in its own message).
@rpc("authority", "call_remote", "reliable")
func receive_fixed() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	broken = false


# Host: a joiner or a rejoined player hears the bucket, after the world state that loads its island;
# el-faro-apagado: first that it was fixed, when its island builds it broken.
func _send_to(peer: int) -> void:
	if _is_host() and is_inside_tree() and multiplayer.get_peers().has(peer):
		if _started_broken and not broken:
			receive_fixed.rpc_id(peer)
		receive_bucket.rpc_id(peer, bucket_up, wait_s, cups_left)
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
