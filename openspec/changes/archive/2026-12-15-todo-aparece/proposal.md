# Proposal: todo-aparece

## Why

The harsh review of main 8edb713 (project memory `harsh-review-2026-12-12`, finding "30 of 106 items never appear") found items that no run can ever hold. Most are invisible, but four things show up every run:

- three recipes in the bench list stay dimmed forever: `chismosa` (needs `broken_bottle`), `carnada_dormida` (needs `hongo_playa`) and `wood_split` (needs `hardwood`);
- the moray's and the man o' war's hints teach a spear nobody can find, and the bait and nose counters on the reef shark, the crab nest and the fisherman's dog can never fire;
- the domino lock's forced openings need pliers (REPAIR) or a machete (CUT_PATH), and neither tool exists in a run;
- islands offer a route nobody can take (the binoculars swim; the review thread's `los-prismaticos` owns it).

Nothing kept the list from growing: an item could be added with no source and every test would pass.

## What Changes

- **A reachability test** (`test_item_sources.gd`): it builds every item id a run can produce from the resources the game itself reads (the hand-drawn islands' pick-ups and chests, chain spawns and island growth, placed POIs' loot, buried caches, tide-cave chambers, heavy finds, found pages, squall coconuts, the secret cay, the puntos start items, flotsam and the bottle's wreck, the nailon at a reef's landing, creature loot, traders, the boatman, the domino boxes, route finds and the turtle's nest, keepsakes and every item-giving effect), closes the set under recipes whose inputs and tools are reachable, remainders, use effects, the drying rack, the nasa, the net, the jaba, the troll line and the caldero, and fails on any item with no source that is not listed with the change it waits on (`WAITS_ON`). It also fails on a recipe that can never be made (a bench recipe must be makeable from what the bench islands give), a creature counter, route starter, feed or care item the run never gives, and a `WAITS_ON` entry that has a source now, so the list only shrinks.
- **Sources, data only**, for every dead item that something in the run reads:
  - `broken_bottle` in the buried caches (weight 1.5), so the chismosa can be made at the bench with the cache's cloth;
  - `pliers` in the buried caches (0.75, rare): the domino lock's REPAIR opening, cans;
  - `machete` in the tide cave's chamber cache (0.75, rare): the 20-damage weapon, CUT_PATH, coconuts;
  - `hardwood` in the crossing's flotsam (0.5): `wood_split`;
  - `hongo_playa` sold by Ramón (first reef), and its first use, with a raw fish in the bag, rubs it in (6 s) and makes the `carnada_dormida` anywhere, so the bait counters work on the reefs, which have no bench;
  - `mango` sold by Fefa (island 6) and `bird_eggs` by Mirta (island 4);
  - `spear` (driftwood and a blade, 15 s) and `snare` (driftwood and rope, 10 s) made at the bench, as `docs/ITEMS.md` always said.
- **A dimmed bench recipe fixed**: the Médico's `suero_casero` takes coconut and salt instead of a sea grape, which grows only on the reefs, where there is no bench.
- **What waits stays honest**: worn items (`equipment`), the unknown plants (identification), fire-cooked food (cooking at a lit fire, `item-effects-runtime`), the iguana, oysters, the sea, still and well cups and the tire each name the change that gives them a reason to exist. Nothing is laid that does nothing.
- `docs/ITEMS.md` sources updated.

## Solo

Every new source is reachable by one offline player: caches are dug alone (6 s by hand), the tide cave is timed alone, flotsam is fished by any rider, traders sell to one player, the bench is the sandbar's and the coast cay's. `test_todo_aparece_solo.gd` (1 player, offline, through the shell): a cache gives the bottle and the rag and the bench makes the chismosa; the bench makes the spear and the snare from what the sandbar holds; Ramón sells the mushroom and its use makes the bait on the reef with no bench.

## Out of scope

- The binoculars and the binoculars swim (`los-prismaticos`, the review thread).
- Making worn items, unknown plants, fire cooking, oysters' cut, the sea cup or the well do anything: each is its own change. The passive modifiers and capabilities nothing reads (lure, fins, pliers' build speed, the belt, hats, compass, charts, shovel, Mirta's other goods) are the next change.
- A wreck POI with loot, gull nests, a lighthouse garden: the documented places that would hold some of these items once they exist.
