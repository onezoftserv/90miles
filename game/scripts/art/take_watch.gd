class_name TakeWatch
extends RefCounted
## las-manos-en-la-obra D9 ("What is won flies to the hands"): what a finished press put in a player's bag,
## so every peer sees it fly from the thing pressed to the hands: water from a well, a catch from its trap, a
## gift from a neighbour. The host asks round `Interactable.use`: the bag before, the bag after. A kind that
## shows its own flight from a better place (a coconut from the crown, a fish out of the water) is left alone.
## Drawing only. (Players are read by name, never typed as PlayerBody: Interactable loads this and loads early.)

const INVENTORY: StringName = &"inventory"
## At most this many kinds fly from one press.
const MOST: int = 3


## What `by` carries now, by item id; empty where this peer is not the host.
static func bag(by: Node) -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	var carried := _inventory(by)
	if carried == null or not by.is_inside_tree() or not by.multiplayer.is_server():
		return counts
	for slot: InventorySlot in carried.slots:
		if slot.count > 0:
			counts[slot.item_id] = counts.get(slot.item_id, 0) + slot.count
	return counts


## Shows what `by` has now and had not in `before` coming from `at` (global pixels). que-se-vea-el-pescao: out of a
## `thing` that knows where each kind lies in it (`put_spot`: a fire's bar, its pot, the rack) it comes from there,
## where it was seen, and not from the thing's foot.
static func show(by: Node, before: Dictionary[StringName, int], at: Vector2, thing: Node = null) -> void:
	if _inventory(by) == null or not by.is_inside_tree() or not by.multiplayer.is_server():
		return
	var session: Node = by
	while session != null and not session.has_method(&"show_take"):
		session = session.get_parent()
	if session == null:
		return
	var shown: int = 0
	var now: Dictionary[StringName, int] = bag(by)
	for id: StringName in now:
		if now[id] <= before.get(id, 0) or shown >= MOST:
			continue
		shown += 1
		if not session.call(&"took_now", id, by):
			var lay: Vector2 = thing.call(&"put_spot", id, 0, now[id] - before.get(id, 0)) if thing != null and thing.has_method(&"put_spot") else at
			session.call(&"show_take", id, lay, by)


static func _inventory(by: Node) -> Inventory:
	return by.get(INVENTORY) as Inventory if by != null and is_instance_valid(by) else null
