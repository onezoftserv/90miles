class_name ClimateState
extends RefCounted
## The clock and weather a player's meters read: day phase, the 10:00-16:00 midday window and the
## weather's heat factor. WorldSky (weather-daynight) writes it from the one clock; tests and dev
## scenes may also set it by hand. One in-game hour is 30 real seconds.

var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY
## In-game 10:00-16:00.
var midday: bool = false
## 2 in scorching calm.
var heat_factor: float = 1.0
## el-caloron: the weather's thirst factor (WeatherData.thirst_drain_mult), 1 in most weathers.
var thirst_factor: float = 1.0
## WeatherData id now falling (squall = rain). WorldSky writes it with the rest; tests may set
## it by hand. crafting-inventory's rain catcher and condition checks read it.
var weather_id: StringName = &""
## empapao: the weather now falling is rain (WeatherData.rain). WorldSky writes it with the rest.
var rain: bool = false
## la-neblina: the sun gets through the weather now (WeatherData.direct_sun). WorldSky writes it.
var direct_sun: bool = true
## el-ciclon: the WeatherData id warned to come next, or empty. WorldSky writes it with the rest;
## a recipe offered only in some weather reads it (`RecipeData.offered_in`).
var pending_weather_id: StringName = &""
## Seconds since dawn on the one clock (hud-clarity's clock row: the strip, the time left and the
## morning and afternoon words). WorldSky writes it with the rest.
var time_of_day_s: float = 0.0
## The run's day count, from 1 at the run's start, never reset by travel (the clock row's "Día 2").
var day: int = 1
## el-ciclon: the weather's push on a body out in the open, in tiles a second (the hurricane's
## (-1, 0)), and the health a second it costs one (the hurricane's 0.5); zero for every other
## weather. WorldSky writes both with the rest; StormExposure reads them.
var wind_push: Vector2 = Vector2.ZERO
var exposed_damage_per_s: float = 0.0
