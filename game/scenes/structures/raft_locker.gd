class_name RaftLocker
extends Node2D
## El cajón (el-cajon): the locker nailed to a raft that has the cajón fitting, a shared stash that
## crosses with the raft. The raft keeps it as its child `Cajon`, at the same path on every peer, on
## the land beside the raft's work point. A tap on it opens the locker panel on the HUD of the
## player who tapped (`InteractPrompt.cajon_pressed`); what they choose there is an intent to the
## host (`CoopSession.cajon_put`, `cajon_take`). The host holds the stacks (`contents`, an Inventory
## with no weight limit and the fitting's number of slots); food in it keeps turning at the pace it
## turns carried, a sealed bundle in it at the bundle's pace. The host sends the stacks to every
## client when they change. When the raft launches the host takes the stacks off it for the
## crossing (`unload`); if the raft is lost at sea, they are lost with it.

const NODE_NAME: StringName = &"Cajon"
const INTERACTABLE_NAME: StringName = &"Interactable"
const PROMPT_ID: StringName = &"cajon_open"
const HOST_ID: int = 1
## A locker holds at most this many stacks, whatever a fitting or a message says.
const MAX_SLOTS: int = 12
## Its mouth under the lid, from its foot.
const MOUTH_PX: Vector2 = Vector2(0.0, -14.0)

var tuning: RaftBaseTuning = RaftBaseTuning.standard()
## The stacks: the host's, and on a client the host's last word.
var contents: Inventory = Inventory.new()
var interactable: Interactable = Interactable.new()
# Host: the stacks as last sent, and seconds to the next check.
var _sent: Array = []
var _check_in_s: float = 0.0


func _init() -> void:
	name = NODE_NAME
	contents.name = &"Contents"
	# No weight limit: a box on a raft is not a back. Its own copy, so no player's limit moves.
	var heavy := contents.tuning.duplicate() as CraftingTuning
	heavy.weight_limit = INF
	contents.tuning = heavy
	contents.slots.clear()
	add_child(contents)
	interactable.name = INTERACTABLE_NAME
	interactable.prompt_id = PROMPT_ID
	interactable.hold_time_s = 0.0
	add_child(interactable)
	# Its look (StructureArt.locker_frame): shut, lid lifted, or thrown back on a full box.
	add_child(StructureLook.create())


## Sets the locker to `count` slots (at most MAX_SLOTS). Grows empty; a smaller count drops the
## last slots and what is in them.
func set_slots(count: int) -> void:
	var wanted: int = clampi(count, 0, MAX_SLOTS)
	while contents.slots.size() < wanted:
		contents.slots.append(InventorySlot.new())
	if contents.slots.size() > wanted:
		contents.slots.resize(wanted)
	contents.changed.emit()


func slot_count() -> int:
	return contents.slots.size()


## How many slots hold something.
func used() -> int:
	var count: int = 0
	for slot: InventorySlot in contents.slots:
		if not slot.is_empty():
			count += 1
	return count


## "el cajón 2/6", for the prompt.
func prompt_target(_by: Node, locale: String) -> String:
	return HudText.load_default().line(&"cajon_target", locale) % [used(), slot_count()]


## Whether the stack in `inventory`'s slot `index` may go in: something, not a keepsake or the
## secret's item (tuning's refused tags).
func accepts(inventory: Inventory, index: int) -> bool:
	if inventory == null or index < 0 or index >= inventory.slots.size() or inventory.slots[index].is_empty():
		return false
	var item := inventory.item_for(inventory.slots[index].item_id)
	if item == null:
		return false
	for tag: DataEnums.ItemTag in tuning.refused_tags:
		if item.tags.has(tag):
			return false
	return true


## Host: the stack in `player`'s slot `index` goes in, as much of it as fits (whole, with its uses
## and freshness; a sealed bundle whole, with what is tied up in it). Returns how many units went.
func put_from(player: PlayerBody, index: int) -> int:
	if player == null or not accepts(player.inventory, index):
		return 0
	var slot: InventorySlot = player.inventory.slots[index]
	var id: StringName = slot.item_id
	var before: int = used()
	var moved: int = 0
	if not slot.bundle.is_empty():
		if contents.add_bundle(slot.item_id, slot.bundle):
			_clear(player.inventory, index)
			moved = 1
	else:
		var spoils: bool = player.inventory.spoils(slot.item_id)
		moved = contents.add(slot.item_id, slot.count, slot.uses_left, slot.spoil_left_s if spoils else -1.0)
		if moved > 0:
			player.inventory.take_from_slot(index, moved)
	if moved > 0:
		PutFly.tell(self, player, id, before, moved)
		push_now()
	return moved


## Host: the stack in the locker's slot `index` goes to `player`, as much of it as they can carry.
## Returns how many units came out.
func take_to(player: PlayerBody, index: int) -> int:
	if player == null or index < 0 or index >= contents.slots.size() or contents.slots[index].is_empty():
		return 0
	var slot: InventorySlot = contents.slots[index]
	var moved: int = 0
	if not slot.bundle.is_empty():
		if player.inventory.add_bundle(slot.item_id, slot.bundle):
			_clear(contents, index)
			moved = 1
	else:
		var spoils: bool = contents.spoils(slot.item_id)
		moved = player.inventory.add(slot.item_id, slot.count, slot.uses_left, slot.spoil_left_s if spoils else -1.0)
		if moved > 0:
			contents.take_from_slot(index, moved)
	if moved > 0:
		push_now()
	return moved


## que-no-canse: whether any of the stack in the locker's slot `index` would go into `player`'s bag now, as `take_to`
## decides it. Changes nothing, and a client asks it of its own copies.
func gives(player: PlayerBody, index: int) -> bool:
	if player == null or index < 0 or index >= contents.slots.size() or contents.slots[index].is_empty():
		return false
	var slot: InventorySlot = contents.slots[index]
	return player.inventory.room_for(slot.item_id, contents.heft_of(slot.bundle)) == Inventory.Room.ROOM_OK


## Host: every stack comes out, for the crossing (as they are: counts, uses, freshness, bundles).
## coop-run-steady: the raft is launching and every client lets its raft go on the departure, which
## reached them first; a message sent now could land after their raft was freed (an engine error
## there), so the emptied locker is not sent.
func unload() -> Array[InventorySlot]:
	var out: Array[InventorySlot] = []
	for index: int in contents.slots.size():
		var slot: InventorySlot = contents.slots[index]
		if slot.is_empty():
			continue
		var stack: InventorySlot = slot.copy()
		stack.bundle = slot.bundle.duplicate()
		out.append(stack)
		slot.clear()
	contents.changed.emit()
	_sent = contents.to_net()
	return out


## Host: `stacks` go in, one slot each, as they are; what finds no slot is lost. Returns how many
## stacks went in.
func load_stacks(stacks: Array[InventorySlot]) -> int:
	var placed: int = 0
	for stack: InventorySlot in stacks:
		if stack == null or stack.is_empty():
			continue
		for slot: InventorySlot in contents.slots:
			if slot.is_empty():
				slot.item_id = stack.item_id
				slot.count = stack.count
				slot.uses_left = stack.uses_left
				slot.spoil_left_s = stack.spoil_left_s
				slot.bundle = stack.bundle.duplicate()
				placed += 1
				break
	contents.changed.emit()
	push_now()
	return placed


## Host: sends the stacks to every client now.
func push_now() -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	_sent = contents.to_net()
	_check_in_s = tuning.push_every_s
	var raft := get_parent() as Raft
	if raft != null:
		for peer: int in raft.run_peers():
			raft.receive_locker.rpc_id(peer, slot_count(), _sent)


## Host: sends the stacks to `peer` alone (a joiner, or a client whose raft appeared late).
func send_to(peer: int) -> void:
	var raft := get_parent() as Raft
	if raft != null and is_inside_tree() and multiplayer.is_server():
		raft.receive_locker.rpc_id(peer, slot_count(), contents.to_net())


## Clients: the host's stacks, as the raft relays them (Raft.receive_locker checks the sender; the
## RPC goes to the raft, which every peer has, so it never lands before this node exists). A
## malformed entry leaves its slot empty (Inventory.from_net).
func receive_contents(count: int, state: Array) -> void:
	if count != slot_count():
		set_slots(count)
	contents.from_net(state.slice(0, MAX_SLOTS))


## Host: `delta` seconds pass: the food in it turns as it would carried, and a change reaches the
## clients within the tuning's check.
func advance(delta: float) -> void:
	contents.spoil(delta)
	_check_in_s -= delta
	if _check_in_s > 0.0:
		return
	_check_in_s = tuning.push_every_s
	if contents.to_net() != _sent:
		push_now()


func _physics_process(delta: float) -> void:
	if is_inside_tree() and multiplayer.is_server():
		advance(delta)


## que-se-vea-el-pescao: what is stowed goes in at the box's mouth, whoever stands before it (PutFly).
func put_spot(_id: StringName, _had: int, _count: int) -> Vector2:
	return global_position + MOUTH_PX


# A sealed bundle left whole: its slot is empty now.
static func _clear(inventory: Inventory, index: int) -> void:
	inventory.slots[index].clear()
	inventory.changed.emit()

