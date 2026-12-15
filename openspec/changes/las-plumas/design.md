# Design: las-plumas

## Context

See proposal.md for why. The pieces this builds on:

- **Tinder.**
  - `DataEnums.ItemTag.TINDER` is read by the fire recipes' `input_tags` (`fire.tres`, `small_fire.tres`: 1 tinder each) and by the raft's tin stove (`RaftBaseTuning.stove_tinder_tag`). `Inventory.take_tag` spends the first tagged units in strip order.
  - Today only `dry_grass` carries the tag (MATERIAL, TINDER, FUEL). It lies on most islands (the sandbar, the coast cay, the reef's scrub and far arms, the lighthouse and shipwreck chains, the hammock and casuarina POIs), and never on the rocky key.
  - The FUEL tag is read by no rule: only the fuel jug and the grass carry it.
- **The colony** (`pois/colonia_de_aves.tres`, `la-piedra`). The rocky key's signature POI, standing on a cliff top. One loot row: 6 `bird_eggs`, one a cell, on cliff (13) or rock (6), within 4 tiles, 1 apart, group `colonia`, back DAILY. Three to four gull colonies roost round it (`creature_posts.tres`, `near_poi_id`). The quarry variant (`la-cantera`) stands the `cantera` POI in its place, with no birds.
- **The generator's dice** (`IslandGenerator.attempt_island`, `PoiPlacer.place`). Each stage has its own random stream (`IslandSeeds.rng_for`): landing, pois, pickups, routes, starters.
  - A POI's loot is laid inside `_pieces` with the **pois** stream, and the signature POI is placed first. So one more loot row on the colony would move the cave, the cairn, the pools and the flotsam line of nearly every rocky key.
  - The chain's ambient rows are laid after every POI, with the **pickups** stream, and nothing after them draws from it. The routes have their own stream.
  - `reef_traps`' tinder rule ("after every other pick-up so that none of them moves") and the late reefs' far arms ("lays those that fit rather than fail the island") are the precedent for laying something last without moving the rest.
- **Party size.** `SandbarIsland.party_pickups` is the one scaling rule: only FOOD and WATER items scale with the party and thin by stage. Every other pick-up keeps its count. A row's `party_scaling_per_extra_player` is no longer read.
- **Icons.** Every item needs a 16×16 icon with a silhouette of its own, every part at least 3 px thick and at most half outline (art-pass "Item icons", "Item icons read at a glance"). Hand icons are drawn in `tools/art/fixes/items/`, listed in `tools/art/item_icons.json` and built by `tools/art/items.py`. `tools/art/test_items.py` pins the icon count (126).

## Goals / Non-Goals

**Goals:**

- The doc's feathers at the colony, as the rock's own tinder.
- No rocky key moves: every seed keeps its POIs, pick-ups and routes, so earlier tests, the band seeds and players' memory of a seed stay true.
- Data first: the row lives on the colony's POI, and the new field is generic.

**Non-Goals:**

- A feather lure, a feather pillow, fletching, or anything else feathers might make. No recipe asks for them.
- Gulls dropping feathers. A gull has no health and is shooed, never killed.
- Feathers anywhere but the rocky key's colony: not the lighthouse garden's gulls, not the coast cay's colonies, not the rookery paraje.
- Tinder on the quarry. It has no birds, and its bare-rock difficulty stays as `la-cantera` built it.
- A stink line or effect when a feather burns. The joke is the item's text.

## Decisions

**D1. Feathers are tinder.**
- The rocky key's gap is fire. With no grass there, a party that arrives without tinder can make no fire at all: no fogatica to distil, no roast, no beacon (`la-candela-del-farallon`), no stove.
- **Alternatives rejected:**
  - A feather jig for fishing. The shiny lure already doubles the line, and a second lure is a fishing change with no gap behind it.
  - Feathers as bedding or warmth. No meter reads cold.
  - Feathers as an ingredient. No recipe wants one, and an ingredient with nothing to make is dead weight.
- **References:**
  - **DST** (wiki "Jet Feather", "Fuel"): feathers come from birds, go into crafting, and burn in a fire for a very short time. Borrowed: a feather is a fire material that burns almost at once, so here it is only the spark. Rejected: killing birds for feathers (our gulls are shooed, not hunted) and feather crafting (no recipe).
  - **Brogue CE** (`Globals.c`, the `HAY` tile, flammable, burning with `DF_STENCH_BURN`; `DEAD_GRASS`, flammable): a nest's bedding that burns with a stench. Borrowed as flavour only: the feather's text jokes about the burnt-feather stink. Rejected: a stench gas or nausea (there is no gas system), and burning terrain (our tinder is an item).
  - **SPD** (`actors/blobs/Fire.java` `burn`, `items/Heap.java` `burn`, `levels/Terrain.java` `FLAMABLE` on grass and doors): fire spreads over flammable cells and destroys flammable items lying in them. Rejected: our fires are crafted and never spread, and items on the ground never catch.
  - **DCSS** (`cloud.cc` `place_cloud`, `CLOUD_FIRE`): fire is a cloud from spells and wands, and nothing is kindled from materials. Nothing to borrow.

**D2. Tags: MATERIAL and TINDER, not FUEL.**
- The args first planned dry grass's three tags.
- FUEL is read by nothing today. A later "feed a fire with any fuel" rule would make a feather feed a fire as a stick of driftwood does, which is wrong for something that flashes and is gone.
- So the feather is tinder only: it starts a fire and never keeps one.
- Category MATERIAL. Stack 10, weight 0.1 (dry grass: 10, 0.2; a feather is lighter).
- Short names "plumas" and "feathers" (8 characters, the limit).
- Trade value: the category's, as dry grass has. Traders already price materials, and no trader sells feathers.

**D3. Four feathers, one a cell, back each dawn.**
- They follow the eggs' place rules: cliff top or rock, within 4 tiles of the colony, 1 apart. The feathers lie among the nests.
- They take a group of their own (`plumas`), so the eggs' set and anything keyed on `colonia` stays as it was.
- Why 4: a stay on the rocky key is about a day, and one dawn refill is the most a party sees. The day's needs are one fogatica to distil, one fire to roast, one beacon on the cliff, and one spare. The eggs are 6. Feathers stay something to fetch, not a pile.
- They are not food or water, so the count is the same for any party (`party_pickups`). The row writes no party scaling.
- **Alternative rejected:** respawn NEVER, as the reef's grass. The eggs come back each dawn because the birds are still there, and their moult is too.

**D4. Laid last, with the pick-ups' dice (`SpawnEntryData.laid_last`).**
- **The problem.** A plain second loot row on the colony draws from the pois stream before the other four POIs are placed. That would move the cave, cairn, pools and flotsam of nearly every rocky key, and break every test and band seed that knows one.
- **How a marked row is laid:**
  - `PoiPlacer._pieces` skips a marked row.
  - `_reach` ignores it, so the anchor's slack, the candidates and the centre stay the same.
  - `_place_poi` records the marked rows of the POI it took, with its anchor.
  - `place_starters` records a starter's marked rows the same way.
  - `IslandGenerator.attempt_island` then calls `PoiPlacer.place_last` with the pickups stream, on a standing attempt, after the starters. It lays each row in placing order, by `_lay_entry` around its POI's anchor, on cells not yet taken.
  - Such a row lays what fits (none at worst) and never adds a failure. An attempt that passed before still passes. Its routes and starters are untouched: routes use their own stream, and the starters stand before any row laid last. (The rocky key has no starters; laying after them keeps the promise for a chain that does.)
- **Alternatives rejected:**
  - An ambient row on the chain. Ambient rows ignore any anchor, so the feathers would scatter over every cliff top. They would also need a variant filter to keep them off the quarry, whose `cantera` POI has no birds.
  - A new stage stream. The pickups stream already ends with the ambient rows, so drawing after them moves nothing, and a new stream would be one more seed recipe to keep.
- **Accepted cost.** The island's text, and so its hash and art key, gain the feather lines. Any test pinning a rocky key's text or hash is re-pinned with a dated comment.
- **Accepted cost: the posts.** `CreaturePosts.pick` rolls the posts at runtime on the built island, and keeps clear of every pick-up (`RaidDirector._taken`).
  - The four feather cells change the gull rule's free cells round the colony. Its draws then land elsewhere, and so do the posts drawn after it from the same stream (the iguanas).
  - A probe over seeds 1 to 40 found the posts moved on every seed. The counts and rules are unchanged.
  - Rejected: hiding the feathers from the posts. A gull post on a feather's cell would stand a nest on an item, which every other pick-up rules out. The paired bands (D6) measure the posts' shuffle together with the feathers.

**D5. No run-bot rule.**
- `RunBot` already fetches the nearest tinder pick-up when it wants a fogatica to distil (`_nearest_pickup` with TINDER). On a rocky key with no grass in its bag it can now take a feather at the colony, near the gulls, which the bot's `_gull_safe` rule already handles for meals.
- Bands measure the change (D6). No new rule unless they move out of target.

**D6. Bands.** Before: this branch's base, the radio change (its own after-side logs, and a shipped four-player lane run for this check). After: this change. Same seeds, paired: the shipped journey (careful 20, four players 10) and a `--heading=rock_colony` lane (careful 20, four players 10).
- The rocky key's layouts are unchanged (D4), but its creature posts are shuffled (D4). So a difference is the feathers' and their tinder, plus the noise of the posts standing elsewhere.
- Targets: careful 35–55%, four players 35–55%, veteran ≤65%, novice ≤15%.
- Measured (2026-12-15, the radio's tree against this one, logs `/tmp/plumas_bands`):
  - the shipped journey: careful 10 → 11 of 20 (55%), four players 4 → 5 of 10 (50%);
  - heading the rocky key: careful 10 → 11 of 20, four players 5 → 6 of 10.
  - Every run that changed passed the rocky key (32 stays a side), and every run without it is the same run. Each lane gained one win: seed 15 careful (a drowning before) and seed 2 four players (thirst before), the same runs in the shipped and heading lanes.
  - The bot lit no fire on the rocky key in the runs re-run with its events (seed 13 careful, seed 2 four players: it puts up its still there), and no run ended with a feather in a bag. So the gains come from the posts standing elsewhere, not from the tinder.
  - Both shipped lanes are inside their targets; careful sits at the top edge (55%), a note for the rebalance after this queue. Nothing tuned.

## Risks / Trade-offs

- [The colony's free cells run short on a cramped cliff, so a key lays fewer than 4 feathers] → The test counts feathers on run seeds 1 to 40. A probe over 200 seeds reports how many lay fewer, and the row may widen to 5 tiles if any do. The spec allows fewer, and the island never fails for it.
- [A tinder source makes the rocky key easier for a bot that distils] → Measured in D6. The lever is the count, 4, and it is tuned only if a band leaves its target.
- [Strip order picks the feather over the grass, or the grass over the feather] → Both are one tinder. Which one goes is the strip's order, as for any tag today.
- [Another thread adds item icons at the same time, and the icon count conflicts] → Rebase, then add both counts.

## Migration Plan

None: content and generation only, no saved data. A run in progress keeps the island it generated.
