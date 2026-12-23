## Why

A player spends the night of every island with their eyes closed, and what they see for those twenty to thirty seconds is four lines of text on a dark screen. Nothing says who else of the party lies down but a count, and the night is only a number that runs. At the dominoes table the same lines stood in the middle of the open screen, with no window behind them, over the player and the table they had just sat down at.

## What Changes

- Over the lines of a sleeper stands a picture of the rest: everybody of the party who sleeps, in their own look, sat asleep by the fire they sleep by, in a palm's shade by day, or the family's bed with its net down.
- Under it runs the day's strip of the HUD's clock, whose marker goes along the night as the night does.
- The "z" rise from this player's own head.
- The lines of a player at the dominoes table stand in a window under the objective, off the player and the table.

## Capabilities

### New Capabilities

### Modified Capabilities

- `ui-shell`: what a resting player sees over the closed eyes, and where the lines of the dominoes table stand.

## Impact

`game/scenes/ui/rest_picture.gd` (new), `rest_overlay.gd`, `game/scripts/world/rest_keeper.gd` (tells the picture who sleeps; no rule of resting changes). Drawing only, on this player's own screen; nothing is sent.
