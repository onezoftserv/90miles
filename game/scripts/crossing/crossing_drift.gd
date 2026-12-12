class_name CrossingDrift
extends RefCounted
## The sideways drift of a crossing (tarp-sail, gulf-stream; crossing "Steering and current"). A
## route that rides a wind or a current (`RouteData.current_tiles_per_s` above 0: the tarp sail's
## trade wind, the Gulf Stream) is pushed east by it, times the route's drift factor: fully with
## nobody aboard, cut to the tuning's share while anyone aboard steers, and cancelled while a
## navigator is aboard (a Maestro, Navegación 2, or compass and charts carried together). A set sail
## in a squall's window catches the wrong wind instead: the push times the wrong-wind factor, which
## nothing aboard holds. The offset never passes the route's overshoot line; a crossing that reaches
## it is carried past the next island (`overshot`). Drift never makes a crossing longer, and a coast
## route (no current) never drifts. The host steps it; clients hold what the play state sent.

var offset_tiles: float = 0.0
var tuning: DriftTuning = DriftTuning.standard()


## Host: `delta` seconds of push on `crossing`.
func step(crossing: Crossing, delta: float) -> void:
	var cap: float = cap_of(crossing.route)
	if cap <= 0.0 or delta <= 0.0:
		return
	offset_tiles = minf(offset_tiles + rate(crossing) * delta, cap)


## Tiles per second the vessel drifts now.
func rate(crossing: Crossing) -> float:
	var route: RouteData = crossing.route
	if route == null or route.current_tiles_per_s <= 0.0:
		return 0.0
	var push: float = route.current_tiles_per_s * maxf(route.drift_multiplier, 0.0)
	if crossing.sail.state == CrossingSail.State.SET and crossing.sail.in_squall_window(crossing):
		return push * maxf(tuning.wrong_wind_factor, 0.0)
	var aboard: Array[PlayerBody] = riders_aboard(crossing)
	if aboard.is_empty():
		return push
	for body: PlayerBody in aboard:
		if is_navigator(body):
			return 0.0
	return push * clampf(tuning.steered_factor, 0.0, 1.0)


## Whether the drift reached the route's overshoot line.
func overshot(route: RouteData) -> bool:
	var cap: float = cap_of(route)
	return cap > 0.0 and offset_tiles >= cap - Crossing.EPSILON_S


## Whether the crossing that left `result` on `route` was carried past the next island.
static func result_overshot(result: CrossingResult, route: RouteData) -> bool:
	var cap: float = cap_of(route)
	return result != null and cap > 0.0 and result.drift_offset_tiles >= cap - Crossing.EPSILON_S


## The living riders aboard (aboard or tied), in rider order.
static func riders_aboard(crossing: Crossing) -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer: int in crossing.peers():
		var state: Crossing.Rider = crossing.rider_state(peer)
		var body := crossing.body_of(peer)
		if body != null and not body.meters.dead and (state == Crossing.Rider.ABOARD or state == Crossing.Rider.TIED):
			found.append(body)
	return found


## Whether `body` cancels the push from aboard: the navigator background, Navegación at the
## tuning's level, or the compass and the charts both in their inventory.
func is_navigator(body: PlayerBody) -> bool:
	if body == null:
		return false
	if not tuning.navigator_background_id.is_empty() and body.background_id == tuning.navigator_background_id:
		return true
	var practica := Practica.of(body)
	if practica != null and practica.level(DataEnums.Skill.NAVIGATION) >= tuning.navigator_skill_level:
		return true
	return body.inventory != null and body.inventory.count_id(tuning.compass_item_id) > 0 and body.inventory.count_id(tuning.charts_item_id) > 0


## The overshoot line of `route` in tiles: 0 (never drifts) for a route with no current.
static func cap_of(route: RouteData) -> float:
	if route == null or route.current_tiles_per_s <= 0.0:
		return 0.0
	return maxf(float(route.overshoot_tiles), 0.0)


## Clients and joiners: the host's offset. Anything but a finite number within the line is dropped.
func read(value: Variant, crossing: Crossing) -> void:
	if not (value is float or value is int) or not is_finite(float(value)):
		return
	var cap: float = cap_of(crossing.route)
	if float(value) < 0.0 or float(value) > cap:
		return
	offset_tiles = float(value)
