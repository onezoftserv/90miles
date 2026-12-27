class_name FoodPoint
extends Interactable
## The interact point of a food structure (the drying rack, the trap): what it offers follows the
## structure's state and the item in the player's hand, so its owner answers for it. The owner (its
## parent) has `point_prompt(by) -> StringName` ("" offers nothing to that player),
## `point_hold(by) -> float` and `prompt_target(by, locale) -> String`.

const NODE_NAME: StringName = &"Interactable"
## que-se-vea-el-pescao: the owners whose food is drawn over a fire and must stay in sight, the sticks and the pot: each
## says where that is round it (`picture_rect`) and whether something is there now (`holds`).
const COOKING_GROUP: StringName = &"cooking"


func _init() -> void:
	name = NODE_NAME
	hold_time_s = 0.0


func usable_by(by: Node) -> bool:
	return not prompt_id_for(by).is_empty()


func hold_time_for(by: Node) -> float:
	var owner_node := get_parent()
	return owner_node.call(&"point_hold", by) if owner_node != null and owner_node.has_method(&"point_hold") else hold_time_s


func prompt_id_for(by: Node) -> StringName:
	var owner_node := get_parent()
	return owner_node.call(&"point_prompt", by) if owner_node != null and owner_node.has_method(&"point_prompt") else &""
