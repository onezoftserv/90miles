class_name ThrowLook
extends Node2D
## la-gente-tambien (art-pass "A companion's arm is seen"): what leaves a companion's hand when it calls: a
## stone on its way to the animal it hits, or a rope to the swimmer it brings in. The host has already done what
## the throw does when the call reaches a peer, so the stone is quick and the rope is drawn while the swimmer's
## figure comes over the water to where the body already is. It is made for one throw and frees itself.

const HAND: Vector2 = Vector2(0.0, -10.0)
## The stone: how fast it flies, how high, the least and most time it takes, and its two greys.
const STONE_PX_S: float = 420.0
const STONE_S: Vector2 = Vector2(0.09, 0.2)
const STONE_ARC_PX: float = 8.0
const STONE: Color = Color("9badb7")
const STONE_DARK: Color = Color("222034")
## No animal in range: the stone goes this far to the side it was thrown.
const LOST_PX: float = 56.0
## The rope: out, then in with the swimmer.
const ROPE_OUT_S: float = 0.1
const ROPE_IN_S: float = 0.42
const ROPE_SAG_PX: float = 3.0
## A swimmer is one who was in the water so shortly ago.
const WET_S: float = 0.5

var call_id: StringName = &""
var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _swimmer: PlayerBody = null
var _thrower: CompanionBody = null
var _age_s: float = 0.0
var _lasts_s: float = 0.0
# How many times each animal in range (its instance id) had been hit as the stone left.
var _hits: Dictionary[int, int] = {}


## The throw of `body` for call `state`, drawn from `from` (its place as it is drawn), or null when there is
## nothing to throw at.
static func make(body: CompanionBody, state: StringName, from: Vector2) -> ThrowLook:
	var parent := body.get_parent() as Node2D
	if parent == null or body.data == null or body.data.companion == null:
		return null
	var made := ThrowLook.new()
	made.name = &"Throw"
	made.call_id = state
	made._thrower = body
	made._from = from + HAND
	if state == CompanionLook.STONE:
		for creature: Creature in in_range(body, from):
			made._hits[creature.get_instance_id()] = creature.hit_serial
		made._to = struck_at(body, from)
		made._lasts_s = clampf(made._from.distance_to(made._to) / STONE_PX_S, STONE_S.x, STONE_S.y)
	else:
		made._swimmer = swimmer_near(body, from)
		if made._swimmer == null:
			made.free()
			return null
		var look := made._swimmer.get_node(^"Look") as PlayerLook
		made._to = look.acts.wet_at
		look.acts.roped_s = ROPE_IN_S
		made._lasts_s = ROPE_OUT_S + ROPE_IN_S
	parent.add_child(made)
	made.global_position = from
	return made


## Where the stone goes: the nearest animal in range that is on to somebody (the host's own rule,
## CompanionThrow.stone_target) or has just died of it, else one that has been hit, else to the side the companion
## faces. A joined copy knows of few animals whom they are after, and the call comes before the hit does: there
## the nearest one awake will do until `step` sees which one was hit.
static func struck_at(body: CompanionBody, from: Vector2) -> Vector2:
	var near: Array[Creature] = in_range(body, from)
	var joined: bool = not body.multiplayer.is_server()
	for sure: Callable in [
		func(one: Creature) -> bool: return (one.slain and one.hit_serial > 0) or (Pelea.can_strike(one) and not Pelea.is_unaware(one)),
		func(one: Creature) -> bool: return one.hit_serial > 0,
		func(one: Creature) -> bool: return joined and Pelea.can_strike(one) and not one.asleep and not one.tangled,
	] as Array[Callable]:
		for creature: Creature in near:
			if sure.call(creature):
				return _middle(creature)
	return from + Vector2(-LOST_PX if body.facing_left else LOST_PX, 0.0)


## The animals within the reach of the arm of `body`, the nearest to `from` first.
static func in_range(body: CompanionBody, from: Vector2) -> Array[Creature]:
	var reach: float = (body.data.companion.stone_range_tiles + 1.0) * IslandLayout.TILE
	var found: Array[Creature] = []
	for node: Node in body.get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature != null and creature.multiplayer == body.multiplayer and creature.global_position.distance_to(from) <= reach:
			found.append(creature)
	found.sort_custom(func(one: Creature, other: Creature) -> bool: return one.global_position.distance_squared_to(from) < other.global_position.distance_squared_to(from))
	return found


static func _middle(creature: Creature) -> Vector2:
	return creature.global_position + Vector2(0.0, -4.0)


## The nearest player in its rope's range who is in the water, or was a moment ago.
static func swimmer_near(body: CompanionBody, from: Vector2) -> PlayerBody:
	var best: PlayerBody = null
	var best_px: float = (body.data.companion.ability_range_tiles + 1.0) * IslandLayout.TILE
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		var look := player.get_node_or_null(^"Look") as PlayerLook if player != null else null
		if look == null or player.multiplayer != body.multiplayer or look.acts.wet_age_s > WET_S:
			continue
		var gap: float = look.acts.wet_at.distance_to(from)
		if gap <= best_px:
			best = player
			best_px = gap
	return best


func _process(delta: float) -> void:
	step(delta)


## One frame of the throw.
func step(delta: float) -> void:
	_age_s += delta
	if _swimmer != null and is_instance_valid(_swimmer):
		if is_instance_valid(_thrower) and _thrower.sprite != null:
			# Its end stays in the hands that hold it.
			_from = (_thrower.global_position + _thrower.sprite.position + CaptiveLook.TIED_HANDS).round()
		_to = (_swimmer.get_node(^"Look") as PlayerLook).acts.drawn_at(_swimmer)
	for id: int in _hits:
		var creature := instance_from_id(id) as Creature
		if creature != null and creature.hit_serial > _hits[id]:
			_to = _middle(creature)
	if _age_s >= _lasts_s:
		if call_id == CompanionLook.STONE and is_inside_tree():
			BeastFx.stamp(self, (get_parent() as Node2D).to_local(_to) + Vector2(0.0, 4.0), BeastFx.Kind.PUFF)
		queue_free()
	queue_redraw()


## Where the stone is now, from the ground under it.
func stone_at() -> Vector2:
	var share: float = clampf(_age_s / maxf(_lasts_s, 0.001), 0.0, 1.0)
	return (_from.lerp(_to, share) - Vector2(0.0, STONE_ARC_PX * 4.0 * share * (1.0 - share))).round()


func _draw() -> void:
	if call_id == CompanionLook.STONE:
		var at: Vector2 = stone_at() - global_position
		draw_rect(Rect2(at - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), STONE_DARK)
		draw_rect(Rect2(at - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), STONE)
		return
	var out: float = clampf(_age_s / ROPE_OUT_S, 0.0, 1.0)
	RopeLine.draw(self, _from - global_position, (_to + CaptiveLook.TIED_HANDS - global_position).round(), ROPE_SAG_PX if out >= 1.0 else 0.0, out)
