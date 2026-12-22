## Reference games

- **Brogue CE** (`Items.c`, `itemDetails`): the armor rating a piece would result in, before it is worn. Borrowed: say the outcome in the raft's own number.
- **DCSS** (`describe.cc`, `_equipment_property_change_description`): the change a piece would make to the player's numbers. Borrowed: the change, not the final state, since the raft's state is the list's head line.
- **Shattered Pixel Dungeon** (`WndUpgrade`): before and after, side by side, in a window of its own. Rejected: the list has four lines under its rows.
- **Don't Starve Together** (wiki: Crafting): the menu has a sentence of flavor for each thing. Rejected here: ours exist in the data, and most do not say what the thing does.

## Decisions

- **From the numbers, not written by hand**: one line form for each vessel stat (`RaftWork.STAT_KEYS`), so the words cannot drift from the data. A test holds every raft recipe to having a line that fits, in both languages.
- **The effect goes first**, bright; the cost follows, dimmed when short, as before. The list shows one row fewer and says how many are hidden, as it already does.
- **"(+17 útil)"** is the item line's own form for a cure that is too much.
- **The notice row, not a float over the head.** Tried on screen: the float rises behind the work point's prompt, which is always there when the work ends.
- **Every peer is told**: the raft is the party's. The job's copy on each peer says it before the raft's state moves, so what it added is counted the same everywhere, and nothing new is sent.
- **Only work, not materials, is warned about**: materials come back at a launch.
- **Solo.** The same path, with nothing sent.
