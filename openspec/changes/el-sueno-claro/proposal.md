# Proposal

## Why

The owner's hand playtest (2026-12-16, host and client windows on one laptop): "when sleeping there is just a black screen". The "Eyes closed" requirement promises lines over the cover ("Durmiendo…", the party count, "Cualquier tecla pa' levantarte"), but in a real run none of them was ever seen. The `RestOverlay` is a child of the island's `RestKeeper`, and the island lives inside the shell's world `SubViewport`; a `CanvasLayer` draws into the viewport it sits in, so the lines were painted into the world's picture, which the shell's `ScreenFade` (in the window's viewport, layer 8) covers whole. The unit tests built the fade and the keeper in one viewport, so they passed. Even there, two CanvasLayers on the same layer stack by each one's index among its own siblings, not by tree order, so the overlay could also land under the fade.

## What Changes

Drawing only: no synced value, simulation number or behaviour changes.

- The keeper moves its overlay beside the shell's fade (the window's viewport) the first time it finds the fade, and frees it when the island goes.
- The overlay gets a layer of its own, 9, above the fade (8); the pause menu moves to 10 and the host-lost screen to 11, so their order is unchanged.
- Over the closed eyes, the hour shows above the title and ticks (six times faster while the party sleeps, so the night is seen going by), and three "z" rise and fade beside the title, in whole-pixel steps.
- The standing hint and the short lines never show through a cover that is not the rest's own (travel, the run's end).

## Capabilities

### Modified Capabilities

- `ui-shell`: "Eyes closed" says where the lines are drawn and adds the hour and the "z".

## Impact

`scripts/world/rest_keeper.gd`, `scenes/ui/rest_overlay.gd`, `scenes/ui/pause_menu.tscn`, `scenes/ui/host_lost_screen.tscn`; tests in `test_rest_and_sleep_solo.gd` and `test_rest_and_sleep_island.gd`. Solo: a lone offline player sees the same lines, hour and "z" (tested).
