## Why

The last count of the voices review (21 runs, three profiles of seven runs each, everything of the review in place) finds that 23 in a hundred texts of five words or more were also on the screen in the run just before, down from 39. Most of those are orders and goals, which keep their words on purpose. A few are not, and still have one, two or three ways although a run says them once or twice: the norte coming in, lightning close by, the smoke of somebody not met yet, a squall far off, the sargassum, what sinks, the rope that held, the gull's tip and the cave the tide opens.

## What Changes

- Those lines have more ways: six for what a run says more than once, three to five for the rest, and eight for the ropes. 35 lines in Spanish and English.
- The sargassum, what sinks, the ropes and the gull's tip are remembered from run to run, as the other lines of the crossing are. Until now the ropes began every crossing with the same words.

## Capabilities

### Modified Capabilities

- `ui-shell`: a new requirement, the lines that came back most.

## Impact

- Data: `voz_propia.tres`, `crossing_text.tres`, `overboard_tuning.tres`, `ropes_tuning.tres`, `seagull.tres`.
- Code: `CreatureData.theft_tip_more`, `theft_tip()`; `Crossing.sargassum_line`, `CrossingOverboard.line_for`, `CrossingRopes.line_for`, `MareaWatch` and `RunHud` ask for the way.
- Nothing is sent, and no rule, chance or time changes.
