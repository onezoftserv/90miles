class_name CrossingCourse
extends RefCounted
## piedra-al-frente (crossing "What lies on the course is called"): which rocks and debris the vessel
## runs into if nobody touches the paddle from now on, and which way is the shorter one round them. The
## current pulls the vessel back to its line meanwhile, so a rock is off the course only once letting go
## of the paddle is safe. Pure: reads the crossing, changes nothing, the same on every peer.

## Beats this near in time are dodged together (the reef line's two rocks).
const TOGETHER_S: float = 1.5


## Whether `beat` is a rock or debris to dodge: not a waterspout, which has its own call, nor a sargassum
## mat, which has its line.
static func is_obstacle(beat: CrossingBeat) -> bool:
	return (beat.kind == CrossingBeat.Kind.ROCK and not beat.is_waterspout()) or (beat.kind == CrossingBeat.Kind.DEBRIS and not beat.is_sargassum())


## Whether the vessel, left to the current, is hit by `beat` when it comes.
static func hits(crossing: Crossing, beat: CrossingBeat) -> bool:
	var span: Vector2 = crossing.vessel_span_tiles()
	if span.x <= 0.0 or not is_obstacle(beat):
		return false
	var back: float = crossing.tuning.pull_back_tiles_per_s * maxf(beat.time_s - crossing.elapsed_s, 0.0)
	return absf(beat.lane - move_toward(crossing.steer.position, 0.0, back) - span.y) < _clear(crossing, beat, span)


## The way to paddle round `beat` and what comes with it: CrossingSteer.EAST or WEST, the shorter one
## that the vessel's limits allow.
static func way_round(crossing: Crossing, beat: CrossingBeat) -> int:
	var east: float = _first_free(crossing, beat, CrossingSteer.EAST)
	var west: float = _first_free(crossing, beat, CrossingSteer.WEST)
	var limit: float = crossing.tuning.max_offset_tiles
	if (east <= limit) != (west >= -limit):
		return CrossingSteer.EAST if east <= limit else CrossingSteer.WEST
	return CrossingSteer.EAST if east - crossing.steer.position <= crossing.steer.position - west else CrossingSteer.WEST


## a-nado: the way for a swimmer at `at` to get out of the lane of `beat` (a rock, a waterspout or debris),
## the nearer side that the sea leaves room on; 0 when it passes them by, or has passed them already.
static func swim_side(crossing: Crossing, beat: CrossingBeat, at: Vector2) -> int:
	if not is_obstacle(beat) and not beat.is_waterspout():
		return 0
	var center: Vector2 = crossing.beat_center(beat)
	var half_px: float = crossing.beat_width_tiles(beat) * 0.5 * Crossing.TILE_PX + Crossing.CUT_SLACK_PX
	if absf(at.x - center.x) > half_px or center.y - Crossing.TILE_PX * 0.5 - Crossing.CUT_SLACK_PX > at.y:
		return 0
	var sea: Rect2 = crossing.sea_rect().grow(-Crossing.EDGE_GAP_PX)
	var east_free: bool = center.x + half_px < sea.end.x
	var west_free: bool = center.x - half_px > sea.position.x
	if east_free != west_free:
		return CrossingSteer.EAST if east_free else CrossingSteer.WEST
	return CrossingSteer.EAST if at.x >= center.x else CrossingSteer.WEST


# The nearest lateral position on `side` of where the vessel is now that nothing round `beat` takes.
static func _first_free(crossing: Crossing, beat: CrossingBeat, side: int) -> float:
	var span: Vector2 = crossing.vessel_span_tiles()
	var at: float = crossing.steer.position
	var moved: bool = true
	while moved:
		moved = false
		for item: RefCounted in crossing.plan.events:
			var other := item as CrossingBeat
			if not is_obstacle(other) or absf(other.time_s - beat.time_s) > TOGETHER_S:
				continue
			var clear: float = _clear(crossing, other, span)
			if absf(other.lane - at - span.y) < clear - Crossing.EPSILON_S:
				at = other.lane - span.y + side * clear
				moved = true
	return at


# How far the vessel's middle keeps from `beat`'s to pass it.
static func _clear(crossing: Crossing, beat: CrossingBeat, span: Vector2) -> float:
	return span.x + crossing.beat_width_tiles(beat) * 0.5
