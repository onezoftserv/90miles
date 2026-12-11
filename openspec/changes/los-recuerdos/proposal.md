# Proposal: los-recuerdos

## Why

`docs/GAME_DESIGN.md` §14 promises keepsakes, "memories you can start with", unlocked between runs. `KeepsakeData` has existed since the data model, but no keepsake file, no unlock, no choice and no effect was ever built, and the title screen has nowhere to see what carries between runs. This is the second piece of the between-runs layer planned in `la-experiencia`'s design.md (and it folds in the fifth, la-memoria: the page).

## What Changes

- **Six keepsakes as data** (`game/resources/items/*.tres`, hand-drawn icons):

| Keepsake | What it does | How it opens |
| --- | --- | --- |
| Foto de la familia | Ánimo falls 30% slower | Finish your first run, any way |
| Cuchillo del abuelo | A knife that never wears out | Kill a shark |
| Medalla de la Caridad | One free revive per run | Get up again after going down (helped, or alone from a last stand) |
| Nudo del pescador | The raft you ride takes 25% less from rocks and debris | Cross by raft three times |
| Pluma de galleguito | Gulls never steal from you | Get caught by the coast guard |
| Llave del almendrón | You build 20% faster | Land on the other side |

- **Unlocks live in the profile** (`user://perfil.cfg`, sections `recuerdos` and `cuentas`): lifetime counts (raft crossings finished alive, times stood up, captures) and the opened ids. `RecuerdosKeeper` counts this peer's own events in a run; at the run's end the counts go to the profile and every keepsake the record earned opens. The summary says "Nuevo recuerdo: … Escógelo en Recuerdos."
- **The Recuerdos page** (title screen, after "Unirse"): the Experiencia level and its line, runs, landings and furthest island, and every keepsake (opened ones chosen with a press, at most two; closed ones show how they open).
- **Bringing them**: when this peer's player appears, its chosen keepsakes go to the host (`CoopSession.ask_keepsakes`); the host keeps keepsake files only, two at most, no repeats, and equips once: the items go in the bag, the meters learn the Ánimo factor and the free revive.
- **Effects** read the keepsakes a body carries: `Oficio.work_factor` (BUILD_SPEED), `Crossing.hazard_factor` (VESSEL_HAZARD_DAMAGE of living riders), `SurvivalMeters.morale_drain_factor`, `free_revives`; the feather is pure data, a NEGATE counter on the seagull.

## Solo

Every unlock can be earned alone (the medal by standing up from a solo last stand; the feather by a solo capture). `test_los_recuerdos.gd` runs the solo shell with keepsakes chosen, an empty profile, a first run's end and the page from the title.

## Capabilities

- Modified: `endings-progression` ("Keepsakes").

## Impact

- New: `game/scripts/run/recuerdos.gd`, `recuerdos_keeper.gd`, `game/scenes/shell/recuerdos_screen.tscn` and `.gd`, six item files and icons (`tools/art/fixes/items`, `game/assets/art/items`), `game/tests/unit/test_los_recuerdos.gd`.
- Changed: `keepsake_data.gd` (unlock kinds LAND, STOOD_UP, CAPTURED; `free_revives_per_run`, `effect_es/en`), `perfil.gd`, `player.gd` (`keepsake_ids`), `survival_meters.gd` (`morale_drain_factor`), `oficio.gd`, `crossing.gd`, `coop_session.gd` (one any-peer message), `libreta_keeper.gd`, `run_summary.gd`, `summary_screen.gd`, `title_screen` (one button), `game_shell.gd`, `seagull.tres`, `tools/art/item_icons.json` and its test (98 -> 104), title, controls and credits tests (button indexes).
