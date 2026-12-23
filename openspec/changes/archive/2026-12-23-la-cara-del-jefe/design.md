## Context

`BossBar` is a layer on the boss itself, on every peer, and `StormBar` a piece of the run HUD that borrowed its measures. Both drew with a dozen calls onto a full-screen control. `lo-que-hace-el-jefe` gave each boss its own lines by what it is doing (`BossBar.key_of`), which is all a face needs to know.

## Reference games

- **Shattered Pixel Dungeon**: `ui/BossHealthBar.java` has a pane for the boss's own sprite at the left of the bar (in its large form) and tints it red once the boss is badly hurt (`bleed`). Borrowed: the face in the corner, and that it changes with the fight. Rejected: health in numbers ("30/80"); ours says what to do next instead, and the notch says where it changes.
- **Brogue CE**: `IO.c` (`printMonsterInfo`) puts a word under each monster's bar, "(Sleeping)", "(Fleeing)", "(Hunting)". We have the same in a sentence; now the face says it as well.
- **DCSS**: `tilereg-mon.cc` (`MonsterRegion::pack_buffers`) lists the monsters in view as their own tiles with their health on them. Borrowed: who it is comes before how much it has left.
- **Don't Starve Together** (wiki page *Malbatross*; our notes in `docs/REFERENCE_DST.md`, "At sea: the sea-bird boss"): a sea boss changes what it does as its health passes certain shares, and nothing on screen says so beforehand. Borrowed: the turn at half health, which el Tigre already has. Added: the mark on the bar, because a player here meets her once a run and has to learn her on the spot.

## Decisions

1. **One window for both** (`BossPlate`), told what to say by whoever owns it. A new boss needs a sheet of three cells, named in its data (`bar_face`), and no code.
2. **Three moods, from the line's key** (`BossBar.mood_of`): the warnings but one are "about to hurt"; asleep and driven off are "out". The one left out is "furious", which lasts the rest of the fight: if the edge were red all that time, a blow would not show.
3. **The edge turns red, the window does not fill with red.** The words stay cream or yellow on the dark window (over 12:1).
4. **Its place is under the rows, not under the card.** The card of the libreta and the chest's note push it down while they are up. Before, it stood where the tallest card would end, always.
5. **As wide as its longest line.** A window that breathes with each sentence pulls the eye to the wrong thing.
6. **Blue for the storm.** Red is health in this HUD; the storm's is the time it has left.
7. **The hurricane's edge never turns red**: the sea takes minutes to come up, and a warning that lasts minutes is not one.

## Risks

- The window covers more of the world than bare letters did, but higher up: it ends at y 80, where the old one ended at 112.
