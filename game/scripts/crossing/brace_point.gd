class_name BracePoint
extends Interactable
## golpe-de-mar: where a rider holds on while a swell is coming: the lashings at the shared deck's
## centre, or the middle of a board (its own rider's only). Holding interact holds on for as long as
## the button is held; letting go lets go. It only reports the press and the release; the host's
## CrossingSwell decides who was holding when the swell landed.

const PROMPT_ID: StringName = &"brace"

var crossing: Crossing = null
var swell: CrossingSwell = null
## A board's rider, or 0 for the shared deck.
var rider: int = 0


func _init() -> void:
	prompt_id = PROMPT_ID


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or swell == null or not by is PlayerBody:
		return false
	var user: int = crossing.peer_of(by as PlayerBody)
	if rider != 0 and user != rider:
		return false
	return crossing.rider_state(user) == Crossing.Rider.ABOARD and swell.coming(crossing) != null


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


## sin-apretar: the hold on lasts while the swell is coming.
func lasts_while_held(by: Node, _held_s: float) -> bool:
	return usable_by(by)


func release(by: Node) -> void:
	if is_instance_valid(crossing) and swell != null and by is PlayerBody and crossing.multiplayer.is_server():
		swell.let_go(crossing, crossing.peer_of(by as PlayerBody))
