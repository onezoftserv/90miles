class_name ConcursoRadio
extends Interactable
## el-concurso (island-generation "The radio contest at El Loco's cave", design D4): El Loco's radio in
## the cave mouth, where a call to the Miami station is held while the show is on the air. Offered to a
## player the keeper says may call (ConcursoKeeper.can_call: the show on the air, the player able to act
## on the island and carrying the VHF), it comes before El Loco's talk beside it (a thing's priority is
## 0). It only reports the hold; the keeper decides on the host. Off the air it is disabled, so the
## picker skips it and a hold on it drops.

const PROMPT_ID: StringName = &"call_station"
## Before the things beside it (El Loco's talk, a pick-up in the cave).
const PRIORITY: int = 1

var keeper: ConcursoKeeper = null


func _init() -> void:
	prompt_id = PROMPT_ID
	priority = PRIORITY
	enabled = false


## Follows `of_keeper`'s show, the call held for `hold_s`.
func setup(of_keeper: ConcursoKeeper, hold_s: float) -> void:
	keeper = of_keeper
	hold_time_s = hold_s


func usable_by(by: Node) -> bool:
	return is_instance_valid(keeper) and keeper.can_call(by as PlayerBody)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, _locale: String) -> String:
	return ""
