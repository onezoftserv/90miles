class_name Caldero
extends Node2D
## The pot on a fire (caldero, crafting-inventory "The pot"): every fire carries one of these as its
## child. A player with the pot in their hand sets it on a lit fire; then each press with an
## ingredient in hand puts one unit of it in, up to the table's most; with two or more in and an
## empty hand (or a full pot) a hold cooks, and the dish the table reads from the mix's cook tags
## goes to the cook. With an empty hand and less than a cook in it, or once the fire is out, the pot
## comes back with whatever raw was still in it (a raft's stove that whoever holds something can light
## is lit with the pot on it: lo-que-dice-la-mar). A fire that leaves nothing spills it on the ground
## when it goes. una-lata-un-caldero: what went in can come back out whole, so what it leaves (the empty
## can, the conch's shell) comes with the dish and not before.
## Host state; `mounted`, `stew` and `spoiled` reach every client through the fire's pot synchronizer
## (`sync_for`). It draws itself over the fire.
## agua-dulce (crafting-inventory "Distilling seawater"): with the table's distil item (a plastic jug)
## in hand at the empty pot on a fire that is `hot` (more than the table's distil burn left), a hold
## of the table's distil time gives one still cup and takes that burn off the fire (`burn_off` on the
## fire or the raft's stove). `hot` is the host's, synced with the rest, so every prompt agrees.

const NODE_NAME: StringName = &"Caldero"
const SYNC_NAME: StringName = &"CalderoSync"
const PROMPT_SET: StringName = &"caldero_set"
const PROMPT_ADD: StringName = &"caldero_add"
const PROMPT_COOK: StringName = &"caldero_cook"
const PROMPT_TAKE: StringName = &"caldero_take"
const PROMPT_DISTIL: StringName = &"caldero_distil"
## Above the fire's Feed point (1) and its put-out (0): the pot asks only when the hand says so.
const POINT_PRIORITY: int = 2
const SEPARATOR: String = ","
## art-objetos: its look on the fire: `empty`, then `broth_1` to `broth_3` as more goes in.
const ART: SpriteFrames = preload("res://assets/art/structures/caldero_frames.tres")
const ART_FOOT_PX: float = -6.0
## Its middle and its mouth, from the fire's own point.
const MIDDLE_PX: Vector2 = Vector2(0.0, -13.0)
const MOUTH_PX: Vector2 = Vector2(0.0, -18.0)

var table: CalderoTable = null
## The pot stands on this fire.
var mounted: bool = false
## The ids in the pot, in the order they went in, joined by commas.
var stew: String = ""
## Something podrido went in: whatever the mix, it comes out bad.
var spoiled: bool = false
## The fire under it has more than the table's distil burn left (the host's, synced).
var hot: bool = false
# Host: the freshness each unit in the pot had left (below 0: an item that does not spoil), and the
# uses a unit taken as one use stands for (0: a whole unit).
var _fresh: Array[float] = []

var interactable: FoodPoint = null
var _drawn: Array = []
# de-la-mano-al-sitio: whether it is seen on the fire, and how many things in it.
var _seen_on: bool = false
var _seen_in: int = 0
## la-candela-viva: the flames round it, its bubbles and its steam.
var _boil: PotBoil = null


## The pot of `fire`: the one it has, else a new one added to it.
static func attach_to(fire: Node2D) -> Caldero:
	var found := fire.get_node_or_null(NodePath(NODE_NAME)) as Caldero
	if found != null:
		return found
	var pot := Caldero.new()
	pot.name = NODE_NAME
	fire.add_child(pot)
	return pot


## The synchronizer a spawned fire adds beside its own: the pot's state from the host, with the
## spawn and on each change. Its root is the fire, so it travels with the fire's spawn.
static func sync_for() -> MultiplayerSynchronizer:
	var prefix: String = String(NODE_NAME)
	return SitePlacer.state_sync(SYNC_NAME, PackedStringArray([prefix + ":mounted", prefix + ":stew", prefix + ":spoiled", prefix + ":hot"]))


func _ready() -> void:
	add_to_group(FoodPoint.COOKING_GROUP)
	table = CalderoTable.standard()
	interactable = FoodPoint.new()
	interactable.priority = POINT_PRIORITY
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)
	# A camp fire burns low by the end (`low`) and is wide; the raft's stove is not.
	_boil = PotBoil.round_pot(self, Vector2(0.0, ART_FOOT_PX - 1.0), get_parent() != null and get_parent().get(&"low") != null)


## The ids in the pot.
func ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for part: String in stew.split(SEPARATOR, false):
		found.append(StringName(part))
	return found


## Whether the fire under the pot burns.
func fire_lit() -> bool:
	var fire := get_parent()
	return fire != null and fire.get(&"lit") == true


## a-la-brasa: whether something roasts on the fire's sticks (then the pot cannot go on). Found by
## name, untyped: the sticks' script reads this one back.
func sticks_busy() -> bool:
	var fire := get_parent()
	var sticks: Node = fire.get_node_or_null(^"Asador") if fire != null else null
	return sticks != null and int(sticks.get(&"count")) > 0


## The dish the pot would give now.
func dish_id() -> StringName:
	return table.dish_for(ids(), spoiled, _item)


## What `by` would do (see the class notes); "" offers nothing, so the fire's own points answer.
func point_prompt(by: Node) -> StringName:
	var player := by as PlayerBody
	if player == null or table == null or player.downed or player.captive or player.meters.dead:
		return &""
	var held: ItemData = ToolVerbs.held_item(player)
	if not mounted:
		return PROMPT_SET if fire_lit() and held != null and held.id == table.pot_item_id and not sticks_busy() else &""
	if not fire_lit():
		return &"" if held != null and _can_be_lit_by(player) else PROMPT_TAKE
	var count: int = ids().size()
	if count == 0 and held != null and held.id == table.distil_item_id:
		return PROMPT_DISTIL if hot else &""
	var can_add: bool = held != null and count < table.max_ingredients and table.is_ingredient(held)
	if can_add:
		return PROMPT_ADD
	if count >= table.min_ingredients and (held == null or count >= table.max_ingredients):
		return PROMPT_COOK
	return PROMPT_TAKE if held == null else &""


# lo-que-dice-la-mar: the raft's stove is lit under its pot by who carries what it takes; asked by name.
func _can_be_lit_by(player: PlayerBody) -> bool:
	var fire := get_parent()
	return fire != null and fire.has_method(&"can_light") and fire.call(&"can_light", player) == true


func point_hold(by: Node) -> float:
	match point_prompt(by):
		PROMPT_COOK:
			return table.cook_hold_s
		PROMPT_DISTIL:
			return table.distil_hold_s
	return 0.0


func prompt_target(by: Node, locale: String) -> String:
	var named: ItemData = null
	match point_prompt(by):
		PROMPT_SET, PROMPT_ADD:
			named = ToolVerbs.held_item(by)
		PROMPT_COOK:
			named = _item(dish_id())
		PROMPT_DISTIL:
			named = _item(table.distil_cup_id)
	return named.get_display_name(locale) if named != null else ""


## Host: `player` sets the pot in their hand on the fire.
func mount(player: PlayerBody) -> bool:
	if point_prompt(player) != PROMPT_SET or player.inventory.take_from_slot(ToolVerbs.held_slot(player), 1) < 1:
		return false
	mounted = true
	PutFly.tell(self, player, table.pot_item_id, 0)
	return true


## lo-que-dice-la-tarjeta: the tool `by` is missing to open what they would put in (the can), or NONE; the
## prompt says it (InteractPrompt.tool_lines).
func missing_tool(by: Node) -> DataEnums.Capability:
	return ItemUser.missing_opener(ToolVerbs.held_item(by), by as PlayerBody) if point_prompt(by) == PROMPT_ADD else DataEnums.Capability.NONE


## Host: one unit of what `player` has in hand goes in (one use of an item with uses: a swig of rum),
## opened with what opens it in the hand. What it leaves comes when it is cooked (`cook`).
func add_from(player: PlayerBody) -> bool:
	if point_prompt(player) != PROMPT_ADD or missing_tool(player) != DataEnums.Capability.NONE:
		return false
	var index: int = ToolVerbs.held_slot(player)
	var slot := player.inventory.slots[index]
	var item := player.inventory.item_for(slot.item_id)
	if Spoilage.state(item, slot) == Spoilage.State.PODRIDO:
		spoiled = true
	_fresh.append(slot.spoil_left_s if item.spoil_s > 0.0 else -1.0)
	PutFly.tell(self, player, item.id, ids().size())
	stew = SEPARATOR.join(PackedStringArray(ids() + ([item.id] as Array[StringName])))
	return ItemUser.hand_over_one(player, index, not table.keeps_remainder(item))


## Host: `player` cooks what is in the pot: the dish and what the food leaves (the empty can) go to
## them (what they cannot carry lies by the fire) and the pot is empty, still on the fire.
func cook(player: PlayerBody) -> bool:
	if point_prompt(player) != PROMPT_COOK:
		return false
	var mix: Array[StringName] = ids()
	var dish: StringName = table.dish_for(mix, spoiled, _item)
	var units: int = table.units_for(mix, spoiled, _item)
	_empty()
	var got: int = player.inventory.add(dish, units)
	if got < units:
		_lay(dish, units - got)
	table.give_remainders(mix, player.inventory, _item)
	return true


## Host: `player` distils: the fire loses the table's distil burn and they get one still cup (it
## lies by the fire when it does not fit). The jug stays in hand. False, spending nothing, when the
## pot does not offer it or the fire has cooled meanwhile.
func distil(player: PlayerBody) -> bool:
	if point_prompt(player) != PROMPT_DISTIL:
		return false
	var fire := get_parent()
	if fire == null or not fire.has_method(&"burn_off") or fire.call(&"burn_off", table.distil_burn_s) != true:
		return false
	hot = is_hot()
	if player.inventory.add(table.distil_cup_id, 1) < 1:
		_lay(table.distil_cup_id, 1)
	return true


## Host: whether the fire under it burns with more than the table's distil burn left.
func is_hot() -> bool:
	if table == null or not fire_lit():
		return false
	var left: Variant = get_parent().get(&"burn_left_s")
	return (left is float or left is int) and float(left) > table.distil_burn_s


## Host: `player` takes back what is raw in the pot and, once it is empty, the pot. What does not
## fit stays where it is.
func take_back(player: PlayerBody) -> bool:
	if point_prompt(player) != PROMPT_TAKE:
		return false
	var left: Array[StringName] = []
	var left_fresh: Array[float] = []
	var mix: Array[StringName] = ids()
	for index: int in mix.size():
		var fresh: float = _fresh[index] if index < _fresh.size() else -1.0
		if _give(player, mix[index], fresh) < 1:
			left.append(mix[index])
			left_fresh.append(fresh)
	stew = SEPARATOR.join(PackedStringArray(left))
	_fresh = left_fresh
	if left.is_empty():
		spoiled = false
		if player.inventory.add(table.pot_item_id, 1) == 1:
			mounted = false
	return true


## Host: the fire is going for good (a fogatica leaves nothing): the pot and what was in it lie
## where it stood. Outside a session there is nowhere to lay them.
func spill() -> void:
	if not mounted:
		return
	var mix: Array[StringName] = ids()
	for index: int in mix.size():
		_lay(mix[index], 1, _fresh[index] if index < _fresh.size() else -1.0, true)
	_lay(table.pot_item_id, 1)
	_empty()
	mounted = false


## Host (fogon-a-bordo): the freshness each unit in the pot had left, in order (see `_fresh`).
func fresh_list() -> Array[float]:
	return _fresh.duplicate()


## Host (fogon-a-bordo): the pot as a crossing left it: on its stove or not, what is in it, whether
## something podrido went in, and each unit's freshness. A stew longer than the pot takes is cut.
func restore(is_mounted: bool, ids_in: Array[StringName], is_spoiled: bool, fresh: Array[float]) -> void:
	var kept: Array[StringName] = ids_in.slice(0, table.max_ingredients if table != null else ids_in.size())
	mounted = is_mounted
	stew = SEPARATOR.join(PackedStringArray(kept)) if mounted else ""
	spoiled = is_spoiled and mounted and not kept.is_empty()
	_fresh = fresh.slice(0, kept.size()) if mounted else ([] as Array[float])


## Host (fogon-a-bordo): `count` of `id` lie where the pot stands (see `_lay`).
func lay(id: StringName, count: int) -> void:
	_lay(id, count)


func _physics_process(_delta: float) -> void:
	if multiplayer.is_server():
		hot = is_hot()
	# de-la-mano-al-sitio: what is on its way from somebody's hands is not seen on the fire, or in it, yet.
	_seen_on = mounted and PutFly.landed(self, table.pot_item_id, 1) > 0
	_seen_in = PutFly.landed(self, &"", ids().size())
	var now: Array = [_seen_on, _seen_in]
	if now != _drawn:
		_drawn = now
		queue_redraw()
	_boil.show_state(_seen_on and _fire_seen_lit(), mini(_seen_in, 1), _fire_low())


# de-la-mano-al-sitio: whether what is under it is seen to burn: a stove just lit waits for its wood.
func _fire_seen_lit() -> bool:
	var fire := get_parent()
	return fire.call(&"seen_lit") if fire != null and fire.has_method(&"seen_lit") else fire_lit()


# Whether the camp fire under it is seen burning low: near its end, or in a rain that will put it out (FireLook,
# found by name, untyped: the fire's scripts read this one back).
func _fire_low() -> bool:
	var look: Node = get_parent().get_node_or_null(^"Look") if get_parent() != null else null
	var flames: Node = look.get(&"flames") as Node if look != null else null
	return flames != null and flames.call(&"picture") == &"flame_low"


## de-la-mano-al-sitio: what goes into the pot goes in at its mouth; the pot itself stands on the fire.
func put_spot(id: StringName, _had: int, _count: int) -> Vector2:
	return global_position + (MIDDLE_PX if id == table.pot_item_id else MOUTH_PX)


## que-se-vea-el-pescao: where the pot is drawn, round the fire's own point; and whether one is there.
func picture_rect() -> Rect2:
	return PropLook.rect_of(ART, &"empty", ART_FOOT_PX)


func holds() -> bool:
	return mounted


func _draw() -> void:
	if not _seen_on:
		return
	PropLook.draw(self, ART, look_for(_seen_in), ART_FOOT_PX)


## art-objetos: the pot's look for what is in it.
func look() -> StringName:
	return look_for(ids().size())


## The pot's look with `count` things in it.
static func look_for(count: int) -> StringName:
	return &"empty" if count <= 0 else StringName("broth_%d" % mini(count, 3))


func _empty() -> void:
	stew = ""
	spoiled = false
	_fresh = []


# One unit of `id` back to `player` as it went in: its freshness, and for an item with uses the one
# use it gave. Returns how many fit.
func _give(player: PlayerBody, id: StringName, fresh: float) -> int:
	var item := _item(id)
	if item == null:
		return 1
	return player.inventory.add(id, 1, 1 if item.durability > 1 else -1, fresh)


# Lays `count` of `id` where the pot stands, through the session above it. (Found by what it can do,
# never named: the session's scene loads the scenes whose looks read a fire, and so this script.)
# `raw` lies as it went in: `fresh` seconds left, and one use of an item with uses (see `_give`).
func _lay(id: StringName, count: int, fresh: float = -1.0, raw: bool = false) -> void:
	var above: Node = get_parent()
	while above != null and not above.has_method(&"spawn_pickup"):
		above = above.get_parent()
	var frame := above as Node2D
	if frame != null and count > 0:
		var lying: Node = frame.call(&"spawn_pickup", id, count, frame.to_local(global_position))
		var item := _item(id)
		if lying != null and raw and item != null:
			lying.set(&"spoil_left_s", fresh)
			lying.set(&"uses_left", 1 if item.durability > 1 else -1)


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not is_inside_tree() or not multiplayer.is_server():
		return
	match point_prompt(player):
		PROMPT_SET:
			mount(player)
		PROMPT_ADD:
			add_from(player)
		PROMPT_COOK:
			cook(player)
		PROMPT_TAKE:
			take_back(player)
		PROMPT_DISTIL:
			distil(player)
