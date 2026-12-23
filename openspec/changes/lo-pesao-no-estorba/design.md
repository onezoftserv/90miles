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

The careful bot (attentive, sight 11), seeds 1 to 20, solo, on the same main with and without this change. With a battery laid beside the raft on the first island, so that it rides in: 3 of 20 land before, 15 of 20 after (before, two runs never ended, held at the raft or at the fire till the two-hour limit; thirteen died of thirst and two of hunger). With nothing beside the raft: 16 of 20 and 16 of 20, the same runs to the letter. So the change gives nothing away: a run with a heavy thing aboard is now about as hard as one without.

## Solo

All of it is one player's: a heavy find is dragged, laid and loaded by one, and every test but one is one offline player.
