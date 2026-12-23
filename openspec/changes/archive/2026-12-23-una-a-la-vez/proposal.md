# una-a-la-vez

## Why

The first time a player ever sees an animal they say a line about it: "Un montoncito de arena que camina: hormigas bravas. Ni se te ocurra." It is said once in the life of the install, and most of them teach something that keeps a newcomer alive. The whole-run hunt of 2026-12-23 found that some are never read:

- A second new animal in sight took the place of the first one's line a second later, whatever they were. In seven first runs 14 of 132 lines were cut short, up for 1.2 to 3.2 s of the 4 to 6 s they need: the hammerhead's by a remora's, the jellyfish's by the sea urchins'.
- On landing the same look round begins under the dark screen of the libreta's line, about 2.3 s, so the first line was already going when the picture came back. The other balseros' greeting ("¡Eh, familia! ¡Pa'cá, pa'cá!", or that a hurricane is coming), said once and up for 3 s, was all but gone with it.

## What changes

- One first-sight line at a time, each for its whole time. Those that warn go first, then the nearest. A warning may still cut in on a harmless line, which is then said again.
- A first-sight line waits while the player says something else, and while the picture is covered. An animal whose turn has not come is not marked as seen, so its line is not lost.
- A call said while the picture is covered starts its time when the picture is back.

## Impact

- `game/scripts/run/album_keeper.gd`, `game/scenes/ui/call_windows.gd`, `game/scenes/ui/run_hud.gd`
- Drawing and words only, on each player's own screen; nothing is sent and the simulation does not change.
