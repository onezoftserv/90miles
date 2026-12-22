## Context

Each fault sits between two features that were tested apart: equipment and the sea's toll, the island's launch and the heavy finds, kits and the weight limit, spoilage and salt.

## Decisions

- **D1. Worn is on the body.** `CrossingOverboard.fell_in` skips a slot whose stack is worn. Rejected: flagging every wearable `kept_overboard`, which would also save a vest held in the hand.
- **D2. The island tells the finds.** The island's `route_started` handler takes the raft away, and signals reach listeners in connection order, so a second listener finds no raft. The handler now calls `HeavyLoads.load_cargo(raft)` itself, after the raft's unfinished job has laid its deposits back. This also stops a swim from taking the cargo.
- **D3. Short gifts use `Inventory.overflowed`.** The body already lays that at its feet on an island and drops it at sea. `desbaratar` accepted losing sticks that do not fit; it was written before the remainder rule and assumed the kit's slot was free by then, which it is not, so the tarp could go too. This replaces that call.
- **D4. `sound_only` is data on the condition and the effect**, not a rule of `HAS_ITEM`: a trap's bait or a trade may take rotten fish. Recipes that ask by tag never take podrido food; none wants it.
- **D5. A tag for the catch.** `CATCH` marks what salt and the rack already accept. A conch or oyster is not in it: salting a conch would lose its horn.

Not in this change: a raft lost at sea still brings its heavy cargo ashore (the finds do not ask how the raft arrived).

## References

- **Brogue CE, `applyGradualTileEffectsToCreature()` (`Time.c`)**: borrowed: deep water floats away only pack items that are not equipped, and says so. Rejected: a random item from the whole pack; ours is the one in hand.
- **Shattered Pixel Dungeon, `Item.doPickUp()` (`items/Item.java`)**: borrowed: recovered darts that the bag cannot collect are dropped on the hero's cell, not lost.
- **DCSS, `lose_item_stack()` (`items.cc`)**: rejected: items destroyed by the water they fall in; ours floats for a while and can be chased.
- **Don't Starve Together, [Food Spoilage](https://dontstarve.wiki.gg/wiki/Food_Spoilage)**: the freshness stages ours already follow (`docs/REFERENCE_DST.md`). The rule that salt refuses rotten food is our own.
