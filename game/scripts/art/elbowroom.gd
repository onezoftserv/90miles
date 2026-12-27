class_name Elbowroom
extends RefCounted
## bicho-que-se-ve-venir (art-pass "Animals on one spot are told apart"): the rules let two raiders of one nest stand
## on one spot, and they were one crab that bit twice. Animals that near each other are drawn side by side, each at
## its own place in the row: as they stand, or by their names when neither is to one side, the same on every peer.
## `offset` is added to the look and never to the creature. It looks round ten times a second, steps a pixel at a
## time, and lets go only when there is a clear gap, so nothing trembles.

const ASK_S: float = 0.1
## Those that go about on their own feet, fins or wings. Nests, hazards, swarms and what hides keep their place, and
## people have looks of their own.
const GOES: Array[CreatureData.Behavior] = [
	CreatureData.Behavior.NIGHT_THIEF, CreatureData.Behavior.NIGHT_RAID, CreatureData.Behavior.PACK_HUNT,
	CreatureData.Behavior.PASSIVE_FLEE, CreatureData.Behavior.STRAY_FOLLOW, CreatureData.Behavior.PATROL_CIRCLE_STRIKE,
	CreatureData.Behavior.SWOOP_STEAL, CreatureData.Behavior.CATCH_THIEF,
]
const PERCH: StringName = &"perch"
## This far to one side of another it goes on that side; nearer it stays on the side it had.
const SIDE_PX: float = 2.0

var offset: Vector2 = Vector2.ZERO

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _to: Vector2 = Vector2.ZERO
var _crowded: bool = false
var _ask_s: float = 0.0
var _step_s: float = 0.0
# Those near it by name, and whether each goes on its left.
var _on_its_left: Dictionary[StringName, bool] = {}


## One frame of `creature`.
func step(creature: Creature, delta: float) -> void:
	if not GOES.has(creature.data.behavior):
		return
	_ask_s -= delta
	if _ask_s <= 0.0:
		_ask_s = ASK_S
		_to = _place_of(creature)
	if offset == _to:
		_step_s = 0.0
		return
	_step_s += delta
	while _step_s >= _tuning.crowd_step_s and offset != _to:
		_step_s -= _tuning.crowd_step_s
		offset = Vector2(move_toward(offset.x, _to.x, 1.0), move_toward(offset.y, _to.y, 1.0))


# Its place in the row of those on its spot, from the middle of the row.
func _place_of(creature: Creature) -> Vector2:
	var near_px: float = _tuning.crowd_apart_px if _crowded else _tuning.crowd_near_px
	var before: int = 0
	var others: int = 0
	if creature.is_inside_tree() and _stands(creature):
		for node: Node in creature.get_tree().get_nodes_in_group(Creature.GROUP):
			var other := node as Creature
			if other == null or other == creature or other.get_parent() != creature.get_parent() or other.is_queued_for_deletion() or other.data == null:
				continue
			if not GOES.has(other.data.behavior) or other.position.distance_to(creature.position) >= near_px or not _stands(other):
				continue
			others += 1
			var east_px: float = creature.position.x - other.position.x
			if absf(east_px) > SIDE_PX:
				_on_its_left[other.name] = east_px > 0.0
			elif not _on_its_left.has(other.name):
				_on_its_left[other.name] = String(other.name) < String(creature.name)
			before += 1 if _on_its_left[other.name] else 0
	_crowded = others > 0
	if not _crowded:
		_on_its_left.clear()
		return Vector2.ZERO
	var place: float = float(before) - float(others) / 2.0
	var gap: float = clampf(_width_px(creature) / 2.0, _tuning.crowd_gap_px.x, _tuning.crowd_gap_px.y)
	return Vector2(place * gap, place * _tuning.crowd_row_px).round()


static func _width_px(creature: Creature) -> float:
	var frames: SpriteFrames = creature.data.sprite_frames
	for animation: StringName in frames.get_animation_names() if frames != null else PackedStringArray():
		if frames.get_frame_count(animation) > 0 and frames.get_frame_texture(animation, 0) != null:
			return frames.get_frame_texture(animation, 0).get_size().x
	return 0.0


static func _stands(creature: Creature) -> bool:
	return creature.perch_peer == 0 and CreatureTell.state_of(creature) != PERCH
