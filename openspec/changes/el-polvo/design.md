# Design: el-polvo

## References

- **Don't Starve Together** ([Crafting](https://dontstarve.wiki.gg/wiki/Crafting) page for what a placed structure is; the puff itself is [unverified] on the wiki and from the game as played): a structure placed from the crafting menu appears with a puff of smoke and a bounce. Borrowed: the puff and the landing.
- **Shattered Pixel Dungeon** `effects/Speck.java` (dust and smoke specks thrown on events, each fading as it spreads): borrowed the idea of a few spreading specks that fade, instead of a drawn animation.
- **Brogue CE** and **DCSS**: building is not part of either; nothing to borrow.

## Decisions

- D1. The puff is a child of the site's parent at the site's position, so it stays where the work was even as the site leaves the tree.
- D2. The landing scales the structure's `Look` child, never the structure, so collision and interaction areas are untouched.
- D3. A client's puff is gated on `_saw_work`: any progress seen before the build. The host sends progress while work goes on, so every client watching gets it; a late joiner's first state is already built.
- D4. A spawned structure (placed at a bench) reaches a client through the spawner after the site's state; the client's puff is drawn without a look to land.
