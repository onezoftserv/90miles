# el-mapa-de-un-trazo

## Why

The map page draws the island with two rectangles a cell, and draws all of it again whenever anything on it changes: with friends, each time one of them has walked far enough to move a pixel, while the run goes on under the menu. Measured on a fast machine, one drawing of a reef known whole takes 32 ms, and of a sandbar 8 ms. That is two pictures of the game lost each time, on the host too, and a phone is two to four times slower. It also counts every cell of the island twice a picture to see whether the map knows more.

A finger that brings the map nearer (`el-mapa-con-dos-dedos`) needs a new drawing at every step.

## What Changes

- What the map knows of the island is painted once, as a picture with a pixel for each cell, and the sides of the land that the sea touches are listed with it. Both are made again only when the map knows more, or of another island.
- A drawing of the page is then that picture at the page's size, the coast's lines and the marks: 0.6 ms for the same reef.
- `MapKeeper.count_known` lets the engine count.

## Impact

- Specs: `ui-shell`.
- **It looks the same.** Pictures of the sandbar, the sandbar with the charts and a reef, before and after, differ by one level of 255 at most, where a colour of the charts is rounded.
