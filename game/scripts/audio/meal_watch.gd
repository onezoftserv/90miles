class_name MealWatch
extends RefCounted
## al-lado: what has just gone out of the players' bags that is eaten, drunk or put on a wound. Nobody is told what a
## friend used, but every peer holds every bag: a friend who is better all at once, beside a bag that has just lost a
## can of food, has eaten it. Reads only.

## Seconds a thing that went may still be the meal somebody is seen to have had.
var keep_s: float = 0.3
## The uses (ItemUseData.UseAction) that are a meal, a drink or a cure.
var actions: Array[int] = []


## One thing that went from `peer`'s bag at `at_s`.
class Went:
	extends RefCounted
	var peer: int = 0
	var id: StringName = &""
	var item: ItemData = null
	var at_s: float = 0.0


# By peer: how many of each item they held, and the uses left in them, at the last look.
var _held: Dictionary[int, Dictionary] = {}
var _went: Array[Went] = []
# What was handed or thrown to somebody, and is not seen to go from the bag yet.
var _given: Array[Went] = []


## One look at `peer`'s `bag`. The first only learns what is in it.
func look(peer: int, bag: Inventory, now_s: float) -> void:
	for list: Array[Went] in [_went, _given]:
		while not list.is_empty() and now_s - list[0].at_s > keep_s:
			list.pop_front()
	if bag == null:
		return
	# Added up by item: a thing put in another pocket has not gone.
	var now: Dictionary = {}
	for slot: InventorySlot in bag.slots:
		if not slot.is_empty():
			now[slot.item_id] = (now.get(slot.item_id, Vector2i.ZERO) as Vector2i) + Vector2i(slot.count, slot.uses_left)
	var was: Dictionary = _held.get(peer, now)
	_held[peer] = now
	if was == now:
		return
	for id: StringName in was:
		var left: Vector2i = now.get(id, Vector2i.ZERO)
		if (left.x >= (was[id] as Vector2i).x and left.y >= (was[id] as Vector2i).y) or _strike(_given, peer, id):
			continue
		var item: ItemData = bag.item_for(id)
		if item != null and item.uses.any(func(use: ItemUseData) -> bool: return use != null and actions.has(int(use.action))):
			var gone := Went.new()
			gone.peer = peer
			gone.id = id
			gone.item = item
			gone.at_s = now_s
			_went.append(gone)


## `peer` gave one `id` away: it is nobody's meal, whether this or the bag is told first.
func give(peer: int, id: StringName, now_s: float) -> void:
	if _strike(_went, peer, id):
		return
	var given := Went.new()
	given.peer = peer
	given.id = id
	given.at_s = now_s
	_given.append(given)


# Whether `list` has one `id` of `peer`'s; it is taken out of it.
func _strike(list: Array[Went], peer: int, id: StringName) -> bool:
	for one: Went in list:
		if one.peer == peer and one.id == id:
			list.erase(one)
			return true
	return false


## What `peer` has just used of their own, or null. It is theirs then, and nobody else's meal.
func take(peer: int) -> Went:
	for gone: Went in _went:
		if gone.peer == peer:
			_went.erase(gone)
			return gone
	return null


## What one of `givers` has just used, or null: whoever feeds or bandages a friend spends their own.
func take_from(givers: Array[int]) -> Went:
	for gone: Went in _went:
		if givers.has(gone.peer):
			_went.erase(gone)
			return gone
	return null


## The use of `item` that was made: the one that heals when a wound was `cured`, else the one that feeds.
func use_of(item: ItemData, cured: bool) -> int:
	var first: int = -1
	for use: ItemUseData in item.uses:
		if use == null or not actions.has(int(use.action)):
			continue
		if first < 0:
			first = int(use.action)
		if (use.action == ItemUseData.UseAction.APPLY) == cured:
			return int(use.action)
	return first


func keep_only(peers: Array[int]) -> void:
	for peer: int in _held.keys():
		if not peers.has(peer):
			_held.erase(peer)
