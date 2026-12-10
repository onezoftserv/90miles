# Design: cooling-food

## Shape

- `coco.tres` (three uses), `mango.tres`, `guanabana.tres`, `sea_grapes.tres`: one `METER_ADD` on `HEAT` with a negative amount, last in each use's effects so the existing effects keep their places.
- `UseOutcome.cools(effect)`: a `METER_ADD` on `HEAT`, negative, at once, no delay. `UseOutcome.tried` accepts it, so the dry run applies it to the scratch meters (heat stops at 0) and `changes_nothing` sees whether it would move Calor by a whole point.
- Nothing else: `EffectApplier` already adds a negative amount to any meter, `EffectLine` already prints any meter change, and the change floats already show any meter.

## Decisions

1. **At once.** See proposal call 1.
2. **Heat is the one meter whose loss is the benefit.** Every other loss (rum's energy, seawater's thirst) still counts as "doing something" and is never dry-run, as before; only a loss of heat is weighed, because only there is "nothing to lose" a reason to keep the item.
3. **Last in the list.** Tests and the effect line index effects by position; appending keeps every existing index.
4. **Amounts follow the water in the fruit**: the coconut most, the cracked one half, the grapes least (they stack by ten).

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's study document and `docs/REFERENCE_DST.md`. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words):
  - *Overheating* (as summarised in `docs/REFERENCE_DST.md`, "cold food" among the things that push body temperature down): eating something cold lowers temperature for a while. Borrowed: food as a cooling tool. Changed: a single drop at once on our 0–100 Calor, with our own amounts. Rejected: a cold side and a temperature that drifts back toward the food's.
  - The study names the file it read the idea from (`components/edible.lua`); it was not opened here.
- **Brogue CE** (from the project's notes, not its source): its check that warns before eating when not hungry is already ours (`damage-feedback` "A use that changes nothing is refused"); this change extends that check to cooling.
- **Shattered Pixel Dungeon, DCSS**: nothing borrowed or rejected.

## Risks

- Fruit is now useful at full hunger, so a player may eat through their food at midday and be short at night. That is the intended trade.
- Coconuts were already the best single item; this makes them better. If they dominate, lower the amount in `coco.tres`.
