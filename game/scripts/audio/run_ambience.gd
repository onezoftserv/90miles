class_name RunAmbience
extends RefCounted
## sound-pass audio "Ambience follows place, time and weather" (design D5): the levels (0 to 1, on
## top of each loop's bank level) of the sea, wind and night loops for one player.
## - sea: always, louder while riding a crossing;
## - wind: while riding a crossing, and in a squall (louder), whichever is more; on an island in a
##   breeze weather (palmas-al-viento), softer; and as the norte builds (la-candela-y-el-ciclon), a step
##   for each of its levels;
## - night: during the night phase on an island only.
## - birds (el-ambiente): by day on an island, softer at dawn and dusk, gone at night and in a squall;
## - rain (el-ambiente): in a squall, on an island and at sea;
## - laps (lo-que-trae-la-mar): on a crossing by night, out of a squall: small water on the planks;
## - in fog the sea and the birds are muffled (fog_hush).


static func levels(riding: bool, phase: DataEnums.DayPhase, squall: bool, bank: SoundBank, breeze: bool = false, fog: bool = false, norte: int = 0) -> Dictionary[StringName, float]:
	var wind: float = 0.0
	if riding:
		wind = bank.wind_crossing
	elif breeze:
		wind = bank.wind_breeze
	if not riding and norte > 0 and not bank.wind_norte.is_empty():
		wind = maxf(wind, bank.wind_norte[mini(norte, bank.wind_norte.size()) - 1])
	if squall:
		wind = maxf(wind, bank.wind_squall)
	var birds: float = 0.0
	if not riding and not squall:
		match phase:
			DataEnums.DayPhase.DAY:
				birds = bank.birds_day_level
			DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DUSK:
				birds = bank.birds_edge_level
	var hush: float = bank.fog_hush if fog else 1.0
	return {
		&"sea": (bank.sea_crossing if riding else bank.sea_island) * hush,
		&"wind": wind,
		&"night": bank.night_level if not riding and phase == DataEnums.DayPhase.NIGHT else 0.0,
		&"birds_day": birds * hush,
		&"sea_laps": bank.laps_night_level if riding and phase == DataEnums.DayPhase.NIGHT and not squall else 0.0,
		&"rain": bank.rain_level if squall else 0.0,
	}


## True when `weather_id` is one the bank says blows (thunder, and the wind at its squall level).
static func is_squall(weather_id: StringName, bank: SoundBank) -> bool:
	return weather_id != &"" and bank.squall_weathers.has(weather_id)


## palmas-al-viento D7: true when `weather_id` is one the bank says brings a breeze ashore.
static func is_breeze(weather_id: StringName, bank: SoundBank) -> bool:
	return weather_id != &"" and bank.breeze_weathers.has(weather_id)
