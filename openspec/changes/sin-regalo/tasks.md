# Tasks: sin-regalo

## 1. Data

- [x] 1.1 `ExperienciaTuning.island_share_per_level` (`coco` and `driftwood` 0.25; first built at 0.125, raised after `la-sequia`, design D2) replaces `island_extra_items`; `palm_item_id` names the palms' item.

## 2. The share

- [x] 2.1 `Experiencia.island_extras(level, stock)`, `extra_units` and `island_share`: a share of the island's own units per level, rounded to the nearest unit; nothing at level 0, nothing for an item with no share or none laid.
- [x] 2.2 `SandbarIsland._grow_party` reads the island's stock for this party at its stage (`stock_of` over `party_pickups`, and `party_coconuts`) and grows the pick-ups and the palms by their own share; the secret cay never grows.

## 3. The page

- [x] 3.1 `RecuerdosScreen.easing_text`: under the level and its line, the drains, the islands' share, the patrol's and the downed seconds in the tuning's numbers, and how a run moves the level; checked in a 640×360 capture (`capture_recuerdos.tscn`).

## 4. Docs and tests

- [x] 4.1 `docs/GAME_DESIGN.md` §14.
- [x] 4.2 `test_la_experiencia.gd`: the share rule, a reef at level 8, the late reefs thinner than the early ones at level 8, a party of four by its own stock, the secret cay, the page's line (1 player, offline; the party on one offline session).
- [x] 4.3 The run bot at level 8 before and after (novice and careful explorer, solo), the full suite and the four-player co-op check.
