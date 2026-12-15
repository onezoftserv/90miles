class_name DroneWave
extends Interactable
## el-dron (island-generation "The drone over the far islands", design D5): one player's wave at the
## drone. Its keeper keeps one per player while the drone flies, on that player's body every frame on
## every peer, so the host's hold on any body and each peer's prompt find it within reach. It is offered
## to its own player only, while the keeper says that player may wave (DroneKeeper.can_wave: the drone
## flying with no wave seen yet, the player out in the open within sight of the point under it), and
## loses to anything else within reach. It only reports the hold; the keeper decides on the host.

const PROMPT_ID: StringName = &"wave_drone"
const NAME_FORMAT: String = "Wave_%d"
## Anything else within reach comes first (things keep 0).
const PRIORITY: int = -1

var keeper: DroneKeeper = null
## The player this wave belongs to.
var body: PlayerBody = null


func _init() -> void:
	prompt_id = PROMPT_ID
	priority = PRIORITY


## Follows `of_body`'s wave for `of_keeper`, held for `hold_s`.
func setup(of_keeper: DroneKeeper, of_body: PlayerBody, hold_s: float) -> void:
	keeper = of_keeper
	body = of_body
	hold_time_s = hold_s


func usable_by(by: Node) -> bool:
	return by != null and by == body and is_instance_valid(keeper) and keeper.can_wave(body)


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, _locale: String) -> String:
	return ""
