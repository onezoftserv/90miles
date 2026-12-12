class_name RaftStove
extends Node2D
## El fogón de lata (el-cajon): the tin stove of a raft that has the fogón fitting. The raft keeps it
## as its child `Fogon`, at the same path on every peer, on the land beside the raft's work point.
## A player holds interact on it with one fuel and one tinder on them (RaftBaseTuning) to light it;
## it burns for the tuning's seconds and then goes out, and is lit again the same way. While it
## burns the pot (Caldero, its child) is set on it and cooks exactly as on a fire: the pot reads the
## stove's `lit`. Lighting raises smoke on the session's WorldEvents, as a fire does. It is not one
## of the lit fires: a tin can keeps no company, lights no beach and scares nothing off. Only on the
## beached raft: at sea nothing cooks (left for later). Host state; `lit` and the pot's state reach
## every client from the host (`receive_state`). A launch spills the pot by the raft.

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
## Its look (art-carriers): el fogón's frames, read once.
var art: SpriteFrames = StructureArtData.standard().raft_stove
# Host: the state as last sent, and seconds to the next check.
var _sent: Array = []
var _check_in_s: float = 0.0
var _drawn: bool = false


func _init() -> void:
	name = NODE_NAME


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


## Host: `player` lights it: one fuel and one tinder are spent and it burns the tuning's seconds.
func light_by(player: PlayerBody) -> bool:
	if not can_light(player):
		return false
	if not player.inventory.remove_id(tuning.stove_fuel_item_id, 1):
		return false
	if player.inventory.take_tag(tuning.stove_tinder_tag, 1).is_empty():
		player.inventory.add(tuning.stove_fuel_item_id, 1)
		return false
	lit = true
	burn_left_s = tuning.stove_burn_s
	var bus := WorldEvents.of(self)
	if bus != null:
		bus.raise_smoke(global_position, self)
	push_now()
	return true


## Host: `delta` seconds of burning pass; at the end it goes out (the pot stays on it, cold, and
## gives back what is in it). A change reaches the clients within the tuning's check.
func advance(delta: float) -> void:
	if lit:
		burn_left_s = maxf(burn_left_s - delta, 0.0)
		if burn_left_s <= 0.0:
			lit = false
	_check_in_s -= delta
	if _check_in_s > 0.0:
		return
	_check_in_s = tuning.push_every_s
	if _state() != _sent:
		push_now()


## Host: the raft is leaving: the pot and what was in it lie by the raft, and the stove goes out.
func spill() -> void:
	if pot != null:
		pot.spill()
	lit = false
	burn_left_s = 0.0


## Host: sends the state to every client now.
func push_now() -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	_sent = _state()
	_check_in_s = tuning.push_every_s
	var raft := get_parent() as Raft
	if raft != null and not multiplayer.get_peers().is_empty():
		raft.receive_stove.rpc(_sent[0], _sent[1], _sent[2], _sent[3])


## Host: sends the state to `peer` alone.
func send_to(peer: int) -> void:
	if is_inside_tree() and multiplayer.is_server():
		var now: Array = _state()
		var raft := get_parent() as Raft
		if raft != null:
			raft.receive_stove.rpc_id(peer, now[0], now[1], now[2], now[3])


## Clients: the host's stove and pot, as the raft relays them (Raft.receive_stove checks the
## sender). A stew too long is dropped.
func receive_state(is_lit: bool, mounted: bool, stew: String, spoiled: bool) -> void:
	if stew.length() > 512:
		return
	lit = is_lit
	if pot != null:
		pot.mounted = mounted
		pot.stew = stew
		pot.spoiled = spoiled


func _state() -> Array:
	if pot == null:
		return [lit, false, "", false]
	return [lit, pot.mounted, pot.stew, pot.spoiled]


func _physics_process(delta: float) -> void:
	if is_inside_tree() and multiplayer.is_server():
		advance(delta)
	# Lit, the flame flickers: redrawn every frame; out, only when it changes.
	if lit or lit != _drawn:
		_drawn = lit
		queue_redraw()


func _draw() -> void:
	# A cut tin bottom-centre on its cell, feet at the origin; the pot (its child) sits on its rim.
	var shown: StringName = StructureArt.STOVE_LIT if lit else StructureArt.STOVE_OUT
	if art == null or not art.has_animation(shown):
		return
	var count: int = art.get_frame_count(shown)
	var index: int = StructureArt.loop_frame(Time.get_ticks_msec() / 1000.0, art.get_animation_speed(shown), count)
	var texture: Texture2D = art.get_frame_texture(shown, index)
	draw_texture(texture, StructureArt.frame_offset(texture.get_size()))


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or not is_inside_tree() or not multiplayer.is_server():
		return
	light_by(player)
