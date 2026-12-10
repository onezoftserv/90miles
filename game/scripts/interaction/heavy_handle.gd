class_name HeavyHandle
extends Interactable
## A heavy find's handle (lo-pesao, player-movement "Heavy loads"): using it is instant and the
## carrying lasts until the player lets go of interact, like dragging a downed teammate. It is
## offered to a standing player with free hands while the load has room for a carrier. It only
## reports the press and the release; the keeper, on the host, decides who carries.

const PROMPT_ID: StringName = &"carry_heavy"

## The HeavyLoads keeper (typed loosely: the keeper names this class).
var keeper: Node = null


func _init() -> void:
	hold_time_s = 0.0
	prompt_id = PROMPT_ID


func usable_by(by: Node) -> bool:
	return is_instance_valid(keeper) and keeper.call(&"can_carry", get_parent(), by) == true


func use(by: Node) -> void:
	if enabled and is_instance_valid(keeper):
		keeper.call(&"take", get_parent(), by)
		interacted.emit(by)


func release(by: Node) -> void:
	if is_instance_valid(keeper):
		keeper.call(&"let_go", get_parent(), by)


## The prompt names the thing.
func prompt_target(_by: Node, locale: String) -> String:
	var thing := get_parent() as HeavyLoad
	return thing.display_name(locale) if thing != null else ""
