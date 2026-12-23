## Why

The final difficulty check of v1 (2026-12-23) measured every kind of player again, with healing, companions, sleep and the inland finds in. One is clearly outside its target: the careful player alone, who should win 35 to 55% of runs, wins about nine in ten. Everybody else is inside their target or within noise of its edge.

## What Changes

- **Alone, thirst presses harder.** With nobody else in the run, alive or dead, thirst drains a fifth faster at every hour, and the night takes nothing off it (it halved it).
- **A party changes in nothing**, and neither does the last one left of it.
- **The sea's help weighs more.** Each Experiencia level takes 5% off thirst and hunger, not 3%, so the player who keeps losing is as well off as before. The Recuerdos page and the summary already say the number out of the data.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: "Thirst", "Solo play".
- `endings-progression`: "Experiencia levels (world easing)".
- `crossing` and `crafting-inventory`: the lone player's thirst in four scenarios.

## Impact

- `survival_tuning`, `survival_rules.gd`, `meter_context.gd`, `player.gd`, `experiencia_tuning`. No new word on screen: the thirst bar's arrow reads the rate as it is.
- Docs: `GAME_DESIGN.md` §4, §7 and §14.
