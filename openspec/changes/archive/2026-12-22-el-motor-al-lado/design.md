# Design: el-motor-al-lado

## Context

`HeavyLoads` hands a find over in `_deliver`, which runs only for finds somebody carries. `BuildSite.deposit` reads the presser's inventory, and a heavy find is never in one. Between the two, a find that is already lying there when the job opens belongs to nobody. `InteractionPicker` takes the nearest thing of the highest priority within 16 px, so whether the player can lift the motor again and set it down is a matter of which side they stand on.

Measured with the throwaway tour of the reef (solo, fresh on landing, camp to raft): seeds 1, 6 and 8 stood pressing for 300 s; seeds 3, 12 and 15 got it on by where the motor happened to fall. With the change every seed that reaches the raft fits it.

## Decisions

**D1. The press asks, the find answers.** `BuildSite.deposit` (and `RaftJob`'s, which remembers who gave what) ends by asking the island's keeper to `hand_in`: for each row of the heavy table that the recipe names, the finds within `PlayerBody.HOLD_REACH_PX` of the site, the nearest first, go in through `take_unit` and are used up. The distance is the one `_deliver` uses, so a find that would have gone in carried goes in lying.

**D2. It waits for a press.** The alternative was to let the keeper deliver finds nobody carries. Rejected: a motor parked by the raft as cargo would vanish into a job somebody else opened, with nobody having chosen it. A press at a job already means "put in what I have".

**D3. Nobody's hands are emptied by another.** A find somebody else carries is skipped; their own arrival delivers it.

**D4. The host only.** `deposit` already runs on the host alone (`CoopSession.deposit_for` for a client's press). `hand_in` refuses on a client.

## Reference games

- **Brogue CE** (`Items.c`, `keyOnTileAt`; `Time.c`, `updateEnvironment`): an altar or a locked door asks for its key on the tile, whether it lies on the floor, is in the pack of whoever stands there or is held by a monster. Borrowed: the place asks what is there and does not care how it came. Rejected: taking it with no press.
- **Shattered Pixel Dungeon** (`items/Heap.java`, `levels/traps/PitfallTrap.java`): what lies on a cell is part of what happens there. Nothing more to borrow; its crafting reads the bag only.
- **DCSS** (`crawl-ref/source/`): no crafting and no carried load that is not in the pack; nothing borrowed.
- **Don't Starve Together** (wiki, *Suspicious Marble*): the heavy piece is given to its statue by the one who carries it. That is our `_deliver`, kept.

## Risks

- A player who left a drum by the raft as cargo and opens the float drum's job loses the cargo to it. That job needs a drum, so it is what they asked for, and a launch lays it back.
