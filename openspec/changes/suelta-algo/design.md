## Reference games

- **Shattered Pixel Dungeon** (`Item.doDrop`): drop is one of the actions every item has, and lays the whole stack. Borrowed: the whole stack at once.
- **DCSS** (`drop`, `drop_item` in `items.cc`): a key of its own and a count to choose. Rejected: the count, a menu in real time.
- **Brogue CE** (`dropItem` in `Items.c`): what is dropped lies where you stand, and equipped cursed gear refuses. Borrowed: worn gear refuses, here until it is taken off.
- **Don't Starve Together** (wiki: *Controls*, *Inventory*): dropping is a click on the ground, and food on the ground goes on spoiling. Borrowed: the ground is no icebox.

## Decisions

- **D1, the give button.** It did nothing alone, and "let go of this" is what it means in both cases. No new key to learn or bind.
- **D2, held, like the give.** 0.4 s, so a stray tap drops nothing, and a teammate stepping up cancels it instead of turning it into a gift.
- **D3, as it was.** Uses, freshness and bundles are kept by the host on the thing lying there; a client only needs the bundle's weight, for the full bag's row.
- **D4, no pay for picking up twice.** Pick-up effects are for finding a thing.
- **Solo.** One offline player is the case it was built for; the tests are theirs, and one net test adds the client.
