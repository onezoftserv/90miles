## Reference games

- **Shattered Pixel Dungeon** (`scenes/GameScene.java`, `create`): heaps are drawn after the ground and before the walls, and a level's grass never covers one. Borrowed: what can be taken is always on top of what only grows.
- **Brogue CE** (`IO.c`, `getCellAppearance`): each cell shows what has the best draw priority, and an item beats foliage once the player sees the cell. Borrowed: the same order between a find and a plant, told by what the thing is.
- **DCSS** (`tilepick.cc`, `tileidx_item`): one tile a cell, so nothing hangs over a neighbour. Rejected: our crowns are wide on purpose.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`; the wiki's "Evergreen"): trees hide what lies behind them and the player turns the camera to look. Rejected: our camera does not turn.

## Decisions

1. **By the group that is there already** (`in_plain_sight`), which houses and palms read. The trees now read it too, so the next thing that joins is seen past both.
2. **The things are not moved.** Keeping the pages off covered ground would deal every page of every seed again, and leave the mangrove, which is all trees, with nowhere to lay them.
3. **The very cell is cleared.** A crown before a page opens; a trunk or a bush on its own cell stands over it and no hole would show it. Only that one piece goes, as a machete's cut takes it.
4. **A memorial's rite point stays out** until a flower is cast there: it draws nothing, and a tree would open round bare ground.
5. **What is hidden on purpose stays hidden**: a buried find, a dug-in animal and a pick-up under something.

## Solo

The tests are one offline player walking to each page of a mangrove.
