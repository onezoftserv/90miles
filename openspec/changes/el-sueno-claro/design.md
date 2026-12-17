# Design

## Context

`RestKeeper` (on every peer, under the island's session) draws its own player's rest with the shell's `ScreenFade` and a `RestOverlay`. The island is in `GameShell/WorldView/Viewport`; the fade and the HUD's menus are in the window's viewport.

## Decisions

- **D1 Move, not `custom_viewport`.** Setting `CanvasLayer.custom_viewport` to the window's viewport drew the lines, but freeing the island then tripped engine errors (`child_order_changed` disconnects on the keeper), which fail the co-op checks. The keeper reparents the overlay beside the fade instead and `queue_free`s it in `_exit_tree`. The overlay keeps the session it steps its line under in a `session` field, since it is no longer under it.
- **D2 Layer 9, menus up one.** Equal layers stack by sibling index, which is not stable across where nodes live. A strict order (world < HUD 3 < screens 5 < fade 8 < rest lines 9 < pause 10 < host lost 11) needs no tree reasoning.
- **D3 The hour and the z.** A black screen says nothing about time passing; the hour does, and it already ticks six times faster while the party sleeps. The z are the same mark every peer sees over a resting body.
- **D4 No lines over someone else's cover.** Now above the fade, the hint could show over travel's cover; the overlay hides while the fade is busy and the rest is not holding it.

## Reference games

- Don't Starve Together (wiki pages "Tent", "Sleeping", "Straw Roll"): sleeping fades the screen while time passes quickly, and the sleeper is shown asleep with drifting "Z"s. Borrowed: the rising z and seeing the time go by. Rejected: a full wake-up cutscene; our rest can be broken any moment by any key.
- Shattered Pixel Dungeon (`actors/hero/Hero.java` `rest`, `ui/StatusPane`): resting keeps the map visible with a status icon. Rejected: our rest is meant to blind the sleeper (raids are heard, not seen).
- Brogue CE (`src/brogue/Time.c` `rest` / `search` turns, the "Resting..." flash message): a short text over a still screen. Borrowed: the title line already did this; the bug was that it was never seen.
- DCSS (`crawl-ref/source/delay.cc` `RestDelay`): resting shows a message and stops on any interruption. Kept as is: any key, a hit or a threat gets the player up.
