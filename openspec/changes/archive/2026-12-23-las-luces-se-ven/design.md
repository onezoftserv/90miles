## Reference games

- **Shattered Pixel Dungeon** (`GameScene.java`: `uiCamera` and the toolbar's height taken off the view), **Brogue CE** (`Rogue.h`, `DCOLS`/`DROWS` apart from the side bar and the message rows) and **DCSS** (`viewgeom.cc`): the map never runs under the panels, so nothing that matters is hidden by one. Our sea runs under the HUD on purpose, so what must be seen has to be placed where no window is. Borrowed as a test: the windows are asked, not remembered.
- **Brogue CE** (`Globals.c`, the will-o'-the-wisp and its flickering light): a light to be wary of that comes from wherever the dice put it. Borrowed: never always from the same hand.
- **Don't Starve Together** (the wiki's "Sanity" and "Shadow Creatures"; `docs/REFERENCE_DST.md`): each player sees their own visions. Already ours (`fe-en-la-orilla`); unchanged.

## Decisions

1. **The free band, y 45 to 67 of 360.** The objective row ends at 42 and the crossing's strip starts at 68; the thread that redraws the strip confirmed both. The raft's window covers the left up to x 136 and the crew's the right from x 526, so a shore's middle keeps 36 px inside the sea.
2. **Not in the sky.** The sea is seen from above and has no horizon; the band is the farthest water the player can see all of. A line of land behind the true lights says what they are, by day too. The false ones have none: that is the tell for who looks well, besides the flicker.
3. **The side from the seed and the crossing's number**, both on every peer. The length was the only thing they shared when this was written (2026-12-13); the run's seed has been in the world state since. A party sent back by the coast guard may find them on the other side.
4. **The line goes on the crossing's row**, after what is about to hit and what the cutter says. A second line of its own under the lights would stand on the strip.

## Difficulty

The cost is as it was (0.6 of the pace while 2 tiles off on their side), but the lights can now be followed, or fled from, on purpose. The bot steers by hazards and never by lights; with the side dealt it spends as long on the wrong side as before.

## Solo

The rule and the picture are the same with 1 player offline; the tests of the place and of the side are played alone.
