class_name CrossingStove
extends RefCounted
## fogon-a-bordo (crossing "The fogón at sea"): the tin stove of a raft fitted with the fogón, on the
## crossing's deck. What the beached stove had when the route started comes aboard (`seed`, from
## RaftStove.to_sea): a stove lit then keeps burning, its burn time still counting, and the pot on
## it keeps its stew. A rider aboard holds interact at the stove's point to eat a portion straight
## from the pot: the first one cooks the stew (the pot's own table, so the dish is the one the beach
## would give) and needs the stove lit; the other portions wait in the pot, warm or not, for anyone
## aboard. A portion is the dish's own food plus a little morale; nothing goes into an inventory, so
## the crossing's "items cannot be used at sea" rule is untouched apart from this one pot. The
## squall douses the stove (no relighting at sea); a broken raft takes it down. What is left lands
## with the beached raft (`to_land`, through the CrossingResult). One rider does all of it alone.
## The host owns the state; clients hold what it sent in the play state ("stove") and draw it.

const POINT_NAME: StringName = &"Fogon"
const ROW_SIZE: int = 9

var tuning: RaftBaseTuning = RaftBaseTuning.standard()
var table: CalderoTable = CalderoTable.standard()
## The deck carries a stove: a raft with the fogón fitting.
var aboard: bool = false
var lit: bool = false
## Host: seconds of burning left.
var burn_left_s: float = 0.0
## The pot stands on it, and its raw stew in the order it went in.
var mounted: bool = false
var ids: Array[StringName] = []
var spoiled: bool = false
## Host: each raw unit's freshness, as the pot keeps it (Caldero._fresh).
var fresh: Array[float] = []
## A stew cooked at sea: the dish and the portions still in the pot.
var dish: StringName = &""
var portions: int = 0
## When the squall doused it, and when a portion was last eaten and by whom (crossing time; −1, 0).
var doused_at_s: float = -1.0
var eaten_at_s: float = -1.0
var eater: int = 0
var point: StovePoint = null


## Every peer: a raft's deck with the fogón fitting gets its stove and point (cold and empty until
## the host seeds it). Again on a client once the plan brings the fittings; once only.
func setup(crossing: Crossing) -> void:
	if aboard or crossing.is_board_route() or not crossing.integrity.has_integrity() or crossing.route.vessel != DataEnums.Vessel.RAFT:
		return
	if not VesselFittings.has_flag(crossing.fittings, ModifierData.Stat.VESSEL_STOVE):
		return
	aboard = true
	point = StovePoint.new()
	point.name = POINT_NAME
	point.crossing = crossing
	point.stove = self
	point.priority = tuning.sea_point_priority
	point.hold_time_s = tuning.sea_eat_hold_s
	point.position = crossing.deck_center() + tuning.sea_point_offset_tiles * Crossing.TILE_PX
	point.interacted.connect(_on_used)
	crossing.add_child(point)


## Host: the beached stove's state as the route started (RaftStove.to_sea). Malformed parts are
## skipped; nothing without a stove aboard.
func seed(crossing: Crossing, state: Dictionary) -> void:
	if not aboard or state.is_empty():
		return
	var burn: Variant = state.get("burn_left_s", 0.0)
	burn_left_s = clampf(float(burn), 0.0, tuning.stove_burn_s) if (burn is float or burn is int) and is_finite(float(burn)) else 0.0
	lit = _flag(state, "lit") and burn_left_s > 0.0
	mounted = _flag(state, "mounted")
	ids.clear()
	fresh.clear()
	if mounted and state.get("ids") is Array:
		for id: Variant in (state["ids"] as Array).slice(0, table.max_ingredients):
			if id is StringName or id is String:
				ids.append(StringName(id))
	if mounted and state.get("fresh") is Array:
		for left: Variant in state["fresh"]:
			fresh.append(float(left) if (left is float or left is int) else -1.0)
	spoiled = mounted and not ids.is_empty() and _flag(state, "spoiled")
	crossing.touch()


## Host: one step of `delta` seconds: the stove burns down and goes out at the end; a broken raft
## takes it and everything on it down.
func step(crossing: Crossing, delta: float) -> void:
	if not aboard:
		return
	if not crossing.integrity.intact():
		if lit or mounted or portions > 0:
			_empty()
			crossing.touch()
		return
	if lit:
		burn_left_s = maxf(burn_left_s - delta, 0.0)
		if burn_left_s <= 0.0:
			lit = false
			crossing.touch()


## Host: the squall's hit puts it out; what is in the pot stays, cold.
func douse(crossing: Crossing) -> void:
	if not aboard or not lit:
		return
	lit = false
	burn_left_s = 0.0
	doused_at_s = crossing.elapsed_s
	crossing.touch()


## Whether there is a portion to eat now: one waiting, or a raw stew of a cook or more on a lit stove.
func has_portion() -> bool:
	if portions > 0:
		return true
	return lit and mounted and ids.size() >= table.min_ingredients


## Whether `by` may eat from the pot: a rider aboard and untied, standing, on an intact deck, with a
## portion there.
func can_eat(crossing: Crossing, by: Node) -> bool:
	var player := by as PlayerBody
	if not aboard or player == null or not crossing.integrity.intact() or crossing.finished:
		return false
	if player.downed or player.captive or player.meters.dead:
		return false
	return crossing.rider_state(crossing.peer_of(player)) == Crossing.Rider.ABOARD and has_portion()


## Whether an open leak's plug spot is within `by`'s reach: the stove waits for it (crossing "Which
## job a press takes": a leak before the stove).
func leak_in_reach(crossing: Crossing, by: Node) -> bool:
	var player := by as PlayerBody
	if player == null:
		return false
	for leak: Dictionary in crossing.leaks.list:
		if player.global_position.distance_to(crossing.leak_position(leak)) <= InteractionPicker.REACH_PX:
			return true
	return false


## Host: `peer` eats a portion. The first one cooks the stew as the beach's pot would, and has the empty
## cans; each gives the dish's own food and, unless the mix went bad, the tuning's morale.
func eat(crossing: Crossing, peer: int) -> bool:
	var body := crossing.body_of(peer)
	if body == null or not can_eat(crossing, body):
		return false
	if portions <= 0:
		dish = table.dish_for(ids, spoiled, _item)
		portions = table.units_for(ids, spoiled, _item)
		table.give_remainders(ids, body.inventory, _item)
		ids.clear()
		fresh.clear()
		spoiled = false
	var item := _item(dish)
	if item != null and not item.uses.is_empty():
		for effect: EffectData in item.uses[0].effects:
			EffectApplier.apply(effect, body, body)
	if dish != table.bad_dish_id:
		body.meters.add(DataEnums.Meter.MORALE, tuning.sea_meal_morale)
	portions -= 1
	if portions <= 0:
		portions = 0
		dish = &""
	eaten_at_s = crossing.elapsed_s
	eater = peer
	crossing.touch()
	return true


## Host: what lands with the beached raft (RaftStove.from_sea): the stove burning or cold, the pot
## with its raw stew, and the portions left of a stew cooked at sea. Empty with no stove aboard or
## once the raft broke.
func to_land(crossing: Crossing) -> Dictionary:
	if not aboard or not crossing.integrity.intact():
		return {}
	return {
		"lit": lit, "burn_left_s": burn_left_s, "mounted": mounted, "ids": ids.duplicate(),
		"spoiled": spoiled, "fresh": fresh.duplicate(), "dish": dish, "portions": portions,
	}


## Every peer: the point is on while the deck holds.
func refresh(crossing: Crossing) -> void:
	if is_instance_valid(point):
		point.enabled = aboard and crossing.integrity.intact() and not crossing.finished


## The play state's "stove".
func to_array() -> Array:
	return [lit, mounted, ",".join(PackedStringArray(ids)), spoiled, String(dish), portions, doused_at_s, eaten_at_s, eater]


## Clients: the host's stove; malformed data changes nothing.
func read(data: Variant, crossing: Crossing) -> void:
	if not aboard or not data is Array or (data as Array).size() != ROW_SIZE:
		return
	var row: Array = data
	if not row[0] is bool or not row[1] is bool or not row[2] is String or not row[3] is bool or not row[4] is String or not row[5] is int or not row[8] is int:
		return
	if (row[2] as String).length() > 512 or (row[4] as String).length() > 128:
		return
	for index: int in [6, 7]:
		if not (row[index] is float or row[index] is int) or not is_finite(float(row[index])):
			return
	lit = row[0]
	mounted = row[1]
	ids.clear()
	for part: String in (row[2] as String).split(",", false).slice(0, table.max_ingredients):
		ids.append(StringName(part))
	spoiled = row[3]
	dish = StringName(row[4])
	portions = clampi(row[5], 0, table.max_ingredients)
	doused_at_s = float(row[6])
	eaten_at_s = float(row[7])
	eater = row[8] if crossing.peers().has(row[8]) else 0


## coop-reconnect: the last eater follows a rejoined rider.
func rebind(old_peer: int, new_peer: int) -> void:
	if eater == old_peer:
		eater = new_peer


## The line `viewer` reads now in `locale`, or "": the squall dousing it (every rider), a portion
## eaten (the eater).
func line_for(crossing: Crossing, viewer: int, locale: String) -> String:
	if not aboard:
		return ""
	var now: float = crossing.elapsed_s
	if doused_at_s >= 0.0 and now >= doused_at_s and now < doused_at_s + tuning.sea_line_s:
		return CrossingText.pick(tuning.sea_doused, locale)
	if eater != 0 and eater == viewer and eaten_at_s >= 0.0 and now >= eaten_at_s and now < eaten_at_s + tuning.sea_line_s:
		return CrossingText.pick(tuning.sea_eaten, locale)
	return ""


# A flag of the seeded state; anything but a bool is false.
func _flag(state: Dictionary, key: String) -> bool:
	var value: Variant = state.get(key, false)
	return value is bool and value


func _empty() -> void:
	lit = false
	burn_left_s = 0.0
	mounted = false
	ids.clear()
	fresh.clear()
	spoiled = false
	dish = &""
	portions = 0


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null


func _on_used(by: Node) -> void:
	if not is_instance_valid(point) or not is_instance_valid(point.crossing) or not point.crossing.multiplayer.is_server():
		return
	if not point.usable_by(by):
		return
	eat(point.crossing, point.crossing.peer_of(by as PlayerBody))
