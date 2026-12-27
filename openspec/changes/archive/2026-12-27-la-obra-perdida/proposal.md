## Why

A solo run that is put away goes on from the shore of its island: the raft half built and everything found there are gone, and the thirst, the hunger and the tiredness of building it stay. That was a fair price while a night asked for half the water. Since `a-solas` a player alone is a fifth thirstier at every hour, and the price became the run.

Counted with the careful run bot alone, seeds 7201 to 7220, put away once on the first island between five and nine minutes into it, and gone on with:

| | die of thirst on the first island | land in Florida |
| --- | --- | --- |
| nobody leaves | 0 of 20 | 11 of 20 |
| before `a-solas`, left once (seeds 7201 to 7210) | 0 of 10 | 10 of 10 |
| now, left once | 13 of 20 | 6 of 20 |
| with this change, left once | 6 of 20 | 11 of 20 |

"Guardar y salir" is what somebody presses who has to go to work. It should not cost them the run.

## What Changes

- Whoever goes on with a run has at least 85 of every 100 points of the thirst, hunger and energy that they landed with. Left again on the same island, 85 of every 100 of what they last went on with. So does each companion, of its thirst and hunger.
- The question behind "Guardar y salir", alone, and the players' guide say so.
- What was lost otherwise stays lost: health, Ánimo, wounds, the hours, what was eaten of what they brought. Whoever lay dying is as they were.
- No number of a run that nobody leaves changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `core-services`: a new requirement, "The lost work is given back", and "Going on undoes nothing" names it.
- `coop-networking`: "A friend who leaves first" names it too.

## Impact

- `game/scripts/run/run_save.gd`, `game/scripts/run/run_save_tuning.gd`, `game/resources/run_save_tuning.tres`. The party's run (`party_save.gd`) goes by the same function.
- `game/scenes/ui/pause_menu.gd` and its English; `docs/release/guide.es.md`, `guide.en.md`, `docs/GAME_DESIGN.md`, `docs/REFERENCE_DST.md`.
- The v2 plan `la-lata` holds a copy of "Going on undoes nothing": it gets the same words.
- Tests: `test_la_obra_perdida_solo.gd` (one player, offline), `test_la_pausa_larga.gd`.
