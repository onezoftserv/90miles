class_name CoilSlide
extends RefCounted
## bicho-que-se-ve-venir (art-pass "The boa goes round the one it holds"): a hidden ambusher that keeps to its hole
## reaches over a tile, so the one it holds stood there free beside a snake coiled round nothing. While it holds, its
## look is round them: `offset` is added to the look and never to the creature. It slides there in the tuning's few
## steps and back the same way. Whom it holds each peer knows already (PlayerBody.gripped). One that drags its prey
## (the crocodile) moves itself.

const HOLD: StringName = &"hold"
## It sorts just behind them: they stand in the coils, as when they stand on its hole.
const BEHIND_PX: float = 1.0
## Farther from the hole than this they are somebody else's.
const NEAR_TILES: float = 2.5

var offset: Vector2 = Vector2.ZERO

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _to: Vector2 = Vector2.ZERO
var _along_s: float = 0.0


## One frame of `creature`.
func step(creature: Creature, delta: float) -> void:
	if not creature.brain is HiddenAmbush or creature.data.grab == null or creature.data.grab.drag_speed_tiles_s > 0.0:
		return
	var body: PlayerBody = _held_by(creature)
	if body == null and _along_s <= 0.0:
		offset = Vector2.ZERO
		return
	if body != null:
		_to = body.global_position + body.drawn_off - Vector2(0.0, BEHIND_PX) - creature.global_position
	_along_s = clampf(_along_s + (delta if body != null else -delta), 0.0, _tuning.coil_step_s * _tuning.coil_steps)
	var steps: float = _along_s / _tuning.coil_step_s
	offset = (_to * (ceilf(steps) if body != null else floorf(steps)) / float(_tuning.coil_steps)).round()


# The held player nearest to its hole, while it holds.
static func _held_by(creature: Creature) -> PlayerBody:
	if CreatureTell.state_of(creature) != HOLD or not creature.is_inside_tree():
		return null
	var best: PlayerBody = null
	var least: float = NEAR_TILES * CreatureNav.TILE
	for node: Node in creature.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or not body.gripped or body.multiplayer != creature.multiplayer:
			continue
		var gap: float = body.global_position.distance_to(creature.global_position)
		if gap < least:
			least = gap
			best = body
	return best
