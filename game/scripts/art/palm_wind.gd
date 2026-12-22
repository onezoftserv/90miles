class_name PalmWind
extends RefCounted
## palmas-al-viento: how far a palm's crown leans in the wind now, as a skew about its trunk base
## (positive leans toward +x, east). Pure: read from the shared sky's weather and clock, the palm's
## cell and the art tuning, with no state of its own (design.md D4), so a palm drawn mid-wind, a
## peer that joins mid-wind and a gull perched on the palm all read the same lean. Drawing only.

## The drawn palms' looks (StructureLook), for a gull that asks where its palm's crown is.
const GROUP: StringName = &"palm_look"


## How much of the full lean the weather gives now, 0 to 1 (design.md D1, D4): a current weather
## that tells PALMS_LEAN eases in over `ease_s` from its start and out over its last `ease_s`; a
## warned one that tells it eases in from its warning. Any other weather gives none.
static func share(weather: WeatherCycle, ease_s: float) -> float:
	if weather == null:
		return 0.0
	var now: WeatherData = weather.current
	if now != null and now.tell == WeatherData.Tell.PALMS_LEAN:
		if ease_s <= 0.0 or now.duration_s <= 0.0:
			return 1.0
		var into: float = clampf((now.duration_s - weather.current_left_s) / ease_s, 0.0, 1.0)
		var out: float = clampf(weather.current_left_s / ease_s, 0.0, 1.0)
		return minf(into, out)
	var next: WeatherData = weather.pending
	if next != null and next.tell == WeatherData.Tell.PALMS_LEAN:
		if ease_s <= 0.0:
			return 1.0
		return clampf((next.warning_lead_s - weather.pending_in_s) / ease_s, 0.0, 1.0)
	return 0.0


## The weather the palms lean in now: the current one if it tells PALMS_LEAN, else a warned one
## that does, else null.
static func leaning(weather: WeatherCycle) -> WeatherData:
	if weather == null:
		return null
	if weather.current != null and weather.current.tell == WeatherData.Tell.PALMS_LEAN:
		return weather.current
	if weather.pending != null and weather.pending.tell == WeatherData.Tell.PALMS_LEAN:
		return weather.pending
	return null


## The side a weather leans the crowns, +1 (east) or -1 (west) (design.md D2): where its
## `wind_push` points, else its `unsteered_drift`, else east. Only the push's x counts.
static func side(data: WeatherData) -> float:
	if data == null:
		return 1.0
	var push: Vector2 = data.wind_push if not data.wind_push.is_zero_approx() else data.unsteered_drift
	return -1.0 if push.x < 0.0 else 1.0


## A palm's sway phase in radians, from its cell, so neighbours do not sway in lockstep (D5): the
## steps of a two-dimensional low-discrepancy lattice (the plastic number's), which keep any two
## neighbouring cells, diagonals too, at least a sixth of a sway apart.
static func phase(cell: Vector2i) -> float:
	return TAU * fposmod(float(cell.x) * 0.7548777 + float(cell.y) * 0.5698403, 1.0)


## The skew of the palm on `cell` at `time_s` of the day clock (design.md D3, D5): the lean, eased
## by `share`, with a sway around it scaled the same way; `still` (reduced flashes) keeps the lean
## with no sway. 0 in a weather that does not lean the palms.
static func skew(weather: WeatherCycle, cell: Vector2i, time_s: float, tuning: ArtTuning, still: bool = false) -> float:
	var amount: float = share(weather, tuning.palm_lean_ease_s)
	if amount <= 0.0:
		return 0.0
	var sway: float = 0.0
	if not still and tuning.palm_sway_period_s > 0.0:
		sway = tuning.palm_sway_rad * sin(TAU * time_s / tuning.palm_sway_period_s + phase(cell))
	return side(leaning(weather)) * amount * (tuning.palm_lean_rad + sway)


## The skew of the palm on `cell` now, from the shared sky (WeatherManager's) and the reduced
## flashes setting. 0 with no sky.
static func skew_now(cell: Vector2i, tuning: ArtTuning) -> float:
	var sky: WorldSky = WeatherManager.sky
	if sky == null:
		return 0.0
	return skew(sky.weather, cell, sky.clock.time_of_day_s, tuning, HurtCues.reduce_flashes)


## Where `point` (relative to the trunk base) is drawn when the palm is skewed by `amount` (D6).
static func crown_offset(point: Vector2, amount: float) -> Vector2:
	return Transform2D(0.0, Vector2.ONE, amount, Vector2.ZERO) * point


## The look of the drawn palm whose trunk base is at `at`, or null. A look answers `nest_point()`.
## A plain Node2D: a creature that named StructureLook would load the sites' scenes in a cycle.
static func palm_at(tree: SceneTree, at: Vector2) -> Node2D:
	for node: Node in tree.get_nodes_in_group(GROUP):
		var look := node as Node2D
		if look != null and look.global_position.distance_squared_to(at) < 1.0:
			return look
	return null


## The cell of a palm whose trunk base is at `global_point`: the one its sway phase is read from.
static func cell_of(global_point: Vector2) -> Vector2i:
	return Vector2i((global_point / float(IslandLayout.TILE)).floor())
