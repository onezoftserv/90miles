## Reference games

- **Shattered Pixel Dungeon**: `Level.drop` in `Level.java` moves what would fall on a locked or a crystal chest to one of the eight cells round it, so the chest still takes the press. Borrowed: what is laid down gives way to what is worked at.
- **Brogue CE**: `getQualifyingLocNear` in `Grid.c` finds the nearest cell that obstructs no item and holds none, and `Items.c` lays things with it. Borrowed: one function that names the cells that will do, best first.
- **DCSS**: `copy_item_to_grid` in `items.cc` stacks things on one cell, and the pick-up asks which. Rejected: here one press goes to one thing.
- **Don't Starve Together**: a boat is a deck that holds what stands anywhere on it, and when it sinks everything on it is lost (`docs/REFERENCE_DST.md`, "Boat building", "Boat health and leaks"). Borrowed: the whole of the boat counts, and what was aboard is lost with her.

## Decisions

1. **Where it lies**: a dry cell with nothing standing on it, off the raft's berth, within the 2 tiles that make it sail again. Of those, one within a hand (26 px) of the work point and the furthest from it: a job on the raft then takes it from the ground, as it did when it lay on the point itself, and the press beside the raft is the raft's. Moving it further would have made the motor's own job cost a drag it never cost.
2. **No room on a tiny shore**: the berth's own cells, still never the work point's.
3. **Beside any part of her**: the distance is to the raft's whole length (`Raft.length_from`), which the prompts and the bodies already use.
4. **The nearest goes**, then the older one. One a crossing stays, as the table says.
5. **Said before it happens**: the launch prompt names it, as it names the fittings and the job that would be lost. The dragging player learns there that one alone goes.
6. **Captured means taken**: `_beached_result` asks the result's `caught`. Nobody has seen a sound raft land out of a capture except in a made-up result, but the ram does not always break her.

## Numbers

NUMBERS

## Solo

All of it is one player's: a heavy find is dragged, laid and loaded by one, and every test but one is one offline player.
