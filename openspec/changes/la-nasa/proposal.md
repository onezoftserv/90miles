# Proposal: la-nasa

## Why

Food on an island is what lies there: once the traps are emptied and the palms climbed, the night offers nothing but the raid. The study's "La nasa" (engagement review) asks for a bet a player places before dark: a baited trap left overnight, checked at dawn, that the crab thieves may reach first.

## What Changes

- **A trap set on the ground.** *Nasa* (`recipes/nasa.tres`): a ground recipe, 2 driftwood and 1 rope, 8 s, on beach, dune, rock or shingle, offered while the rope is the item in the player's hand (`tool-verbs`' hand, `salpreso`'s in-hand ground recipes). No bench: it works on a reef.
- **The food in hand is the bait.** Interacting with an empty trap with a food item in hand ("Cebar la nasa con Pescado crudo", 1 s) puts one unit in. The bait lies in the trap as food on the ground, an ordinary pick-up.
- **So thieves can rob it.** The night thief and the raid's crabs already walk to food on the ground and carry it off, and never step into a lit fire's light. They treat the bait the same: a trap inside a fogatica's light is safe, a trap out on the beach is a gamble. Bait that is taken leaves the trap *robbed* (drawn tipped over) at once.
- **Dawn settles it.** Bait that lay in the trap through at least 60 s of night becomes, at dawn, what its row of the bait table brings (`food_tuning.tres`), or nothing by the row's odds; the bait is gone either way. "Sacar de la nasa: Langosta" (2 s) takes it; what does not fit stays.
- **The bait picks the catch.** Raw fish brings a lobster (0.8); raw crab 1 or 2 fish (0.75); sea grapes 1 or 2 crabs (0.9); mango 2 crabs (0.9); lobster 1 or 2 lobsters (0.6); any other food 1 crab (0.6). Podrido bait adds one to the catch: rotten food has a use.
- The bait can be taken back before dawn. The trap stays on the island; the rope is its price.

## Solo

One offline player sets, baits and checks alone; nothing needs a teammate. In co-op anyone may bait or empty any trap. Tests with exactly 1 player, offline: `test_la_nasa.gd`; host and client: `test_food_net.gd`.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Trap | 2 driftwood, 1 rope, 8 s | `recipes/nasa.tres` |
| Bait / take holds | 1 s / 2 s | `food_tuning.tres` |
| Night the bait must lie | 60 s | `food_tuning.tres` |
| Rows | see above | `food_tuning.tres` `nasa_rows` |
| Rotten bait | +1 unit | `food_tuning.tres` |

## Calls made without the owner (review after playing)

1. The trap is new and stands on land at the tide line; the fishermen's traps in the water (the `lobster_traps` zone) stay as they are. Their art was not reused: the trap is a few drawn lines.
2. A rope is a raft part, so a trap is a real cost; the run bot never sets one.
3. Robbery is the existing AI doing what it already does to food on the ground, not a new dice roll: an island with no crabs that night robs nothing.
4. The catch does not depend on where the trap stands (lobster from a trap on a dune). A terrain rule can come with the hutía's snare.
5. A baited trap does not tell the player "not yet"; before dawn the only offer is taking the bait back.
6. Gulls and anything else that takes food from the ground can take the bait too.
