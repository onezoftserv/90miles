class_name RaftStove
extends Node2D
## El fogón de lata (el-cajon): the tin stove of a raft that has the fogón fitting. The raft keeps it
## as its child `Fogon`, at the same path on every peer, on the land beside the raft's work point.
## A player holds interact on it with one fuel and one tinder on them (RaftBaseTuning) to light it;
## it burns for the tuning's seconds and then goes out, and is lit again the same way. While it
## burns the pot (Caldero, its child) is set on it and cooks exactly as on a fire: the pot reads the
## stove's `lit`. Lighting raises smoke on the session's WorldEvents, as a fire does. It is not one
## of the lit fires: a tin can keeps no company, lights no beach and scares nothing off. Host
## state; `lit` and the pot's state reach every client from the host (`receive_state`).
## fogon-a-bordo: a launch no longer spills the pot. The stove, lit or cold, and the pot on it go to
## sea with the raft (`to_sea`, read as the route starts); the crossing's CrossingStove keeps them
## burning and cooking, and the beached raft's stove takes back what is left (`from_sea`).

const NODE_NAME: StringName = &"Fogon"
const POINT_PRIORITY: int = 0
const PROMPT_LIGHT: StringName = &"fogon_light"
const HOST_ID: int = 1

var tuning: RaftBaseTuning = RaftBaseTuning.standard()
## Burning now (the host's, and a client's copy of it).
var lit: bool = false
## Host: seconds of burning left.
var burn_left_s: float = 0.0
var interactable: FoodPoint = null
## The pot that stands on it.
var pot: Caldero = null
# Host: the state as last sent, and seconds to the next check.
var _sent: Array = []
var _check_in_s: float = 0.0


func _init() -> void:
	name = NODE_NAME
	# Its look (StructureArt.stove_frame): the tin lit or cold; the pot draws over it.
	add_child(StructureLook.create())


func _ready() -> void:
	interactable = FoodPoint.new()
	interactable.priority = POINT_PRIORITY
	add_child(interactable)
	interactable.interacted.connect(_on_interacted)
	pot = Caldero.attach_to(self)


## What `by` would do: light it (out, and they carry the fuel and the tinder), else nothing; the
## pot answers for itself while it burns.
func point_prompt(by: Node) -> StringName:
	return PROMPT_LIGHT if can_light(by) else &""


func point_hold(by: Node) -> float:
	return tuning.stove_light_hold_s if can_light(by) else 0.0


## "" : the prompt's own label names it ("el fogón").
func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## Whether `by` can light it now: out, standing, and carrying one fuel and one tinder.
func can_light(by: Node) -> bool:
	var player := by as PlayerBody
	if lit or player == null or player.downed or player.captive or player.meters.dead:
		return false
	return player.inventory.count_id(tuning.stove_fuel_item_id) > 0 and player.inventory.count_tag(tuning.stove_tinder_tag) > 0


## de-la-mano-al-sitio: whether it is seen to burn: with the wood in it, not while that is still on its way.
func seen_lit() -> bool:
	return lit and PutFly.landed(self, &"", 1) > 0


## Host: `player` lights it: one fuel and one tinder are spent and it burns the tuning's seconds.
func light_by(player: PlayerBody) -> bool:
	if not can_light(player):
		return false
	if not player.inventory.remove_id(tuning.stove_fuel_item_id, 1):
		return false
	if player.inventory.take_tag(tuning.stove_tinder_tag, 1).is_empty():
		player.inventory.add(tuning.stove_fuel_item_id, 1)
		return false
	PutFly.tell(self, player, tuning.stove_fuel_item_id, 0)
	lit = true
	burn_left_s = tuning.stove_burn_s
	var bus := WorldEvents.of(self)
	if bus != null:
		bus.raise_smoke(global_position, self)
	push_now()
	return true


## Host (agua-dulce, distilling in the pot): `seconds` of burning go at once and the clients hear it.
## False, taking nothing, when it is out or has no more than that left.
func burn_off(seconds: float) -> bool:
	if not lit or burn_left_s <= seconds:
		return false
	burn_left_s -= seconds
	if pot != null:
		pot.hot = pot.is_hot()
	push_now()
	return true


## Host: `delta` seconds of burning pass; at the end it goes out (the pot stays on it, cold, and
## gives back what is in it). A change reaches the clients within the tuning's check, and that it went out at once.
func advance(delta: float) -> void:
	if lit:
		burn_left_s = maxf(burn_left_s - delta, 0.0)
		if burn_left_s <= 0.0:
			lit = false
			# se-apago-pa-to-el-mundo: told now, not at the next check: it is out for everybody in the same moment.
			_check_in_s = 0.0
	_check_in_s -= delta
	if _check_in_s > 0.0:
		return
	_check_in_s = tuning.push_every_s
	if _state() != _sent:
		push_now()


## Host (fogon-a-bordo): the stove and its pot as they go to sea with the raft: `lit`,
## `burn_left_s`, and the pot's `mounted`, `ids`, `spoiled` and `fresh`. CrossingStove reads it.
func to_sea() -> Dictionary:
	var state: Dictionary = {"lit": lit, "burn_left_s": burn_left_s, "mounted": false, "ids": [] as Array[StringName], "spoiled": false, "fresh": [] as Array[float]}
	if pot != null:
		state["mounted"] = pot.mounted
		state["ids"] = pot.ids()
		state["spoiled"] = pot.spoiled
		state["fresh"] = pot.fresh_list()
	return state


## Host (fogon-a-bordo): the beached raft's stove takes back what crossed on it: burning or cold, the
## pot on it with its raw stew, and the portions of a stew cooked at sea (`dish`, `portions`) laid
## by the stove. Malformed parts are skipped; the clients hear it at once.
func from_sea(state: Dictionary) -> void:
	if state.is_empty():
		return
	var burn: Variant = state.get("burn_left_s", 0.0)
	burn_left_s = clampf(float(burn), 0.0, tuning.stove_burn_s) if (burn is float or burn is int) and is_finite(float(burn)) else 0.0
	lit = state.get("lit", false) == true and burn_left_s > 0.0
	if pot != null:
		var ids: Array[StringName] = []
		if state.get("ids") is Array:
			for id: Variant in state["ids"]:
				if id is StringName or id is String:
					ids.append(StringName(id))
		var fresh: Array[float] = []
		if state.get("fresh") is Array:
			for left: Variant in state["fresh"]:
				fresh.append(float(left) if (left is float or left is int) else -1.0)
		pot.restore(state.get("mounted", false) == true, ids, state.get("spoiled", false) == true, fresh)
		var dish: Variant = state.get("dish", &"")
		var portions: Variant = state.get("portions", 0)
		if (dish is StringName or dish is String) and not String(dish).is_empty() and portions is int and portions > 0:
			pot.lay(StringName(dish), mini(portions, pot.table.max_ingredients if pot.table != null else portions))
	push_now()


## Host: sends the state to every client now.
func push_now() -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	_sent = _state()
	_check_in_s = tuning.push_every_s
	var raft := get_parent() as Raft
	if raft != null:
		for peer: int in raft.run_peers():
			raft.receive_stove.rpc_id(peer, _sent[0], _sent[1], _sent[2], _sent[3], _sent[4])


## Host: sends the state to `peer` alone.
func send_to(peer: int) -> void:
	if is_inside_tree() and multiplayer.is_server():
		var now: Array = _state()
		var raft := get_parent() as Raft
		if raft != null:
			raft.receive_stove.rpc_id(peer, now[0], now[1], now[2], now[3], now[4])


## Clients: the host's stove and pot, as the raft relays them (Raft.receive_stove checks the
## sender). A stew too long is dropped. agua-dulce: `is_hot` is the pot's `hot` (distilling).
func receive_state(is_lit: bool, mounted: bool, stew: String, spoiled: bool, is_hot: bool = false) -> void:
	if stew.length() > 512:
		return
	lit = is_lit
	if pot != null:
		pot.mounted = mounted
		pot.stew = stew
		pot.spoiled = spoiled
		pot.hot = is_hot


func _state() -> Array:
	if pot == null:
		return [lit, false, "", false, false]
	return [lit, pot.mounted, pot.stew, pot.spoiled, pot.is_hot()]


func _physics_process(delta: float) -> void:
	if is_inside_tree() and multiplayer.is_server():
		advance(delta)


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not is_inside_tree() or not multiplayer.is_server():
		return
	light_by(player)
