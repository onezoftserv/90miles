# Design: todo-aparece

## Shape

One test and data edits. `test_item_sources.gd` is the rule: every item has a source the run really runs, or names the change it waits on. The edits give a source to each dead item that something in the run already reads, and nothing else.

## Decisions (each with its reason)

1. **Sources are read from what the game runs, never from text.** Decided: the test loads the islands, chains, island growth, POIs, tuning tables, creatures, traders, recipes, routes and keepsakes through `GameState.content` and the tuning resources, and counts a POI only when a chain or growth row can place it, a route only when an island or chain offers it, a recipe only when its inputs, tags and tools are reachable. A grep finds an id in a hint and calls it a source; the review's own count started from a grep and needed every item checked by hand.
2. **Cooking at a fire is not a source yet.** Decided: no script reads `ItemData.cooks_into`, so the four fire-cooked items (`crab_cooked`, `fish_cooked`, `hutia_cooked`, `turtle_eggs_cooked`) wait on `item-effects-runtime`. The pot (caldero) is counted: its dishes are real.
3. **Bench recipes must be makeable while a bench exists.** Decided: only the sandbar and the coast cay have a workbench, so a bench recipe's inputs must come from those islands, the run's start or the first crossing (`_early`). This found a second dimmed recipe the review missed: the Médico's `suero_casero` asked for a sea grape, which only grows on the reefs. It now takes salt (the shore's rock pools give it on both bench islands); the drink's effect is unchanged.
4. **Give a source only to an item the run reads.** Decided: an item that does nothing (a hat with no worn slot, a plant whose identification game is not built) would be junk in the bag, which is worse than invisible. Those go in `WAITS_ON` with the change that gives them a use. The list fails when one of them gets a source, so it only shrinks.
5. **Weapons and tools are rare; food and materials are ordinary.** Decided: the machete (20 damage, CUT_PATH) sits in the tide cave's chamber at weight 0.75 of 10.75, so about one chamber in seven holds one over its two draws, and only for a party that times the tide; in the buried caches (two draws of 18.25, on 60% of islands) the broken bottle (8 damage, and half of a chismosa) has weight 1.5 like the flare, about one cache in six, and pliers 0.75, about one in twelve. Hardwood floats by at 0.5 of the flotsam's 9.5, about one piece in twenty. Brogue CE gives each item kind a frequency and guarantees only what a run cannot do without (`populateItems` in Items.c); SPD's `Generator.random` draws categories from decks so no kind floods a run. We borrow the weights and the rarity of weapons, and reject a guaranteed weapon per run.
6. **The mushroom's bait is made in the hand.** Decided: Ramón sells the beach mushroom on island 3, a reef with no bench, so the bench recipe `carnada_dormida` could never be made from it. The mushroom's first use, with a raw fish in the bag, takes the fish and gives the bait (6 s); with no fish the button falls through to eating it, as the coconut falls through to the rock (`UsePlan.first_open_use`). The bench recipe stays for a mushroom carried back to a bench (`BENCH_WAITS_ON` names the mushroom spot it waits on). DST makes baits and traps from what the player carries, with no station, which is the idea we borrow.
7. **Traders sell food the islands do not grow.** Decided: Fefa (island 6) sells a mango (value 3, stock 2), Mirta (island 4) two bird eggs (value 3, stock 2) and Ramón the mushroom (value 2, stock 2), each priced beside the trader's other goods. They are where the review's evidence says a player already trades, and they cost the hosts nothing to place.
8. **The spear and the snare are made, not found.** Decided: `docs/ITEMS.md` has always listed them as crafts (driftwood and a knife; rope and a stick). Spear: one driftwood and a blade (the knife wears a little), 15 s at the bench. Snare: one driftwood and one rope, 10 s. Both stand in the bench list beside the chismosa. A spear that costs the raft nothing is cheap on purpose: it is the reef shark's and the moray's answer the hints already teach. The snare's rope competes with the raft's three, which is a choice, not a trap.
9. **Hardwood drifts by.** Decided: the mangrove hammock and the casuarinas that `docs/ITEMS.md` names are not built, so a plank of hardwood floats past on crossings like the rest of the flotsam. It makes `wood_split` real without a new placement.
10. **The test lives beside the suite's integrity checks and names its sources.** Decided: each found item keeps the first source found, and every failure message says what is missing and where to list it, so another thread that adds an item learns the rule from the failure.

## The dead items (main fc5a384)

| Item | Decision |
| --- | --- |
| `broken_bottle` | Buried caches, weight 1.5 |
| `pliers` | Buried caches, weight 0.75 |
| `machete` | Tide cave chamber cache, weight 0.75 |
| `hardwood` | Crossing flotsam, weight 0.5 |
| `hongo_playa` | Ramón sells it (value 2, stock 2); its use makes `carnada_dormida` |
| `mango` | Fefa sells it (value 3, stock 2) |
| `bird_eggs` | Mirta sells two (value 3, stock 2) |
| `spear` | Bench recipe: driftwood + a blade, 15 s |
| `snare` | Bench recipe: driftwood + rope, 10 s |
| `binoculars` | Waits on `los-prismaticos` (review thread) |
| `crab_cooked`, `fish_cooked`, `hutia_cooked`, `turtle_eggs_cooked` | Wait on cooking at a lit fire (`item-effects-runtime`) |
| `iguana_cooked` | Waits on the iguana (`content-batch-2`), then cooking |
| `guanabana`, `guao`, `jaguey`, `manzanillo`, `noni`, `tabaco_silvestre`, `uva_caleta_unripe` | Wait on plant identification (`item-effects-runtime`) |
| `oysters` | Waits on the cut on pick-up (`item-effects-runtime`) and the mangrove roots |
| `seawater_cup` | Waits on filling a cup at sea (`agua-de-mar`) |
| `well_cup` | Waits on the lighthouse chain |
| `gloves`, `life_vest`, `military_belt`, `sandals`, `straw_hat`, `sunglasses`, `wetsuit_top` | Wait on `equipment` (a worn slot) |
| `tire` | Waits on `equipment` (its only use is the sandals) |

Changed recipe: `suero_casero` takes coconut and salt (was coconut and a sea grape).

## References

- Brogue CE `Items.c` `populateItems`: item kinds drawn by frequency per level, with guarantees only for what a run needs (food). Borrowed: weights, and rare weapons. Rejected: a guaranteed weapon per run.
- Shattered Pixel Dungeon `items/Generator.java` `Generator.random` (category decks) and `levels/RegularLevel.java` `createItems`: no category floods a run, and some items are placed by the level itself. Borrowed: spreading the new items over different sources (caches, a cave, flotsam, traders, the bench) rather than one table.
- DCSS `makeitem.cc` `items()` and `ng-setup.cc` `give_items_skills`: every item class has a generation path, and a background's kit is the only start source. Borrowed: the rule that an item with no generation path is a bug. Rejected: adding the missing tools to background kits (the backgrounds are the review thread's "background screen made true").
- Don't Starve Together wiki, "Trap" and "Bait" pages (baits and traps made from what is carried) and "Loot": borrowed the bait made in the hand.
