class_name CaringHand
extends RefCounted
## la-gente-tambien (art-pass "What a companion gives is seen"): a companion who tends gives a hurt player beside it
## some health back all the time (CompanionKeeper), which nobody could see. Now and then it puts its hands to them,
## and a small green cross goes up from whoever it is for. Read from what every peer has: the companion's own block,
## how it is, and the player's health. It is asked a few times a second and changes nothing.

const ASK_EVERY_S: float = 0.25
## Its hands go out for this long, once in this long, and only to one this near; farther off, in its skill's own
## range, there is the cross alone.
const EVERY_S: float = 5.0
const HANDS_S: float = 1.5
const HANDS_TILES: float = 2.0

## The player it tends now, or null, and whether its hands are on them.
var patient: PlayerBody = null
var hands_on: bool = false
## Whether a cross goes up now (one frame).
var told: bool = false
var _ask_in_s: float = 0.0
var _turn_s: float = 0.0


func step(delta: float, body: CompanionBody) -> void:
	told = false
	_ask_in_s -= delta
	if _ask_in_s <= 0.0:
		_ask_in_s = ASK_EVERY_S
		patient = _hurt_near(body)
	if patient == null or not is_instance_valid(patient):
		patient = null
		hands_on = false
		_turn_s = 0.0
		return
	var before_s: float = _turn_s
	_turn_s = fmod(_turn_s + delta, EVERY_S)
	hands_on = _turn_s < HANDS_S and patient.global_position.distance_to(body.global_position) <= HANDS_TILES * IslandLayout.TILE
	told = before_s < HANDS_S and _turn_s >= HANDS_S


# The nearest player it gives health back to (CompanionKeeper's rule), or null.
func _hurt_near(body: CompanionBody) -> PlayerBody:
	var block: CompanionData = body.data.companion if body.data != null else null
	if block == null or block.tends_health_per_s <= 0.0 or not body.alive or not CompanionVitals.skills_on(CompanionState.of_node(body), block):
		return null
	var best: PlayerBody = null
	var best_px: float = block.skill_range_tiles * IslandLayout.TILE
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		if player == null or player.multiplayer != body.multiplayer or player.meters == null or player.meters.dead or player.downed or player.left_island or player.rest_state != 0:
			continue
		var gap: float = player.global_position.distance_to(body.global_position)
		if gap <= best_px and player.meters.health <= player.meters.health_max - 1.0:
			best = player
			best_px = gap
	return best
