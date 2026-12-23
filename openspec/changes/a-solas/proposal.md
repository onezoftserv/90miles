## Why

The final difficulty check of v1 (2026-12-23) measured every kind of player again, with healing, companions, sleep, the inland finds and the raft that keeps crabs off all in. On main cde0d3c7 three of the five are over their target: the careful player alone (32 of 40, target 35 to 55%), four careful players (39 of 56, the same target) and the veteran (37 of 40, at most 65%). What they share is the night: thirst ran at half, and good players travel in the dark.

## What Changes

- **The night takes a tenth off thirst, not half**, for a party of two or more.
- **Alone, thirst presses harder.** With nobody else in the run, alive or dead, thirst drains a fifth faster at every hour, and the night takes nothing off it. The last one left of a party drinks as the party did.
- **The sea's help weighs more.** Each Experiencia level takes 5% off thirst and hunger, not 3%, so the player who keeps losing is as well off as before. The Recuerdos page and the summary already say the number out of the data.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: "Thirst", "Solo play".
- `endings-progression`: "Experiencia levels (world easing)".
- `crossing`, `crafting-inventory`, `island-generation`, `ui-shell`: scenarios that quote a lone player's thirst.

## Impact

- `survival_tuning`, `survival_rules.gd`, `meter_context.gd`, `player.gd`, `experiencia_tuning`. No new word on screen: the thirst bar's arrow is drawn from what the bar does.
- Docs: `GAME_DESIGN.md` §4, §7 and §14.
