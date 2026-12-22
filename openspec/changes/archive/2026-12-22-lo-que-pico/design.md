## Reference games

- **Don't Starve Together** (wiki: Sea Fishing Rod): the character speaks when the fish gets away, and what does not fit the pack drops at their feet. Borrowed: both.
- **Shattered Pixel Dungeon** (`Hero.actPickUp`, `Heap`): what the bag refuses stays on the floor and a line says so. Borrowed: the same.
- **DCSS** (`melee-attack.cc`, a missed blow): a failed act always has a message. Borrowed: the rule.
- **Brogue CE**: no fishing.

## Decisions

- **The path of `robbed`**: a signal on the body, forwarded by the host to the one client it concerns. The client accepts only the known line keys.
- **What does not fit goes by `overflowed`**, the path a craft with no room already uses.
- **The three lines differ**, because the reason differs: a miss, no bite, an empty net.
- **Solo.** The same signal, with nothing sent.
