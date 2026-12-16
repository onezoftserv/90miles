class_name ChapuzonGrab
extends Interactable
## el-chapuzon (island-generation "Robbing the anchored boat", design D6): the anchored boat's stern, where
## a swimmer climbs the gunwale and takes what lies there. Offered to a player the keeper says may rob it
## (Chapuzon.can_rob: at anchor and not yet robbed, and the player can act, swims or floats at the surface
## and is within reach of the stern). It only reports the hold; the keeper decides on the host. Off until
## the boat anchors, and again once it is robbed or the anchor is over, so the picker skips it and a hold
## on it drops.

const PROMPT_ID: StringName = &"rob_boat"

var keeper: Chapuzon = null


func _init() -> void:
	prompt_id = PROMPT_ID


## Follows `of_keeper`'s boat, the theft held for `hold_s`.
func setup(of_keeper: Chapuzon, hold_s: float) -> void:
	keeper = of_keeper
	hold_time_s = hold_s


func usable_by(by: Node) -> bool:
	return is_instance_valid(keeper) and keeper.can_rob(by as PlayerBody)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID
