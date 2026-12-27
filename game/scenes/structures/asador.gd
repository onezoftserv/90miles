class_name Asador
extends Node2D
## a-la-brasa (crafting-inventory "Roasting at a fire"): sticks over every island fire. A player with
## something that roasts in hand (an item with `cooks_into`) puts as many as fit on the sticks with a
## press, all of one kind; while the fire burns they roast in the item's `cook_time_s` (more put on
## starts the roast over for all of it) into what the item cooks into. Anyone takes them off with a
## press: roasted once done, raw before. A raw piece keeps spoiling until it is roasted; a roasted one
## comes off with half the spoilage the raw one had built up undone, and a rotten one comes off
## rotten. The pot and the sticks never share a fire. A fire that leaves nothing drops what was on
## it. Host state; `item_id`, `count` and `cooked` reach every client through the fire's synchronizer
## (`sync_for`). It draws the pieces over the fire with their own icons.

const NODE_NAME: StringName = &"Asador"
const SYNC_NAME: StringName = &"AsadorSync"
const PROMPT_PUT: StringName = &"roast_put"
const PROMPT_TAKE: StringName = &"roast_take"
## The pot's own rank on a fire: the two never offer at once (the pot is on, or the sticks are busy).
const POINT_PRIORITY: int = 2
## The fire's pot, found by name (no typed reference: the pot's script reads this one back).
const POT_NODE: NodePath = ^"Caldero"
## lo-que-se-prende: the spit (StructureArtData.spit) it stands round the fire while something is on it, its feet this far below
## the fire's own point, and the pieces on its bar: their own icons at their own size, this far apart,
## centred this far above that point.
const ART_FOOT_PX: float = 3.0
const ART_STEP_PX: float = 8.0
const ART_RISE_PX: float = -14.0
## la-candela-viva: how far over the bar a piece reaches, where its smoke starts.
const PIECE_TOP_PX: float = 6.0
const ICON_PX: Vector2 = Vector2(16.0, 16.0)

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
## What is on the sticks, how many, and whether it is roasted.
var item_id: StringName = &""
var count: int = 0
var cooked: bool = false
## Host: seconds of fire still needed, and the freshness the raw pieces have left (below 0: they do
## not spoil).
var cook_left_s: float = 0.0
var spoil_left_s: float = -1.0

var interactable: FoodPoint = null
var _drawn: Array = []
# de-la-mano-al-sitio: how many pieces are seen on the sticks: those on their way from somebody's hands are not.
var _seen: int = 0
## la-candela-viva: what is on the sticks smokes while it roasts, and jumps with a puff when it is done.
var _roasting: RoastSmoke = null
var _hop_px: float = 0.0


## The sticks of `fire`: the ones it has, else new ones added to it.
static func attach_to(fire: Node2D) -> Asador:
	var found := fire.get_node_or_null(NodePath(NODE_NAME)) as Asador
	if found != null:
		return found
	var sticks := Asador.new()
	sticks.name = NODE_NAME
	fire.add_child(sticks)
	return sticks


## The synchronizer a spawned fire adds beside its own: what is on the sticks, from the host, with
## the spawn and on each change. Its root is the fire, so it travels with the fire's spawn.
static func sync_for() -> MultiplayerSynchronizer:
	var prefix: String = String(NODE_NAME)
	return SitePlacer.state_sync(SYNC_NAME, PackedStringArray([prefix + ":item_id", prefix + ":count", prefix + ":cooked"]))


func _ready() -> void:
	add_to_group(FoodPoint.COOKING_GROUP)
	interactable = FoodPoint.new()
	interactable.priority = POINT_PRIORITY
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)
	_roasting = RoastSmoke.new()
	_roasting.position = Vector2(0.0, ART_RISE_PX - PIECE_TOP_PX)
	add_child(_roasting)


## Whether the fire under the sticks burns.
func fire_lit() -> bool:
	var fire := get_parent()
	return fire != null and fire.get(&"lit") == true


## Whether the fire's pot stands on it (then the sticks offer nothing).
func pot_on() -> bool:
	var fire := get_parent()
	var pot: Node = fire.get_node_or_null(POT_NODE) if fire != null else null
	return pot != null and pot.get(&"mounted") == true


## How many pieces the sticks hold.
func slots() -> int:
	return maxi(tuning.roast_slots, 1)


## What `by` would do: put what is in their hand on the sticks (something that roasts, the same as
## what is on them, while the fire burns, there is room and nothing is roasted yet), else take what
## is on them with an empty hand or food that roasts in it, else nothing. With anything else in hand
## (wood, a tool) the sticks offer nothing, so the fire's own prompts answer: feed it, put it out.
## Nothing while the pot is on the fire. el-hotel: the put says the held item's own word when it
## names one (pool water: "Hervir:").
func point_prompt(by: Node) -> StringName:
	var player := by as PlayerBody
	if player == null or player.downed or player.captive or player.meters.dead or pot_on():
		return &""
	var roastable: ItemData = _roastable(by)
	if roastable != null:
		return put_prompt_of(roastable)
	if count <= 0:
		return &""
	var held: ItemData = ToolVerbs.held_item(by)
	return PROMPT_TAKE if held == null or not held.cooks_into.is_empty() else &""


## el-hotel: the prompt id for putting `item` on the sticks: its own word (`ItemData.cook_prompt_id`),
## else "Asar:" (`roast_put`).
static func put_prompt_of(item: ItemData) -> StringName:
	return item.cook_prompt_id if item != null and not item.cook_prompt_id.is_empty() else PROMPT_PUT


func point_hold(_by: Node) -> float:
	return 0.0


func prompt_target(by: Node, locale: String) -> String:
	var named: ItemData = _roastable(by)
	if named == null:
		named = _item(yield_id())
	return named.get_display_name(locale) if named != null else ""


## What taking gives: the roasted item once done, else what was put on.
func yield_id() -> StringName:
	var raw: ItemData = _item(item_id)
	return raw.cooks_into if cooked and raw != null else item_id


## Host: `delta` seconds pass: the raw pieces spoil, and roast while the fire burns.
func advance(delta: float) -> void:
	if count <= 0 or cooked:
		return
	if spoil_left_s > 0.0:
		spoil_left_s = maxf(spoil_left_s - delta, 0.0)
	if not fire_lit():
		return
	cook_left_s -= delta
	if cook_left_s <= 0.0:
		cook_left_s = 0.0
		cooked = true


## Host: `player` puts what they have in hand on the sticks, as many as fit.
func put_from(player: PlayerBody) -> bool:
	var held: ItemData = _roastable(player)
	if held == null:
		return false
	var slot: int = ToolVerbs.held_slot(player)
	var freshness: float = player.inventory.slots[slot].spoil_left_s if held.spoil_s > 0.0 else -1.0
	var put: int = player.inventory.take_from_slot(slot, slots() - count)
	if put <= 0:
		return false
	spoil_left_s = freshness if count == 0 else minf(spoil_left_s, freshness)
	item_id = held.id
	count += put
	PutFly.tell(self, player, held.id, count - put, put)
	# More on the sticks: the roast starts over for all of it.
	cook_left_s = maxf(held.cook_time_s, 0.0)
	cooked = false
	return true


## Host: `player` takes what is on the sticks; what does not fit stays on them.
func take(player: PlayerBody) -> bool:
	if count <= 0:
		return false
	var took: int = player.inventory.add(yield_id(), count, -1, yield_fresh())
	count -= took
	if count <= 0:
		_clear()
	return took > 0


## no-te-cabe: what comes off the sticks when that is what the press does.
func bag_item(by: Node) -> StringName:
	return yield_id() if count > 0 and point_prompt(by) == PROMPT_TAKE else &""


## The freshness a piece comes off with: the raw one's before it is roasted; once roasted, the cooked
## item's keeping time with half the spoilage the raw one had built up undone (a rotten one stays
## rotten). Below 0: fresh, or an item that does not spoil.
func yield_fresh() -> float:
	var raw: ItemData = _item(item_id)
	if raw == null:
		return -1.0
	if not cooked:
		return spoil_left_s if raw.spoil_s > 0.0 else -1.0
	var done: ItemData = _item(raw.cooks_into)
	if done == null or done.spoil_s <= 0.0 or raw.spoil_s <= 0.0 or spoil_left_s < 0.0:
		return -1.0
	if spoil_left_s <= 0.0:
		return 0.0
	var share: float = clampf(spoil_left_s / raw.spoil_s, 0.0, 1.0)
	return done.spoil_s * (1.0 + share) / 2.0


## Host: the fire is going for good (a fogatica leaves nothing): what was on the sticks lies where
## the fire stood, as it was. Outside a session there is nowhere to lay it.
func spill() -> void:
	if count <= 0:
		return
	var above: Node = get_parent()
	while above != null and not above.has_method(&"spawn_pickup"):
		above = above.get_parent()
	var frame := above as Node2D
	if frame != null:
		var lying: Node = frame.call(&"spawn_pickup", yield_id(), count, frame.to_local(global_position))
		if lying != null:
			lying.set(&"spoil_left_s", yield_fresh())
	_clear()


func _physics_process(delta: float) -> void:
	if is_inside_tree() and multiplayer.is_server():
		advance(delta)
	_seen = PutFly.landed(self, item_id, count)
	var now: Array = [item_id, _seen, cooked]
	if now != _drawn:
		_drawn = now
		queue_redraw()
	_roasting.show_state(_seen > 0, cooked, fire_lit())
	if _roasting.hop() != _hop_px:
		_hop_px = _roasting.hop()
		queue_redraw()


## de-la-mano-al-sitio: where `more` pieces come to hang beside `had` of them (global pixels): the middle of theirs.
func put_spot(_id: StringName, had: int, more: int) -> Vector2:
	return global_position + Vector2((had + (more - 1) / 2.0) * ART_STEP_PX + _bar_left(had + more), ART_RISE_PX).round()


## que-se-vea-el-pescao: where the spit and what hangs on it are drawn, round the fire's own point; and whether they are.
func picture_rect() -> Rect2:
	var spit: Texture2D = StructureArtData.standard().spit
	var size: Vector2 = spit.get_size() if spit != null else Vector2.ZERO
	return Rect2(PropLook.top_left(size, ART_FOOT_PX), size).merge(Rect2(Vector2(0.0, ART_RISE_PX) - ICON_PX / 2.0, ICON_PX))


func holds() -> bool:
	return count > 0


# Where the first of `pieces` hangs, from the middle of the bar.
static func _bar_left(pieces: int) -> float:
	return -(pieces - 1) * ART_STEP_PX / 2.0


func _draw() -> void:
	if _seen <= 0:
		return
	var shown: ItemData = _item(yield_id())
	var icon: Texture2D = shown.sprite if shown != null else null
	var pieces: int = clampi(_seen, 1, slots())
	var spit: Texture2D = StructureArtData.standard().spit
	if spit != null:
		draw_texture(spit, PropLook.top_left(spit.get_size(), ART_FOOT_PX))
	if icon == null:
		return
	var left: float = _bar_left(pieces)
	for index: int in pieces:
		draw_texture(icon, (Vector2(left + index * ART_STEP_PX, ART_RISE_PX - _hop_px) - icon.get_size() / 2.0).floor())


func _clear() -> void:
	item_id = &""
	count = 0
	cooked = false
	cook_left_s = 0.0
	spoil_left_s = -1.0


# The item in `by`'s hand when it can go on the sticks now, else null.
func _roastable(by: Node) -> ItemData:
	if not fire_lit() or cooked or count >= slots():
		return null
	var held: ItemData = ToolVerbs.held_item(by)
	if held == null or held.cooks_into.is_empty() or _item(held.cooks_into) == null:
		return null
	return held if count == 0 or held.id == item_id else null


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not is_inside_tree() or not multiplayer.is_server():
		return
	# el-hotel: any put word (roast or boil) puts; the take is the take.
	var prompt: StringName = point_prompt(player)
	if prompt == PROMPT_TAKE:
		take(player)
	elif not prompt.is_empty():
		put_from(player)
