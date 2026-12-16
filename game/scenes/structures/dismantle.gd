class_name Dismantle
extends Interactable
## A finished structure's take-down point (desbaratar, crafting-inventory "Taking a structure
## down"): holding interact on it for the recipe's `dismantle_s` takes the structure down and gives
## the player who did it the recipe's `dismantle_returns` (the rain catcher: its packed kit, which
## goes up again in a moment on the next island or is taken apart for the tarp). The structure adds
## one as its child (`Dismantle.attach`); it is offered only while the recipe can be taken down and
## the structure says it may (`can_dismantle`, when it has one: a rain catcher holding water gives
## the water first), and above the structure's own point, which then has nothing to give. It only
## reports the hold; the host takes the structure down, so a client never does.

const NODE_NAME: StringName = &"Dismantle"
const PROMPT_ID: StringName = &"dismantle"
const ABOVE_OWN_POINT: int = 1


## Adds a take-down point to `structure` and returns it.
static func attach(structure: Node2D) -> Dismantle:
	var point := Dismantle.new()
	structure.add_child(point)
	return point


func _init() -> void:
	name = NODE_NAME
	prompt_id = PROMPT_ID
	priority = ABOVE_OWN_POINT


func _ready() -> void:
	interacted.connect(_on_held)


## The recipe the structure was built from: its own `recipe` when it keeps one, else the one its
## spawn named (`SitePlacer.RECIPE_META`).
func recipe() -> RecipeData:
	var structure := get_parent()
	if structure == null:
		return null
	var own: Variant = structure.get(&"recipe")
	if own is RecipeData:
		return own
	var id: Variant = structure.get_meta(SitePlacer.RECIPE_META, &"")
	if id is StringName and not (id as StringName).is_empty():
		return GameState.content.get_entry(&"recipes", id) as RecipeData
	return null


## Whether `by` may take the structure down now. Read on every peer (the prompt); the host checks
## it again when the hold completes.
func usable_by(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or player.downed or player.captive or player.meters.dead:
		return false
	var built := recipe()
	if built == null or built.dismantle_s <= 0.0:
		return false
	var structure := get_parent()
	return not structure.has_method(&"can_dismantle") or structure.call(&"can_dismantle") == true


func hold_time_for(_by: Node) -> float:
	var built := recipe()
	return built.dismantle_s if built != null else hold_time_s


## la-nevera: the verb its recipe names for taking it down ("Recoger"), else "Desarmar".
func prompt_id_for(by: Node) -> StringName:
	var built := recipe()
	if built != null and not built.dismantle_prompt_id.is_empty():
		return built.dismantle_prompt_id
	return super.prompt_id_for(by)


## The prompt names the structure by its recipe.
func prompt_target(_by: Node, locale: String) -> String:
	var built := recipe()
	return built.get_display_name(locale) if built != null else ""


## Host: `player` takes the structure down: each returned item goes to them, what does not fit
## lies on the structure's cell, and the structure goes (the session's spawner takes every client's
## copy). False, changing nothing, when it cannot be taken down now.
func take_down(player: PlayerBody) -> bool:
	if not is_inside_tree() or not multiplayer.is_server() or not usable_by(player):
		return false
	var structure := get_parent() as Node2D
	if structure == null or structure.is_queued_for_deletion():
		return false
	var built := recipe()
	var session := CoopSession.of(structure)
	var at: Vector2 = session.to_local(structure.global_position) if session != null else Vector2.ZERO
	var piece: int = 0
	for id: StringName in built.dismantle_returns:
		var left: int = built.dismantle_returns[id]
		left -= player.inventory.add(id, left)
		if left > 0 and session != null:
			# el-polvo: what does not fit is thrown a short way out of the wreck, drawn flying there
			# (loot-fling's spiral), instead of appearing under it.
			session.spawn_pickup(id, left, at + Vector2.from_angle(float(piece) * Creature.LOOT_TURN) * Creature.LOOT_THROW_PX, 0.0, at)
			piece += 1
	if session != null:
		# el-polvo: it comes apart in a puff of dust on every peer.
		session.show_kill(structure.global_position)
	enabled = false
	structure.queue_free()
	return true


func _on_held(by: Node) -> void:
	take_down(by as PlayerBody)
