class_name LandWind
extends RefCounted
## la-tierra-viva: the wind low over the ground, for what grows there (trees, shrubs, grass, brush). It is
## the palms' wind (PalmWind.blow: the trade wind, a storm and its gusts) and, in a sky whose data has a
## `breath`, the small puffs of a hot day: a band of moving air a few tiles wide that crosses the island
## to the east every few seconds and stirs the tips of what it passes. A puff is WindGust's front run the
## other way, a pure function of the day clock and the place, so every peer sees the same one and nothing
## is sent. A palm does not answer a puff: an upright palm still means there is no wind to sail on.
## Never instantiated. Drawing only.

## The view is cut in this many columns, `EVERY_PX` apart from its left edge; land_wind.gdshaderinc has
## the same number.
const COLUMNS: int = 24
const EVERY_PX: float = 32.0
## What bends moves in steps, this many a second.
const FPS: float = 8.0
## A puff every so many seconds at one place (80 a day, so the day's wrap cuts none), and how fast it goes.
const PUFF_PERIOD_S: float = 9.0
const PUFF_PX_S: float = 48.0


## How strong the puff over `x_px` (global) is at `time_s` of the day clock, 0 between two of them to 1.
static func puff(time_s: float, x_px: float) -> float:
	return WindGust.share(time_s, -x_px, PUFF_PERIOD_S, PUFF_PX_S)


## How hard `weather` puffs now, in the trade wind's measure: the data's `breath`, none while a storm with
## a build-up is warned (the hurricane's dead air is its warning).
static func breath(weather: WeatherCycle) -> float:
	if weather == null or weather.current == null:
		return 0.0
	if weather.pending != null and StormRampTuning.for_weather(weather.pending.id) != null:
		return 0.0
	return weather.current.breath


## The wind at one place, `x_px` (global), for a thing that stands by itself (a rag on a pole): the trade wind or
## the storm with its gusts, and the puffs of a hot day. With `still` a storm's gusts are left out.
static func at(weather: WeatherCycle, x_px: float, time_s: float, tuning: ArtTuning, still: bool = false) -> float:
	return PalmWind.blow(weather, x_px, time_s, tuning, still) + breath(weather) * puff(time_s, x_px)


## The wind over each of the COLUMNS columns from `from_x` (global px) at `time_s`, as (how far it bends,
## in the trade wind's measure, east positive; how much of that is a puff or a gust, 0 to 1). `breathing`
## is the share of the puffs that shows (the driver eases it). With `still` a storm's gusts are left out.
static func columns(weather: WeatherCycle, from_x: float, time_s: float, tuning: ArtTuning, breathing: float, still: bool = false) -> PackedVector2Array:
	var found := PackedVector2Array()
	found.resize(COLUMNS)
	var steady: float = PalmWind.blow(weather, 0.0, time_s, tuning, true)
	var storm: StormRampTuning = StormRamp.tuning_of(weather)
	var stormy: bool = not still and storm != null and StormRamp.wind(weather, storm, tuning.palm_lean_ease_s) > 0.0
	for index: int in COLUMNS:
		var x_px: float = from_x + float(index) * EVERY_PX
		if stormy:
			found[index] = Vector2(PalmWind.blow(weather, x_px, time_s, tuning), WindGust.share(time_s, x_px, storm.gust_period_s, storm.gust_px_s))
		elif breathing > 0.0:
			var stirred: float = puff(time_s, x_px)
			found[index] = Vector2(steady + breathing * stirred, stirred * minf(breathing * 2.0, 1.0))
		else:
			found[index] = Vector2(steady, 0.0)
	return found
