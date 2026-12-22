## Why

An Ex-militar or El Recomendado who ran out of energy ashore never got it back by standing still. Their oficio wears energy a little all the time, and that wear was taken as energy spent, which starts the breather's 5 s wait again. It came every step, so the wait never ended: with energy 0 and no food they could only crawl, until thirst killed them. Everybody else gets 12 energy from 30 s of rest.

## What Changes

- **An oficio's manía is wear, not an effort** (`SurvivalMeters.wear`): it takes what it took, and the breather goes on. The amounts do not change.
- **The run bot can play any oficio** (`--oficio=<id>` in the run-bot table), which is how this would have been seen before.
- **Solo:** the case is one player offline; co-op is the same, the host ticks every player.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: "Catching your breath" and "A background's manía".

## Impact

- `scripts/components/survival_meters.gd`, `scripts/crafting/oficio.gd`.
- Tests: `test_el_aire_de_todos.gd`; `tests/helpers/run_bot.gd` and `tests/manual/run_bot_table.gd` for the option.
- Only the Ex-militar and El Recomendado play differently. Numbers before and after in `design.md`.
