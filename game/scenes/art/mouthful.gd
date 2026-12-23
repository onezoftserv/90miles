class_name Mouthful
extends Node2D
## las-manos-en-la-obra D8 (art-pass "Food and drink are seen in the hand"): what a body eats or drinks, in
## its hand. While this peer's own player holds the use (`WorkFx` tells it how far, `told`) the thing goes to
## the mouth on a beat, loses a bite each time and drops crumbs; a drink tips up and drips. A teammate's meal
## is known here only when it is done (the host tells nobody of the hold), so theirs shows its last bite, from
## what left their synced bag. Drawing only.

const EAT: ItemUseData.UseAction = ItemUseData.UseAction.EAT
const DRINK: ItemUseData.UseAction = ItemUseData.UseAction.DRINK
## Where the thing is held and where the mouth is, from the body, by the way faced (left is right mirrored).
const HELD: Dictionary[Vector2i, Vector2] = {
	Vector2i.RIGHT: Vector2(8.0, -7.0), Vector2i.DOWN: Vector2(4.0, -5.0), Vector2i.UP: Vector2(6.0, -8.0),
}
const MOUTH: Dictionary[Vector2i, Vector2] = {
	Vector2i.RIGHT: Vector2(8.0, -11.0), Vector2i.DOWN: Vector2(1.0, -10.0), Vector2i.UP: Vector2(4.0, -13.0),
}
## Twelfths of a second a lift lasts, and of those the ones at the mouth.
const FPS: float = 12.0
const LIFT_STEPS: int = 6
const AT_MOUTH: int = 3
## Bites a meal shows, and how much of the picture's top each takes, in px.
const BITES: int = 2
const BITE_PX: int = 5
const BITTEN_ROWS: int = 6
const CRUMBS: int = 3
const CRUMB_S: float = 0.34
const FOOD: PackedColorArray = [Color("d9a066"), Color("eec39a"), Color("8f563b")]
const WATER: PackedColorArray = [Color("8fe0f0"), Color("5fcde4"), Color("ffffff")]
## The last bite of a meal that is over, and how long after a bag lost something it may still be it.
const LAST_S: float = 0.5
const WENT_S: float = 0.8

## What is at the mouth (null: nothing) and whether it is drunk.
var item: ItemData = null
var drunk: bool = false
var _told: bool = false
var _share: float = 0.0
var _age_s: float = 0.0
var _last_s: float = 0.0
var _went: ItemData = null
var _went_drunk: bool = false
var _went_s: float = 0.0
var _was_using: bool = false
var _way: Vector2i = Vector2i.DOWN
var _drop: float = 0.0
var _shown: Array = []
var _inventory: Inventory = null
var _bag: Array = []


## This peer's own player is `share` through eating or drinking (`action`) `what` this frame.
func told(what: ItemData, action: ItemUseData.UseAction, share: float) -> void:
	if item != what or _last_s > 0.0:
		_age_s = 0.0
	item = what
	drunk = action == DRINK
	_share = share
	_last_s = 0.0
	_told = true


## The frame of the body's `use` gesture while the meal lasts (0 the thing low, 1 at the mouth), or -1 with none.
func body_frame() -> int:
	return (1 if _at_mouth() else 0) if item != null and _last_s <= 0.0 else -1


func step(delta: float, body: PlayerBody, look: PlayerLook) -> void:
	_watch(body.inventory)
	_went_s = maxf(_went_s - delta, 0.0)
	_age_s += delta
	var using: bool = look.gesture.now == BodyGesture.USE and body_frame() < 0
	if _told:
		_told = false
	elif _last_s > 0.0:
		_last_s -= delta
		if _last_s <= 0.0:
			item = null
	elif item != null:
		# Let go, or finished: a finished one shows its last bite.
		_finish(item, drunk) if _share >= 0.9 else _drop_it()
	elif using and not _was_using and _went_s > 0.0:
		_finish(_went, _went_drunk)
	_was_using = using
	if visible != (item != null):
		visible = item != null
	if item == null:
		return
	_way = Facing.way_of(look.facing_way())
	_drop = look.hands_drop()
	var now: Array = [item, _way, _drop, floori(_age_s * FPS), bites()]
	if now != _shown:
		_shown = now
		queue_redraw()


## Bites gone from it now.
func bites() -> int:
	if drunk:
		return 0
	return BITES if _last_s > 0.0 else mini(floori(_share * (BITES + 1)), BITES)


func _finish(what: ItemData, was_drunk: bool) -> void:
	item = what
	drunk = was_drunk
	_last_s = LAST_S
	_age_s = 0.0
	_went_s = 0.0


func _drop_it() -> void:
	item = null
	_share = 0.0


func _at_mouth() -> bool:
	return _last_s > 0.0 or floori(_age_s * FPS) % LIFT_STEPS >= LIFT_STEPS - AT_MOUTH


# Remembers which thing one eats or drinks last left the bag, or lost a use.
func _watch(inventory: Inventory) -> void:
	if inventory == _inventory:
		return
	if is_instance_valid(_inventory) and _inventory.changed.is_connected(_on_bag_changed):
		_inventory.changed.disconnect(_on_bag_changed)
	_inventory = inventory
	_bag = _slots()
	if inventory != null:
		inventory.changed.connect(_on_bag_changed)


func _slots() -> Array:
	var found: Array = []
	if _inventory != null:
		for slot: InventorySlot in _inventory.slots:
			found.append([slot.item_id, slot.count, slot.uses_left])
	return found


func _on_bag_changed() -> void:
	var now: Array = _slots()
	for index: int in mini(now.size(), _bag.size()):
		var before: Array = _bag[index]
		if before[1] <= 0 or (now[index][0] == before[0] and now[index][1] >= before[1] and now[index][2] >= before[2]):
			continue
		var gone: ItemData = _inventory.item_for(before[0] as StringName)
		if gone == null:
			continue
		for use: ItemUseData in gone.uses:
			if use != null and use.action in [EAT, DRINK]:
				_went = gone
				_went_drunk = use.action == DRINK
				_went_s = WENT_S
				break
	_bag = now


func _draw() -> void:
	if item == null:
		return
	var key: Vector2i = Vector2i.RIGHT if _way.x != 0 else _way
	var mirror := Vector2(-1.0 if _way == Vector2i.LEFT else 1.0, 1.0)
	var low := Vector2(0.0, _drop)
	var mouth: Vector2 = MOUTH[key] * mirror + low
	var icon: Texture2D = PlantLooks.shown_icon(item, self)
	if icon == null:
		return
	var at: Vector2 = mouth if _at_mouth() else HELD[key] * mirror + low
	if _last_s <= 0.0 or _age_s < LAST_S / 2.0:
		_draw_food(icon, at)
	var step_at: int = floori(_age_s * FPS) % LIFT_STEPS - (LIFT_STEPS - AT_MOUTH) if _last_s <= 0.0 else floori(_age_s * FPS)
	if step_at >= 0:
		_draw_crumbs(mouth, step_at)


# The thing at half its picture's size would not read, so it is whole, less its bites; a drink at the mouth
# of a body seen from the side is tipped a quarter turn.
func _draw_food(icon: Texture2D, at: Vector2) -> void:
	var size: Vector2 = icon.get_size()
	var corner: Vector2 = (at - size / 2.0).round()
	if drunk and _at_mouth() and _way.x != 0:
		var tipped := Transform2D(Vector2(0.0, -1.0) if _way.x > 0 else Vector2(0.0, 1.0), Vector2(1.0, 0.0) if _way.x > 0 else Vector2(-1.0, 0.0), at.round())
		draw_set_transform_matrix(tipped)
		draw_texture(icon, (-size / 2.0).round())
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var gone: float = bites() * BITE_PX
	var rows: float = minf(BITTEN_ROWS + 2.0, size.y)
	if gone <= 0.0:
		draw_texture(icon, corner)
		return
	var bitten := Rect2(0.0, 0.0, maxf(size.x - gone - 2.0, 0.0), rows)
	if _way == Vector2i.RIGHT:
		# The side at the mouth is the bitten one.
		bitten.position.x = size.x - bitten.size.x
	draw_texture_rect_region(icon, Rect2(corner + bitten.position, bitten.size), bitten)
	var whole := Rect2(0.0, rows, size.x, size.y - rows)
	draw_texture_rect_region(icon, Rect2(corner + whole.position, whole.size), whole)


func _draw_crumbs(from: Vector2, step_at: int) -> void:
	if float(step_at) / FPS > CRUMB_S:
		return
	var colours: PackedColorArray = WATER if drunk else FOOD
	for index: int in CRUMBS:
		var side: float = float(index) - 1.0
		var at: Vector2 = from + Vector2(side * (2.0 + step_at), 3.0 + step_at * step_at * 0.7 + index % 2)
		draw_rect(Rect2(at.round(), Vector2.ONE if index == 1 else Vector2(1.0, 2.0) if drunk else Vector2(2.0, 1.0)), colours[index])
