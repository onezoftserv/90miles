# Design: el-amigo-camina

## Reference games

- **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** take turns: nothing moves between choosing a cell and the throw, so none of them has this question. Nothing borrowed.
- **Don't Starve Together**: a ghost haunts what it stands by ([Ghost Characters](https://dontstarve.wiki.gg/wiki/Ghost_Characters)), with its own place kept by the server. Ours looks from the friend's place, which moves. Nothing borrowed.

## Decisions

**D1. The margin is what a friend walks while the ask is under way.** A guest draws a friend at least 0.075 s late (`HostClock.DELAY_MIN_S`), the line takes its there and back, and a picture of a thirtieth of a second passes at each end. With 0.2 s of line that is a third of a second, and walking goes at four tiles a second: 1.4 tiles. A tile and a half covers it.

**D2. Not for one who runs.** That would take two tiles, and running lasts moments. The spot can be asked for again at once, and is nearly always asked for ahead of the friend, not behind.

**D3. The glass, and not the host.** Letting the host allow a tile and a half more would serve every device, but it changes co-op on a computer, which stays as it is until 1.5. If it is done one day, this number goes back to nearly the whole reach.
