# Proposal: el-recado

## Why

After `el-norte` the still was worth no wins in the run bot's measure (17 of 40 careful solo runs with it, 18 without), and its TASKS follow-up asked for a careful bot that reads the norte's first line. The run logs show why: the bot set its still after the norte's first line, when 120 s were left before the grey sky and a cup takes 150 s of sun. The still never dripped, and putting it up and taking it down cost the launch window. Seed 7: still up 84 s after level 1, grey sky 158 s later with 118 s of sun counted, then 1,000 s at the raft (seen by day, raids, a squad) and death by thirst on the next island. Without the still the same seed wins. Six of the ten careful losses with the still were thirst, against five without.

The norte's first line already says that clouds are coming. A player who reads it does not set a still the clouds will stop, and the bot should play like that player.

## What Changes

- **`NorteTuning` tells ahead.** It gains `seconds_to(level, stay_s, stage, players)` (seconds of stay before a level comes: 0 once it has, INF before the first reef or past the last level) and `seconds_to_clouds(...)` (the same for `cloud_from_level`). These are pure reads with no game rule behind them.
- **The careful run bot reads the norte (on by default).** Once the norte's first level has come, a careful bot does not set a still whose first cup would come after the grey sky (`still_sun_s` of sun against the seconds to the clouds). It also waits only for a cup due before the grey sky. `--norte-read=0` brings back el-norte's bot. Rushers, idlers and novices are unchanged.
- Measured over seeds 1-40, careful solo with the still (`--policies=attentive --sight=11 --water=1`, la-medida's careful player): 19/40 with el-norte's bot, 21/40 with the new one, both inside the careful band (35-55%); drownings fall from 6 to 3. Without the still main is at 20/40 (the rebalance thread's measure), so the still is now worth about a run instead of costing one. Four-player rows are in tasks.md.

## Capabilities

### Modified Capabilities

- `weather-daynight`: ADDED "Reading the norte ahead".
- `build-verification`: ADDED "The run bot reads the norte".

## Impact

- Code: `scripts/world/norte_tuning.gd`.
- Test tooling: `tests/helpers/run_bot.gd` (`norte_read`, `_clouds_left_s`, the still check), `tests/manual/run_bot_table.gd` (`--norte-read`).
- Tests: `test_el_recado_solo.gd` (1 player, offline). `test_run_bot.gd` still passes on its pinned seed 14.
- No game rule, data or balance number changes. No new autoload.
