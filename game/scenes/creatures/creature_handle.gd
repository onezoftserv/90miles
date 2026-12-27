class_name CreatureHandle
extends Interactable
## A creature's interaction (the `Interactable` child of creature.tscn): its own verb (shoo a gull,
## kick a nest in, catch a hutía), or, for a player whose item in hand the creature takes
## (Feeding: laced bait, food for the stray dog), giving it that. The prompt and the hold follow the
## player who asks, so each peer's prompt names what the host will do. los-ratones: an INTERACT
## counter that names items is offered only to a player holding one of them (the caldero clapped
## over a rat).


func _init() -> void:
	# The shoo is the scene's default; a creature's data may name another verb (Creature._ready).
	prompt_id = &"shoo"
	priority = 1


func usable_by(by: Node) -> bool:
	var creature := get_parent() as Creature
	if creature == null:
		return true
	if Feeding.held_counter(creature, by) != null:
		return true
	return creature.has_own_interaction() and holds_for(creature.data, by)


## los-ratones: whether `by` has in hand what `data`'s INTERACT counter needs (anything when it names
## no items). The host's interaction asks it too (Creature.shoo).
static func holds_for(data: CreatureData, by: Node) -> bool:
	var counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	if counter == null or counter.item_ids.is_empty():
		return true
	var item := ToolVerbs.held_item(by)
	return item != null and counter.item_ids.has(item.id)


func prompt_id_for(by: Node) -> StringName:
	var counter := Feeding.held_counter(get_parent() as Creature, by)
	if counter != null:
		return Feeding.prompt_id(counter)
	return tool_prompt_id(by)


## Handing something over is a press; the creature's own verb keeps its hold. lo-que-cuesta: what would be
## refused is not held for (a tired player filled the ring over a nest and nothing happened).
func hold_time_for(by: Node) -> float:
	var creature := get_parent() as Creature
	if Feeding.held_counter(creature, by) != null or (creature != null and not creature.wait_key(by).is_empty()):
		return 0.0
	return super(by)


## lo-que-cuesta: what the creature's own verb takes from `by` (a nest kicked in).
func energy_for(by: Node) -> float:
	var creature := get_parent() as Creature
	if creature == null or creature.brain == null or Feeding.held_counter(creature, by) != null:
		return 0.0
	return creature.brain.energy_for(creature, by)


func tool_verb_for(by: Node) -> ToolVerb:
	if Feeding.held_counter(get_parent() as Creature, by) != null:
		return null
	return super(by)
