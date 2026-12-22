class_name DriftField
extends CreatureBrain
## la-fauna-del-cruce (BESTIARY #21, the jellyfish bloom): a field of jellyfish on a crossing's
## water. It WAITs out of sight, past the sea's north edge, until a time rolled between
## START_FROM and START_TO of the crossing's length, on a lane rolled within LANE_SPREAD_TILES of
## where the vessel steers then. Then it DRIFTs down its lane at the speed rocks and debris come
## (the vessel is the one moving), beside the vessel's lateral position like them, and is gone past
## the sea's south edge. While it covers the vessel, every rider aboard or tied is in it; a rider in
## the water is in it within `area_radius_tiles` of its middle. A rider who comes into it is STUNG;
## each second inside costs `damage` health. Steering the vessel out of its lane is the counter. It
## never touches the vessel's integrity. detalles-de-la-fauna: with a navigator aboard (CrossingDrift's
## rule: a Maestro, Navegación 2, or compass and charts) it is CALLED while it is still up to
## CALL_AHEAD_TILES past the north edge: its lane is known and every peer's HUD says where it comes. Off a crossing it does nothing.

enum State {
	WAIT,
	DRIFT,
	## Still out of sight, its lane called by a navigator aboard. The last, so the two before keep their ids.
	CALLED,
}

## It starts down the sea between these fractions of the crossing's length.
const START_FROM: float = 0.2
const START_TO: float = 0.55
## Its lane is rolled this many tiles either side of where the vessel steers.
const LANE_SPREAD_TILES: float = 2.0
## Waiting, it sits this far past the sea's north edge, beyond its own radius.
const HIDE_PX: float = 16.0
## A navigator sees it this many tiles before it comes in.
const CALL_AHEAD_TILES: float = 10.0

## Its lane (tiles, like a beat's) and when it starts down (crossing time).
var lane: float = 0.0
var start_s: float = -1.0
## The riders inside it now, by body id (tests read it).
var inside: Dictionary[int, bool] = {}
var _y: float = 0.0


func names() -> Array[StringName]:
	return [&"WAIT", &"DRIFT", &"CALLED"]


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var crossing: Crossing = world.crossing
	if crossing == null:
		return
	var radius_px: float = creature.data.area_radius_tiles * CreatureNav.TILE
	if history.is_empty():
		enter(State.WAIT)
		var length_s: float = crossing.plan.length_s if crossing.plan != null else 0.0
		start_s = crossing.elapsed_s + world.rng.randf_range(START_FROM, START_TO) * length_s
		lane = crossing.steer.position + world.rng.randf_range(-LANE_SPREAD_TILES, LANE_SPREAD_TILES)
		_y = crossing.sea_rect().position.y - radius_px - HIDE_PX
	match state:
		State.WAIT, State.CALLED:
			creature.position = Vector2(_x(crossing), _y)
			if state == State.WAIT and crossing.elapsed_s + 0.0001 >= start_s - call_lead_s(crossing) and navigator_aboard(crossing):
				enter(State.CALLED)
			if crossing.elapsed_s + 0.0001 >= start_s:
				_y = crossing.sea_rect().position.y - radius_px
				enter(State.DRIFT)
		State.DRIFT:
			_y += crossing.beat_speed_px() * delta
			creature.position = Vector2(_x(crossing), _y)
			_sting(creature, world, delta)
			if _y - radius_px > crossing.sea_rect().end.y:
				creature.queue_free()


## Whether the field covers the vessel now: its lane within the vessel's half width plus its radius,
## and its middle within the deck's half height plus its radius. Never with no vessel left.
func covers_vessel(creature: Creature, crossing: Crossing) -> bool:
	if state != State.DRIFT:
		return false
	var span: Vector2 = crossing.vessel_span_tiles()
	if span.x <= 0.0 or not crossing.integrity.intact() and not crossing.is_board_route():
		return false
	var radius_tiles: float = creature.data.area_radius_tiles
	if absf(lane - (crossing.steer.position + span.y)) >= span.x + radius_tiles:
		return false
	var half_deck_px: float = crossing.deck_rect().size.y * 0.5
	return absf(creature.position.y - crossing.deck_center().y) < half_deck_px + radius_tiles * CreatureNav.TILE


## Whether `body` (rider `peer`) is inside it now.
func covers(creature: Creature, crossing: Crossing, peer: int, body: PlayerBody) -> bool:
	if state != State.DRIFT:
		return false
	match crossing.rider_state(peer):
		Crossing.Rider.ABOARD, Crossing.Rider.TIED:
			return covers_vessel(creature, crossing)
		Crossing.Rider.IN_WATER:
			return body.global_position.distance_to(creature.position) <= creature.data.area_radius_tiles * CreatureNav.TILE
	return false


## The seconds the bloom takes to drift CALL_AHEAD_TILES.
static func call_lead_s(crossing: Crossing) -> float:
	var speed: float = crossing.beat_speed_px()
	return CALL_AHEAD_TILES * CreatureNav.TILE / speed if speed > 0.0 else 0.0


## Whether a living rider aboard can read the water ahead.
static func navigator_aboard(crossing: Crossing) -> bool:
	for body: PlayerBody in CrossingDrift.riders_aboard(crossing):
		if crossing.drift.is_navigator(body):
			return true
	return false


## Every peer: the bloom called on `crossing` and still out of sight, or null.
static func called_on(crossing: Crossing) -> Creature:
	var on: CoopSession = crossing.session()
	if on == null or not is_instance_valid(on.entities):
		return null
	for node: Node in on.entities.get_children():
		var creature := node as Creature
		if creature != null and creature.data != null and creature.data.behavior == CreatureData.Behavior.DRIFT_FIELD and creature.state_id == State.CALLED and not creature.is_queued_for_deletion():
			return creature
	return null


## Every peer: where a called bloom comes: -1 west of the vessel, 1 east of it, 0 on it.
static func side_of(creature: Creature, crossing: Crossing) -> int:
	var off_px: float = creature.position.x - crossing.deck_center().x
	var reach_px: float = crossing.deck_rect().size.x * 0.5 + creature.data.area_radius_tiles * CreatureNav.TILE
	return 0 if absf(off_px) < reach_px else signi(roundi(off_px))


func _x(crossing: Crossing) -> float:
	return crossing.deck_center().x + (lane - crossing.steer.position) * CreatureNav.TILE


func _sting(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var crossing: Crossing = world.crossing
	var now: Dictionary[int, bool] = {}
	for body: PlayerBody in world.players():
		var peer: int = crossing.peer_of(body)
		if not covers(creature, crossing, peer, body):
			continue
		var key: int = body.get_instance_id()
		now[key] = true
		if not inside.has(key):
			body.meters.set_status(DataEnums.Status.STUNG, true)
		body.meters.harm(creature.data.damage * delta, creature.data.id)
	inside = now
