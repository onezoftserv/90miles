# la-marea-avisada: the last tide is told from the landing

## Why

The final approach played as one whole stay (2026-12-22, the bar and the buoy, seeds 3, 5, 8 and 11). The sea takes the ground in six minutes, and at the sixth the raft leaves as it stands, mended or not. That clock is the whole island, and nothing at the landing says there is one:

- The bar has no landing line. The first word of the tide comes at 3:00 ("Sube la marea. El banco se 'tá achicando por la orilla."), with half the time gone. Until then all there is to see is an arrow and three pips, thirteen pixels wide, beside the clock.
- The buoy's line says to hold on, and not to what or for how long.
- How long is left is never said. "Queda el lomo" is up for a minute and a half and reads as a place, not as a time.
- A step that comes while the inventory, the libreta or a menu is open plays its splash and drops its line for good. Mending the raft and minding the bag are what a player does there, so this is likely.

A first-time player walked the bar for its shells and coconuts, 46 s of it, and had no reason to hurry with the raft.

## What Changes

- On landing the player says that the tide is already rising (the swell, on the buoy) and to get to work on the raft.
- The weather window counts the time the ground has left from the landing on, as the hurricane's does: "Marea 5:56", then "Sube la marea 3:00", "Queda el lomo 1:30", and "Se fue el banco".
- A step under a screen or in the dark breaks its wave then, and its line is said after, as the tide then stands.

## Capabilities

### Modified Requirements

- `ui-shell`: "Telling the last tide".

## Impact

- `game/scenes/ui/flood_watch.gd`, `run_hud.gd` (one line), `game/scripts/world/tide_keeper.gd` (`bar_left_s`), `tide_tuning.gd` (`flood_window`), `game/resources/tide_tuning.tres`, `game/resources/chains/final_sandbar.tres`.
- Words only: the tide's times, the kit and the routes stay, and nothing new is sent (a joiner already gets the tide's clock).
