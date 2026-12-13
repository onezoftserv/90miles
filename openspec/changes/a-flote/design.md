# Design: a-flote

## Context

`Crossing._on_broke` sinks the deck (its cells turn to deep water), clears the leaks, throws every rider in and lets the first two riders without a float cling to the wreck's tubes (el-salvavidas). `VesselIntegrity.repair` refuses a broken vessel, climb points need an intact vessel, and nothing ever turns a broken vessel back. Every crossing system that needs a deck (lashing, climb, sail, stove, stern line, swell, deck art, the HUD's strip) already asks `integrity.intact()` each frame rather than latching the break.

## Goals / Non-goals

- Goal: a break at sea is a crisis a party can answer once, with a resource it chose to carry.
- Goal: every peer shows the raft float again from state it already gets, and a late joiner knows the one float is spent.
- Non-goal: repairing boats or boards, or a second float. Non-goal: teaching the run bot to use it.

## Decisions

1. **The wood is carried, not found on the wreck.** The cost is 2 driftwood from the swimmer's own inventory (`refloat_item`, `refloat_count`). Driftwood is the most common thing on every island and the most common flotsam (weight 3 of 9), so the choice starts on the beach: keep two pieces back for the sea, or put everything into the raft. A plank piece would have been the review's literal fix, but planks are 0.5 of 9 of the flotsam: a re-float that needs one would almost never come.
2. **Once a crossing, at 20.** `VesselIntegrity.refloat` sets `refloated`; a second break is final. 20 is one shark bite from breaking again, so the float buys a chance, not safety, and the landing's wear (30 and up) takes a floated raft to 0 on arrival, where los-restos leaves its salvage.
3. **Only a raft's shared deck.** `can_refloat` asks for a raft route that is not a board route or a swimmers' route. A boat is not lashed driftwood, and boards already sink one rider at a time.
4. **A rescue point on the sunk deck.** `RescuePoint.Kind.REFLOAT` sits at `deck_center()`, enabled while `can_refloat()`, held for `refloat_hold_s`. Its `usable_by` is `can_refloat_by` (a rider in the water, alive, carrying the wood), so the picker offers it only to a swimmer who can pay, and the host checks the same on completion and takes the wood with `Inventory.remove_id`.
5. **The client follows the vessel's value.** The resync already carries the vessel's value; a client whose raft is broken and that hears a value above 0 floats it (`_show_refloated`), as one that hears 0 sinks it. The joiner's snapshot carries `refloated`, so a raft broken twice offers nothing to a peer that joined in between.
6. **The rule is said when it matters.** The crossing line names the cost when the raft breaks (6 s) and confirms the float; the prompt is the usual "[E] Reflotar la balsa".

## Reference games

- **Shattered Pixel Dungeon**, `items/Ankh.java`: a one-time save from death that the player carries and plans around. Borrowed: one second chance, paid for by something carried. Rejected: the Ankh fires by itself; here a swimmer must reach the deck and hold.
- **Brogue CE**, `Items.c` (`POTION_LIFE`): a rare found revival. Rejected: rarity makes it luck, not a plan; driftwood is common on purpose.
- **DCSS**, `terrain.cc` `fall_into_a_pool`: falling into deep water gives a last scramble rather than instant death. Borrowed: the fall into the sea is a crisis with an answer, not the end.
- **Don't Starve Together**, wiki pages "Boat", "Boat Patch" and "Leak": leaks are patched under pressure and a boat dies by attrition you can fight; a boat at 0 sinks for good. Borrowed: repair with carried materials under pressure. Rejected: sinking is final; once, a broken raft can float again.

## Risks

- A peer that misses the resync with the float keeps a sunk deck until the next one (every 0.5 s or on the next change); the same holds for the break today.
- A raft floated at 20 that reaches the landing is worn to 0 and leaves its salvage (los-restos), which is the intended outcome.
