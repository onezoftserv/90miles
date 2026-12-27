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
## deriva-a-la-vista: the host also sends why the vessel drifts now (`mode`), so every peer knows
## the rate: clients run the offset forward between messages (`extrapolate`) for the sea's look, the
## HUD's drift gauge reads `share`, and `line_for` gives the warning near the line and the tell when a
## navigator aboard holds the course.

## Why the vessel drifts now: no current, the whole push (nobody aboard), the steered share, held
## by a navigator, or the wrong wind in a set sail.
enum Mode {
	NONE,
	PUSHED,
	STEERED,
	HELD,
	WRONG_WIND,
}

var offset_tiles: float = 0.0
var tuning: DriftTuning = DriftTuning.standard()
## The host's, sent to every peer: why the vessel drifts now.
var mode: Mode = Mode.NONE
## Plan time when a navigator last began holding the course (-1: never), on every peer.
var held_at_s: float = -1.0
## con-mas-cuento: how many times this peer has seen the course taken up again on this crossing.
var times_held: int = 0
## un-texto-a-la-vez: whether the course was last taken up again by a navigator who had been off the vessel (not
## by the wrong wind letting go).
var back_aboard: bool = false
## a-bordo-con-nombre, this peer: who has been in the water since the course was lost, and who had been when it was
## taken up again.
var _overboard: Dictionary[int, bool] = {}
var _fell_in: Dictionary[int, bool] = {}
## Host, las-rarezas: the party left knowing its position (the GPS's reading), so whoever is aboard
## holds the course as a navigator does.
var fixed: bool = false

## The run flag the GPS's reading sets; the first crossing that can drift spends it.
const FIX_FLAG: StringName = &"gps_rumbo"


## Host: `delta` seconds of push on `crossing`.
func step(crossing: Crossing, delta: float) -> void:
	var cap: float = cap_of(crossing.route)
	if cap <= 0.0 or delta <= 0.0:
		return
	_note_overboard(crossing)
	_set_mode(mode_of(crossing), crossing)
	offset_tiles = minf(offset_tiles + rate_of(mode, crossing.route) * delta, cap)


## Host, as a crossing starts on `route`: spends the GPS's reading in `record`, if the run has one and
## the route has a current to be pushed by. Any other crossing leaves it for a later one.
func take_fix(route: RouteData, record: RunRecord) -> void:
	if record == null or cap_of(route) <= 0.0 or not record.has_flag(FIX_FLAG):
		return
	fixed = true
	record.clear_flag(FIX_FLAG)


## Tiles per second the vessel drifts now.
func rate(crossing: Crossing) -> float:
	return rate_of(mode_of(crossing), crossing.route)


## Host: why `crossing` drifts now (what `rate` reads).
func mode_of(crossing: Crossing) -> Mode:
	var route: RouteData = crossing.route
	if route == null or route.current_tiles_per_s <= 0.0:
		return Mode.NONE
	if crossing.sail.state == CrossingSail.State.SET and crossing.sail.in_squall_window(crossing):
		return Mode.WRONG_WIND
	var aboard: Array[PlayerBody] = riders_aboard(crossing)
	if aboard.is_empty():
		return Mode.PUSHED
	for body: PlayerBody in aboard:
		if fixed or is_navigator(body):
			return Mode.HELD
	return Mode.STEERED


## Tiles per second `route` drifts in `drift_mode`, the same sum on every peer.
func rate_of(drift_mode: Mode, route: RouteData) -> float:
	if route == null or route.current_tiles_per_s <= 0.0:
		return 0.0
	var push: float = route.current_tiles_per_s * maxf(route.drift_multiplier, 0.0)
	match drift_mode:
		Mode.PUSHED:
			return push
		Mode.STEERED:
			return push * clampf(tuning.steered_factor, 0.0, 1.0)
		Mode.WRONG_WIND:
			return push * maxf(tuning.wrong_wind_factor, 0.0)
	return 0.0


## Clients: `delta` seconds of the push the host last named, run forward until its next message (the
## sea's look and the gauge slide smoothly); never past the line.
func extrapolate(crossing: Crossing, delta: float) -> void:
	var cap: float = cap_of(crossing.route)
	if cap <= 0.0 or delta <= 0.0:
		return
	_note_overboard(crossing)
	offset_tiles = minf(offset_tiles + rate_of(mode, crossing.route) * delta, cap)


# Who is in the water now, on every peer: they are not cheered for a course that somebody else takes up again.
# segunda-lectura: a fall while the course is held costs nobody the course, so it is not one to come back from.
func _note_overboard(crossing: Crossing) -> void:
	if mode == Mode.HELD:
		return
	for peer: int in crossing.peers():
		if CrossingCalls.in_water(crossing, peer):
			_overboard[peer] = true


## How far toward the overshoot line the vessel has drifted, 0 to 1 (0 on a route with no current).
func share(route: RouteData) -> float:
	var cap: float = cap_of(route)
	return clampf(offset_tiles / cap, 0.0, 1.0) if cap > 0.0 else 0.0


## Whether the vessel is still being pushed now (the push the host named is above 0).
func pushing(route: RouteData) -> bool:
	return rate_of(mode, route) > 0.0


## Whether the HUD warns: still pushed, and past the tuning's share of the way to the line.
func warning(route: RouteData) -> bool:
	return pushing(route) and cap_of(route) > 0.0 and share(route) >= tuning.warn_share


## The crossing HUD's drift line now, or "": the tell for `text.line_s` after a navigator aboard
## starts holding the course, else the warning while the vessel is pushed past the warn share.
## a-bordo-con-nombre: as rider `viewer` reads it (0: whoever came back aboard). Whoever is in the water is not told
## that the course is held.
func line_for(crossing: Crossing, text: CrossingText, locale: String, viewer: int = 0) -> String:
	if crossing == null or text == null or cap_of(crossing.route) <= 0.0:
		return ""
	var now: float = crossing.elapsed_s
	if mode == Mode.HELD and held_at_s >= 0.0 and now >= held_at_s - Crossing.EPSILON_S and now < held_at_s + text.line_s:
		if viewer != 0 and CrossingCalls.in_water(crossing, viewer):
			return ""
		if back_aboard and _came_back(crossing, viewer):
			return crossing.words.line(crossing.session(), "rumbo_otra_vez", text.drift_held_again, locale, maxi(times_held - 2, 0))
		return crossing.words.line(crossing.session(), "rumbo", text.drift_held, locale, maxi(times_held - 1, 0))
	if warning(crossing.route):
		return CrossingText.pick(text.drift_warn, locale)
	return ""


# a-bordo-con-nombre: whether the words of whoever climbed back dripping are `viewer`'s: a navigator's, the only
# rider's, who may hold the course by the GPS's reading, or those of anybody else who was in the water too. The others
# never left the deck.
func _came_back(crossing: Crossing, viewer: int) -> bool:
	return viewer == 0 or crossing.peers().size() <= 1 or _fell_in.has(viewer) or is_navigator(crossing.body_of(viewer))


func _set_mode(next: Mode, crossing: Crossing) -> void:
	if next == Mode.HELD and mode != Mode.HELD:
		held_at_s = crossing.elapsed_s
		times_held += 1
		back_aboard = times_held > 1 and mode != Mode.WRONG_WIND
		_fell_in = _overboard
		_overboard = {}
	mode = next


## Whether the drift reached the route's overshoot line.
func overshot(route: RouteData) -> bool:
	var cap: float = cap_of(route)
	return cap > 0.0 and offset_tiles >= cap - Crossing.EPSILON_S


## Whether the crossing that left `result` on `route` was carried past the next island: its offset
## reached the route's overshoot line. la-corriente: read from the line and the offset alone, not the
## route's own current, because the landing asks it of the route as the content holds it (a raft's has
## none) while the crossing rode the Stream's or the Strait's (`with_current`); a crossing that never
## drifted has an offset of 0.
static func result_overshot(result: CrossingResult, route: RouteData) -> bool:
	if result == null or route == null:
		return false
	var line: float = maxf(float(route.overshoot_tiles), 0.0)
	return line > 0.0 and result.drift_offset_tiles >= line - Crossing.EPSILON_S


## A copy of `route` riding `push` tiles a second east, for a vessel with less current of its own;
## swimmers' routes, routes with as much current of their own or more, and a push of 0 come back as
## they are (the same object). The Strait (EstrechoPass.strait_route) and the Gulf Stream on mid and
## far crossings (la-corriente) give their current through it, so the route's drift factor scales it
## and its overshoot line holds.
static func with_current(route: RouteData, push: float) -> RouteData:
	if route == null or push <= 0.0 or route.riders_swim or route.current_tiles_per_s >= push:
		return route
	var copy := route.duplicate() as RouteData
	copy.current_tiles_per_s = push
	return copy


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
	if body.inventory == null or tuning.navigator_capabilities.is_empty():
		return false
	for capability: DataEnums.Capability in tuning.navigator_capabilities:
		if body.inventory.capability_slot(capability) < 0:
			return false
	return true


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


## Clients and joiners: the host's mode. Anything but a known mode is dropped.
func read_mode(value: Variant, crossing: Crossing) -> void:
	if not value is int or value < 0 or value >= Mode.size():
		return
	_set_mode(value as Mode, crossing)
