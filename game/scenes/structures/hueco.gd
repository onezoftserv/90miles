class_name Hueco
extends Node2D
## la-pala (crafting-inventory "The shovel-oar's pit"): a pit dug in the sand with the shovel-oar in
## hand, made where the player stands like any ground recipe. Its cell is shade to every rule on
## every peer (heat falls in it, the sun's thirst stays off, a siesta may be taken there, and on land
## a player in it is out of sight as under a roof), but the terrain view leaves it to the pit's own
## drawing. Up to the tuning's stacks lie buried at its bottom: a press with a stack in hand buries it
## whole, and a press with nothing in hand digs out every stack that fits. Nothing steals from it, and
## a taken captive's confiscation never reaches it, because it is no one's to lose; food in it keeps
## turning. What is buried is left behind when the party sails. Host state; the buried ids reach
## every client (`attach_sync`) for the prompt and the look.

const SYNC_NAME: StringName = &"StateSync"
const PROMPT_PUT: StringName = &"pit_put"
const PROMPT_TAKE: StringName = &"pit_take"
## Above the ground craft point and a cross, like the open bundle's: a press in the pit buries or
## digs out before anything else at the player's feet.
const POINT_PRIORITY: int = 2
## Its look: the open pit, and the pit with something showing at its bottom.
## It lies flat on its cell (the frame's bottom on the cell's), over the terrain's decals and under
## every actor, as flat decor does.
const ART: SpriteFrames = preload("res://assets/art/structures/hueco_frames.tres")
const ART_FOOT_PX: float = 8.0
const LOOK_OPEN: StringName = &"open"
const LOOK_STASH: StringName = &"stash"

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
var climate: ClimateState = null
## The buried stacks' item ids in order, comma-joined: the host's, and on a client the host's last
## word.
var buried: String = ""
## Host: the stacks themselves (no weight limit: the sand carries them).
var contents: Inventory = Inventory.new()

var interactable: FoodPoint = null
var _terrain: GridTerrain = null
var _cell: Vector2i = Vector2i.ZERO
var _drawn: String = "-"


func _init() -> void:
	contents.name = &"Contents"
	var deep := contents.tuning.duplicate() as CraftingTuning
	deep.weight_limit = INF
	contents.tuning = deep
	contents.slots.clear()
	for index: int in maxi(tuning.pit_stacks, 1):
		contents.slots.append(InventorySlot.new())
	add_child(contents)


func _ready() -> void:
	z_index = DecorView.FLAT_Z
	interactable = FoodPoint.new()
	interactable.priority = POINT_PRIORITY
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)
	_shade(true)


func _exit_tree() -> void:
	_shade(false)


func attach_sync() -> void:
	add_child(SitePlacer.state_sync(SYNC_NAME, PackedStringArray([".:buried"])))


## The cell it shades, in the session's grid.
func cell() -> Vector2i:
	return _cell


## The buried stacks' item ids, in order.
func buried_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for part: String in buried.split(",", false):
		ids.append(StringName(part))
	return ids


## What `by` would do: bury the stack in their hand (one that may go in, while there is room), else
## dig out what is buried with nothing in hand, else nothing.
func point_prompt(by: Node) -> StringName:
	var player := by as PlayerBody
	if player == null or player.downed or player.captive or player.meters.dead:
		return &""
	if _buriable(player):
		return PROMPT_PUT
	return PROMPT_TAKE if ToolVerbs.held_item(player) == null and not buried.is_empty() else &""


func point_hold(_by: Node) -> float:
	return 0.0


## The prompt names the stack in hand, or the first buried one and how many more lie under it.
func prompt_target(by: Node, locale: String) -> String:
	var player := by as PlayerBody
	if player != null and _buriable(player):
		var held: ItemData = ToolVerbs.held_item(player)
		# fruta-roja: an unnamed plant shows its run's look.
		return PlantLooks.shown_name(held, player, locale) if held != null else ""
	var ids := buried_ids()
	if ids.is_empty():
		return ""
	var first := GameState.content.get_entry(&"items", ids[0]) as ItemData
	var name_text: String = PlantLooks.shown_name(first, self, locale) if first != null else String(ids[0])
	return name_text if ids.size() == 1 else "%s +%d" % [name_text, ids.size() - 1]


## Host: `player` buries the stack in their hand, whole (a sealed bundle with what is tied in it).
## False, changing nothing, when it cannot go in.
func bury(player: PlayerBody) -> bool:
	if not _buriable(player):
		return false
	var index: int = ToolVerbs.held_slot(player)
	var stack: InventorySlot = player.inventory.slots[index]
	var moved: bool = false
	if not stack.bundle.is_empty():
		moved = contents.add_bundle(stack.item_id, stack.bundle)
		if moved:
			# Whole, as the locker takes one: `take_stack` leaves a sealed bundle where it is.
			stack.clear()
			player.inventory.changed.emit()
	else:
		var keeps: bool = player.inventory.spoils(stack.item_id)
		var count: int = stack.count
		var target: int = _free_slot()
		if target < 0:
			return false
		var into := contents.slots[target]
		into.item_id = stack.item_id
		into.count = count
		into.uses_left = stack.uses_left
		into.spoil_left_s = stack.spoil_left_s if keeps else -1.0
		player.inventory.take_from_slot(index, count)
		contents.changed.emit()
		moved = true
	if moved:
		_publish()
	return moved


## Host: `player` digs out every buried stack that fits in their bags; what does not fit stays.
## Returns how many stacks came out whole.
func dig_out(player: PlayerBody) -> int:
	if player == null:
		return 0
	var whole: int = 0
	for slot: InventorySlot in contents.slots:
		if slot.is_empty():
			continue
		if not slot.bundle.is_empty():
			if player.inventory.add_bundle(slot.item_id, slot.bundle):
				slot.clear()
				whole += 1
			continue
		var keeps: bool = contents.spoils(slot.item_id)
		var moved: int = player.inventory.add(slot.item_id, slot.count, slot.uses_left, slot.spoil_left_s if keeps else -1.0)
		if moved >= slot.count:
			slot.clear()
			whole += 1
		elif moved > 0:
			slot.count -= moved
	contents.changed.emit()
	_publish()
	return whole


## Host (la-marea-viva): the king tide floods the pit and takes every buried stack but one that floats
## (lo-armado-cumple: a tied bundle, a cooler). Returns how many stacks it took.
func wash_away() -> int:
	var taken: int = 0
	for slot: InventorySlot in contents.slots:
		if slot.is_empty():
			continue
		var item: ItemData = contents.item_for(slot.item_id)
		if item == null or not item.floats:
			slot.clear()
			taken += 1
	if taken > 0:
		contents.changed.emit()
		_publish()
	return taken


## Host: `delta` seconds pass: buried food turns at the pace it turns carried.
func advance(delta: float) -> void:
	contents.spoil(delta)


func _physics_process(delta: float) -> void:
	if is_inside_tree() and multiplayer.is_server():
		advance(delta)
	if buried != _drawn:
		_drawn = buried
		queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, LOOK_STASH if not buried.is_empty() else LOOK_OPEN, ART_FOOT_PX)


# Whether the stack in `player`'s hand may be buried now: something that is not a keepsake or the
# secret's (what a bundle refuses), while there is room. Room is read from the buried ids, which a
# client has too (its own `contents` stay empty).
func _buriable(player: PlayerBody) -> bool:
	if player == null or buried_ids().size() >= contents.slots.size():
		return false
	var index: int = ToolVerbs.held_slot(player)
	if index == ToolVerbs.NO_SLOT or index >= player.inventory.slots.size():
		return false
	var stack: InventorySlot = player.inventory.slots[index]
	if stack.is_empty():
		return false
	var item := player.inventory.item_for(stack.item_id)
	if item == null:
		return false
	for tag: DataEnums.ItemTag in Jaba.tuning().refused_tags:
		if item.tags.has(tag):
			return false
	return true


func _free_slot() -> int:
	for index: int in contents.slots.size():
		if contents.slots[index].is_empty():
			return index
	return -1


# Host: the buried ids every peer reads.
func _publish() -> void:
	var ids: PackedStringArray = PackedStringArray()
	for slot: InventorySlot in contents.slots:
		if not slot.is_empty():
			ids.append(String(slot.item_id))
	buried = ",".join(ids)


# Starts (`on`) or stops shading its cell in the session's terrain, on every peer.
func _shade(on: bool) -> void:
	if on:
		var session := CoopSession.of(self)
		_terrain = session.terrain as GridTerrain if session != null else null
		if _terrain == null:
			return
		_cell = SitePlacer.cell_at(session.to_local(global_position))
		_terrain.shade_by_structure(_cell, true)
	elif _terrain != null:
		_terrain.shade_by_structure(_cell, false)
		_terrain = null


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not is_inside_tree() or not multiplayer.is_server():
		return
	match point_prompt(player):
		PROMPT_PUT:
			bury(player)
		PROMPT_TAKE:
			dig_out(player)
