## Why

In the last half minute before a squall the first drops are drawn over the whole view, and the noon sun is still out: Calor goes on climbing and a player on a raft gets a sunstroke in what looks like rain (seen in three whole runs, pictures 65, 174 and 211). The rule is meant (`bajo-el-agua-no-hay-sol`, decision 3: the minute before the squall is still sun, as it is for the still), but nothing on screen says so, and the player's own line at that moment is about seeing two suns.

## What Changes

- Once a run, when a squall's first drops fall on a player who stands in the noon sun, that player says so: rain with sun, and the sun burns as before. Cubans have a saying for it (the devil's daughter is getting married). Four lines, Spanish and English, the one not heard before first.
- Nothing in the rules changes: Calor, thirst, the burn, the wet clothes and the still are as they were.

## Capabilities

### Modified Capabilities

- `weather-daynight`: one more requirement.

## Impact

`storm_ramp.gd` (`first_drops`), `squall_forecast.gd`, `squall_pressure_tuning.gd` and its `.tres` (four lines), one test. Text on this peer's screen only; nothing is sent or saved but which lines this player has heard.
