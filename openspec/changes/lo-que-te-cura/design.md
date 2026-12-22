## Reference games

- **Shattered Pixel Dungeon** (`Bleeding.desc`, `Poison.desc`): each ailment has a description one tap away. Rejected as the only way: a tap in the middle of a fight is a menu, and the rows here are read, not tapped.
- **DCSS** (`player.cc`, `poison_player`): a warning the moment the poison takes, stronger when it would kill. Borrowed: say it as it starts.
- **Brogue CE** (`Combat.c`, `addPoison`): one short message, only when the poison starts and not while it is on. Borrowed: once a wound.
- **Don't Starve Together** (wiki: Character Quotes): the character says what is wrong in their own voice. Borrowed: spoken over the player, so a teammate with aloe hears it too.

## Decisions

- **It grows out of the burn's line** (`quemao`): the same bubble, the same synced statuses, so every peer says it with nothing new sent.
- **Once an island without the cure, every time with it.** The first teaches, and would nag in a fight. The second is something the player can do now.
- **The cure is read from the item's own effects**, so an item that stops curing stops being named.
- **An unnamed plant is not given away** (`PlantLooks.hides`). The line without the cure does say "noni": knowing the word is not knowing which fruit it is.
- **Worst first** when two start together; the other is said when the bubble goes.
- **Solo.** The one player says it, offline.
