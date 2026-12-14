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
## never touches the vessel's integrity. Off a crossing it does nothing.

enum State {
	WAIT,
	DRIFT,
}

## It starts down the sea between these fractions of the crossing's length.
const START_FROM: float = 0.2
const START_TO: float = 0.55
## Its lane is rolled this many tiles either side of where the vessel steers.
const LANE_SPREAD_TILES: float = 2.0
## Waiting, it sits this far past the sea's north edge, beyond its own radius.
const HIDE_PX: float = 16.0

## Its lane (tiles, like a beat's) and when it starts down (crossing time).
var lane: float = 0.0
var start_s: float = -1.0
## The riders inside it now, by body id (tests read it).
var inside: Dictionary[int, bool] = {}
var _y: float = 0.0


func names() -> Array[StringName]:
	return [&"WAIT", &"DRIFT"]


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
		State.WAIT:
			creature.position = Vector2(_x(crossing), _y)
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
