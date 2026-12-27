class_name LifeSeen
extends RefCounted
## la-tierra-viva: what the small life of an island answers to this frame, in the island's coordinates: the
## view, the players, the lit fires, the hour and the weather. Read by SmallLife, handed to each LifePart.
## It never holds a creature: a hidden threat must not be given away by a fish.

## How far outside the view a thing still lives.
const MARGIN_PX: float = 48.0

var view: Rect2 = Rect2()
var players: PackedVector2Array = PackedVector2Array()
var fires: PackedVector2Array = PackedVector2Array()
var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY
## The ground as it is now (the tide moves it).
var ground: GridTerrain = null
## Seconds of the day clock.
var time_s: float = 0.0
var weather: WeatherCycle = null
## A sky small things stay out of: rain, fog that hides, a storm blowing or its build-up.
var rough: bool = false
## "Reducir destellos".
var still: bool = false


## Whether `at` is in the view, or near enough to live.
func near_view(at: Vector2) -> bool:
	return view.grow(MARGIN_PX).has_point(at)


## The nearest of `points` within `reach_px` of `at`; Vector2.INF when none is.
static func nearest(points: PackedVector2Array, at: Vector2, reach_px: float) -> Vector2:
	var found: Vector2 = Vector2.INF
	var best: float = reach_px * reach_px
	for point: Vector2 in points:
		var far: float = point.distance_squared_to(at)
		if far <= best:
			best = far
			found = point
	return found


## Whether `sky` is one small things stay out of. A warned storm is one already: they feel it before it blows.
static func is_rough(sky: WeatherCycle) -> bool:
	if sky == null or sky.current == null:
		return false
	return sky.current.rain or sky.current.is_storm or (sky.pending != null and sky.pending.is_storm)
