class_name NeveraDerivaGrab
extends Interactable
## la-nevera-a-la-deriva (island-generation "The floating cooler", design D4): the floating cooler's
## grab point, on its cell over the water. Offered to a player the keeper says may grab it
## (NeveraDeriva.can_grab: it still floats, and the player can act, is swimming and is within reach).
## It only reports the hold; the keeper decides on the host. Once the cooler is taken it is disabled,
## so the picker skips it and a hold on it drops.

const PROMPT_ID: StringName = &"grab_cooler"

var keeper: NeveraDeriva = null


func _init() -> void:
	prompt_id = PROMPT_ID


## Follows `of_keeper`'s cooler, the grab held for `hold_s`.
func setup(of_keeper: NeveraDeriva, hold_s: float) -> void:
	keeper = of_keeper
	hold_time_s = hold_s


func usable_by(by: Node) -> bool:
	return is_instance_valid(keeper) and keeper.can_grab(by as PlayerBody)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, _locale: String) -> String:
	return ""
