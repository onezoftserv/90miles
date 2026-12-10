class_name CreatureHandle
extends Interactable
## A creature's interaction (the `Interactable` child of creature.tscn): its own verb (shoo a gull,
## kick a nest in, catch a hutía), or, for a player whose item in hand the creature takes
## (Feeding: laced bait, food for the stray dog), giving it that. The prompt and the hold follow the
## player who asks, so each peer's prompt names what the host will do.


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
	return creature.has_own_interaction()


func prompt_id_for(by: Node) -> StringName:
	var counter := Feeding.held_counter(get_parent() as Creature, by)
	if counter != null:
		return Feeding.prompt_id(counter)
	return tool_prompt_id(by)


## Handing something over is a press; the creature's own verb keeps its hold.
func hold_time_for(by: Node) -> float:
	if Feeding.held_counter(get_parent() as Creature, by) != null:
		return 0.0
	return super(by)


func tool_verb_for(by: Node) -> ToolVerb:
	if Feeding.held_counter(get_parent() as Creature, by) != null:
		return null
	return super(by)
