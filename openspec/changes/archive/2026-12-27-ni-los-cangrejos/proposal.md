## Why

Seen in a whole run played out in pictures (2026-12-23, seed 7101, island 5): with the hurricane blowing at night, the crab raid came as on any other night and its line said what it always says: "¡Cangrejos, y vienen en brigada! Al agua o a la candela." The goal at the top of the same screen said "Aguanta aquí a que pase", and the storm's bar "Sube el mar: lejos de la orilla".

Neither of the two things the line sends you to is there in a hurricane. No fire stays lit out in it, the sea comes up the beach and hurts whoever is in it, and leaving the roof costs health every second. So the raid took the only place the game itself had sent the player to, with no answer left.

The resort's dogs have kept to their den in the hurricane since they were made. The crabs do now too.

Seen beside it, with two players on that key (same day): eight seconds before the hurricane, under its green sky, both said the joke for rain with the sun out, "Agua con sol: se casa la hija del diablo". It was written for a squall, and it took the bubble at the moment a roof is what matters.

## What Changes

- While the hurricane blows, no raid comes out of the nest. The night's raid waits, and its wait does not run: if the night outlasts the storm, it comes after it, with its warning.
- A wave that stands at the nest when the storm comes in goes back in. One that is out goes home.
- The first drops of a hurricane get no line about the sun. A squall's keep theirs.
- Any other weather changes nothing, and neither does any number of the raid.

## Capabilities

### New Capabilities

### Modified Capabilities
- `creatures-ai`: a new requirement beside "Night raid", "No raid in the hurricane".
- `weather-daynight`: "Rain with the sun out" says that a hurricane's drops are not a squall's.

## Impact

- `game/scripts/ai/raid_director.gd`, `game/scripts/ai/threat_tuning.gd` and `game/resources/threat_tuning.tres` (`den_weather_ids`).
- `game/scenes/ui/squall_forecast.gd`.
- Only the storm key has a hurricane, so no other island changes.
- Tests: `test_ni_los_cangrejos_solo.gd`, `test_la_hija_del_diablo_solo.gd` (one player, offline).
