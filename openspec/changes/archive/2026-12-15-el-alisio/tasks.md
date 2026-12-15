# Tasks: el-alisio

Built on 2026-12-12 after `tarp-sail` (its tasks 4.2). Archive it after `tarp-sail` is archived (PR #182): its delta modifies "Trade wind after the squall", which tarp-sail adds.

## 1. Data
- [x] 1.1 `weather/brisa.tres`: trigger `PHASE_ROLL`, `roll_weight` 0, `family_weights` {reef: 1.0, coast: 0.25}, `allowed_phases` [day]; description and hint name the reef's mornings
- [x] 1.2 `routes/tarp_sail.tres` description and the `tarp_sail` row hint of `chains/reef_traps.tres`: the breeze also rises some mornings out on the reef

## 2. Code
- [x] 2.1 `WeatherCycle`: `NO_FAMILY`, `family_source`, `chain_family()`; `_weight` and `chance_of` read `chain_families` and `family_weights` for the family
- [x] 2.2 `WeatherCycle.seed_rolls`, `roll_seed` and `on_phase_started(phase, day)`: a seeded cycle's roll draws from its own SHA-256 dice; an unseeded one from its generator
- [x] 2.3 `WorldSky.start_at` seeds the rolls; `_on_phase_changed` passes the clock's day
- [x] 2.4 `IslandTravel.chain_family()`; `GameShell._enter_run` sets `family_source` on the host beside `islands_source`
- [x] 2.5 `RunHud.refresh_weather` and `RunHud.wind_name`: a weather in which sails work names itself after the squall's name and the forecast hint

## 3. Tests
- [x] 3.1 `test_el_alisio.gd`: the weighted roll by family and phase, `chance_of` with a family, a chain-limited weather with no family, the seeded roll (same seed and place, same draw; the place's own dice; an unseeded cycle unchanged), the shipped brisa's data and chances, the crossing's squall chance unchanged, a client never rolling; the window names the brisa, fits "Trade wind" in English and gives way to the forecast
- [x] 3.2 `test_el_alisio_solo.gd` (exactly 1 player, offline, through the shell on the real reef): the run's seed seeds the rolls; a reef morning brings the trade wind on a seed whose dice say so, the window reads "Brisa", a raft with the sail fitted launches as the tarp sail; the sandbar's mornings never bring it
- [x] 3.3 Re-pin `test_tarp_sail_route_solo.gd` (the brisa is in the phase roll now, weighted to the reef)
- [x] 3.4 Weather, sky, squall, HUD, tarp sail, drift, heat and run-bot test files run one at a time

## 4. Docs
- [x] 4.1 `docs/GAME_DESIGN.md` weather table: the trade wind's row
- [x] 4.2 `TASKS.md`: the trade wind on the phase roll by chain ticked under `tarp-sail`, and an entry for `el-alisio`

## 5. Later
- [ ] 5.1 Weights for the chains still to build (mangrove, rock, lighthouse, storm, shipwreck, final)
- [x] 5.2 A light wind loop on the island while the trade wind blows (`el-ambiente`'s bank), and the palms leaning (`Tell.PALMS_LEAN`): built by `palmas-al-viento` (2026-12-13)
