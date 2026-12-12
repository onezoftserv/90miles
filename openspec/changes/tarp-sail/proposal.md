# Proposal: tarp-sail

## Why

"Tarp sail: raft + sail + trade wind; wrong wind drifts you east; raft-sized" (`docs/GAME_DESIGN.md` §7, §5 "Trade wind: sails work, raft drifts east if unsteered") is one of the last three escape routes not built. Half of it exists: the *Vela de lona* is a raft fitting (`vela-de-lona`: a set sail runs the crossing's clock ×1.25, a squall rips a sail left set). What is missing is the wind (no trade-wind weather exists: only calm and squall), the route itself, and any drift at all (the crossing records 0 on every crossing; `CrossingResult.drift_offset_tiles` is never written).

## What Changes

- **The trade wind (`brisa`).** A new `WeatherData` state: sails work, heat ×1 (not calm's ×2), clear, palms lean. It is never rolled: every squall is followed by 180 s of brisa, then calm (`squall.followed_by_weather_id` becomes `brisa`). The phase roll keeps its draws, so every seeded test keeps its weather.
- **Route `tarp_sail`** (`game/resources/routes/tarp_sail.tres`): a BUILD_SITE route started by the raft itself, needing the raft built, fitted with the sail (new condition kind `STRUCTURE_FITTED`) and the trade wind blowing (`WEATHER_IS brisa`); found by feeling the brisa. Capacity all (the raft's), vessel the raft (beached with its integrity and fittings), 45–60 s (the raft's is 60–90), the sail's ×1.25 on top.
- **Raft variants.** A launch from the raft (the route named as its recipe) sails the first offered, discovered route from the same structure whose requirements hold for the sender (`IslandRoutes.launch_route`): with the sail up in the trade wind, that is `tarp_sail`; otherwise the raft. The beach treats every route from the raft as the raft's launch (fresh site, cargo stowed).
- **Drift (`CrossingDrift`).** A route with `current_tiles_per_s` above 0 is pushed east: fully with nobody aboard, a quarter while anyone aboard steers, not at all with a navigator aboard (a Maestro, Navegación 2, or compass and charts carried together; the secret broken compass and map never count). A set sail in a squall's window catches the wrong wind: the push ×3, which nothing aboard holds; furl it. The tarp sail rides the trade wind's 1 tile/s. The offset is the host's, sent in the play state, written to the result, capped at the route's `overshoot_tiles` (40). Coast routes have no current and still record 0.
- **Overshoot.** A crossing that reaches the line is carried past the island: the riders land on the next island anyway, each 30 energy down, and the vessel is lost (never beached). Numbers in `game/resources/drift_tuning.tres`.
- **Also built here for the next two changes:** `SKILL_AT_LEAST` in `ConditionCheck` (reads la-practica's level).
- **The reef chain rolls it**: a `tarp_sail` row in `reef_traps.tres` (weight 1, with a hint). The raft stays guaranteed and first.

## Solo

One offline player fits the sail alone (an existing raft job), waits out a squall for the brisa, launches alone and steers by being aboard; a lone navigator cancels the drift. `test_tarp_sail_route_solo.gd` (8 tests, exactly 1 player) finds, prepares (beached raft with the sail, the brisa), launches from the raft and lands on the next island through the real shell.

## Out of scope

- Trade wind on the phase roll (chain weights), drift drawn at sea (the art agent owns crossing drawing), and the board route, which also needs the trade wind.
