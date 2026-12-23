## Why

The last crossing has a choice made for it: the lights of the true shore burn steady ahead, and false ones flicker to one side for whoever has hope enough to see them. Nobody has ever seen either. Both are drawn 6 px under the sea's top edge, behind the day and mile panel, and so is the line that says the false ones are not getting any closer. And the false ones stand to the east in every run: their side is read from the crossing's length, and every last crossing of a route lasts the same. The test gave it lengths no crossing has.

## What Changes

- The lights, their mark and the shore under them stand in the band the HUD leaves free at sea, under the objective row and over the crossing's strip. They are lamps now, 2 px each with a gleam on the water, and the true ones have a low line of land behind them.
- The line about the false lights is said on the crossing's own line, with the others.
- The side the false lights stand on is dealt from the run's seed and the crossing's number: about half the runs each way, the same for every player.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `crossing`: "False lights": where they are drawn, how the side is dealt, where the line shows.

## Impact

`false_shore.gd`, `false_shore_view.gd`, three lines in `crossing_hud.gd`. The cost of following them does not change, nor who sees them; nothing is sent.
