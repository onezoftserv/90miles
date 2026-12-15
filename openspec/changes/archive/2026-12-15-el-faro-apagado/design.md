# Design: el-faro-apagado

## Context

See proposal.md for why. What the code holds today:

- `ChainData`'s class comment calls one chain file "a chain variant", with a `family` shared by both variants and a `variant_weight` "when picking a variant of the family". Nothing reads `variant_weight`, and every family has one chain.
- The chain id names the island everywhere. It is the layout's `chain_id` meta and the island text's `chain` line. These read it through `IslandSource.source_id(layout)`:
  - `Journey.holds` and the offered headings (`Journey.offers`, the rumbo post);
  - `IslandHistory.arrive`;
  - creature posts (the boa on `lighthouse_caridad`);
  - NPC spawn rules (Caridad, Alfredo);
  - `ShelterArtData` (the keeper's house's roof), found pages, route finds and the terrain view;
  - the run bot's `--heading=<chain>+main`, and every test's fixture journey.
- A generated island goes through `IslandSource.reef_island`: `IslandGenerator.generate`, then `ParajeDresser.generated`, then the cache. The host and every client run that from the run seed. When a client's island hash differs from the host's, it parses the host's canonical text (`IslandLayoutWriter.write` and `parse`; the hash is the SHA-256 of that text).
- The lighthouse well (`Well`, el-faro) is an `Interactable` that `PoiFittings.furnish` stands on every peer. The host keeps the bucket and sends it with `receive_bucket`, also to a joiner after the world state (`join_state_sent`).
- The keeper's house drops one rope within 3 tiles on every lighthouse key (`keepers_house.tres` loot).
- `CompanionSkill.repair_factor_at(node)` gives the best REPAIR_SPEED of a companion near a point: Papo ×2. The wreck's bailing already divides its hold by it (`RouteSighting.hold_time_for`).
- HUD scripts must not name `IslandTravel` or `SandbarIsland` (load cycle). `MapKeeper` finds the session's island by node path and `get`.

## Goals / Non-Goals

**Goals:**
- One variant mechanism every chain can use, drawn the same on every peer from the run seed, with the island's ground untouched.
- The dark lighthouse as its first use: Caridad absent, the well broken until a rope fixes it, and a landing line.
- A stable query for the endings thread: `ChainVariants.variant_id(layout)`, also read through the travel. They lay her list, lamp and letter on it, and Alfredo if they want him there.

**Non-Goals:**
- Variants that swap the painter, the POIs, the creatures or the weather: the blue hole, the quarry, the resort, twin bars, the river mouth, the buoy and the yacht graveyard. Each comes with its own change.
- Showing the variant before landing. The heading, the lookout and the rumbo post name the chain, never the variant.
- Caridad's remains (list, lamp, letter) and where her charts and compass go: the endings thread.

## Decisions

### D1. A variant is a layer on its chain, not a second chain

`ChainData.variants: Array[ChainVariantData]`. Each variant has:
- `id`
- `weight`
- optional `name_es`/`name_en` and `description_es`/`description_en`
- `absent_npc_ids`
- `broken_poi_ids`
- `landing_line_es`/`landing_line_en`

The layout keeps its chain id. A new `variant_id` meta holds the variant's id, and only the readers that should differ look at it.

- **Alternative (A):** a chain file per variant (`lighthouse_apagado.tres`) sharing family LIGHTHOUSE, as `ChainData`'s comment sketched. This was rejected. Every reader in Context would see a new id and have to learn families. Spawn rules already allow families, but the journey, the history, the shelter art, the found pages, the route finds, the bot's headings and the fixture journeys compare ids. The heading would also name a variant before it is drawn.
- **Re-reading the old fields:**
  - `variant_weight` becomes the standard's weight against its own variants. Every chain keeps 1.0, so no data changes.
  - The class comment is reworded.
  - A future variant that needs its own painter can grow `ChainVariantData` or take (A) in its own change.

### D2. The draw: after the dressing, on its own dice

`ChainVariants.pick(chain, index, run_seed)` returns null for the standard. Run seed 0 always gives the standard, as the parajes do, so tests and dev scenes stay as drawn. Otherwise:
- **The dice:** one integer roll, `randi_range(0, total - 1)`, from `IslandSeeds.rng_for(run_seed, index, chain.id, 0, &"variant")` over the tickets: each weight's thousandths (`ChainVariants.tickets`), as the POI picks draw. The generation draws no float (`test_island_seeds` bans `randf` in it; a first draft used one and the whole suite caught it).
- **The walk:** through the standard, then each variant in list order. A weight of 0 or less is never drawn.

`IslandSource.reef_island` calls `ChainVariants.apply` after `ParajeDresser.generated`:
1. It sets the layout's `variant_id` meta.
2. It dresses the names again.
3. It takes the hash again (`IslandLayoutWriter.digest`) and stores it as the art key.

The generator, the dresser and their tests do not change. The cache key does not change either, because the draw depends only on its own parts.

**Tests:**
- `ChainVariants.pin(chain_id, variant_id)` forces a draw (`&""` forces the standard).
- `ChainVariants.unpin_all()` clears the pins.
- Both clear the island cache.

Pins are set before a run starts. Worker threads only read them.

### D3. One text line, only when there is a variant

`IslandLayoutWriter.write` puts `variant <id>` after `chain <id>`, but only when the meta is set. Every standard island keeps its text and hash byte for byte, so the hash pins in the generator tests hold.

`parse` reads the line and refuses:
- an id the chain does not list;
- a second variant line.

`_dress` takes the variant's name and description when it has them, so a client that parses the host's text shows the same name on the map page.

### D4. What reads a variant

| Reader | What it does |
| --- | --- |
| `_dress` | the island's names |
| `NpcKeeper._place_all` | skips `absent_npc_ids`, on the host, before any rule is checked |
| `PoiFittings.furnish` | a fitting in `broken_poi_ids` starts broken, on every peer, from the layout |
| `VariantWatch` (run HUD) | the landing line |
| run bot | the broken well |

Nothing else reads it, so a variant cannot reach the rest of the simulation by accident.

Caridad's roles (`LeccionRole` and la-farera's) act on her placement and talk. With no placement they start nothing. `test_el_faro_apagado_solo` steps the island for a minute and checks that no error is printed.

### D5. The broken well

`Well.broken` is the host's, synced to clients.

While broken:
- The look is `broken`: the pulley with a frayed rope end and no bucket. It is a third 24×24 frame in `pozo_faro.png`, drawn from the "down" frame, with an animation added to `well_frames.tres`.
- `bucket_up` is false.
- With a rope in the player's inventory:
  - `prompt_id_for(by)` is `fix_well`;
  - `hold_time_for(by)` is `FIX_HOLD_S` (6 s) / `CompanionSkill.repair_factor_at(self)`.
- Without a rope:
  - the prompt is `well_no_rope`;
  - the hold is 0, and a press does nothing.

The fix runs on the host's `_on_interacted`:
1. It checks the rope again.
2. It takes 1 rope from that player's inventory.
3. It sets `broken = false` and the bucket up.
4. It sends `receive_fixed` to every peer in the run, before the bucket.

A joiner's well starts broken from its own island build. `_send_to` sends `receive_fixed` first when the host's well is fixed, then the bucket as before.

Clients never fix on their own. A client's hold is the same intent every other interactable sends.

### D6. The fix's numbers

- **The hold, 6 s:** six times the well's draw. It is a held job like tying the raft, short enough that a thirsty player is not punished twice.
- **One rope:** the island always holds one, in the keeper's house, so a lone player is never stuck. Spending it on water instead of the raft is a real choice, made in the open.
- **Papo ×2:** his REPAIR_SPEED, read as the wreck's bailing reads it.
- **Fixed for the rest of the visit:** the well then draws as on the standard island.
- **The weight, 0.35 against 1.0:** about one lighthouse key in four (350 tickets of 1,350 = 26%; 92 of 400 run seeds at island 4). Island 4 offers the lighthouse on about 2 of 3 runs, and a party that takes it finds it dark about one time in four. That is rare enough that Caridad's absence feels like news, and common enough that the endings thread's letter gets read.

### D7. Telling

`VariantWatch` follows the island the session stands on, as `MapKeeper` does: by the travel's node path and `get`, never naming the island classes. When the island's layout changes to one whose variant has a landing line, it tells the line once:
- in a bubble from this peer's own player when that player can speak;
- otherwise on the notice row, in the HurricaneWatch's way.

A joiner's watch finds the island at bind and tells it. Nothing is sent. The map page already shows the layout's name.

### D8. The run bot

A broken well the bot knows becomes a target, `well_fix`, when the bot carries a rope and would look for a well cup:
- It holds the fix, then draws as before.
- The careful bot picks up the house's rope like any other pick-up.
- The novice never fixes it.

The table takes `--variant=<chain>:<id>`, which sets the pin, for the bands, and `--seed-list=<seeds>` plays the seeds whose fork offers the island. Its water line counts the wells fixed.

## References

**Shattered Pixel Dungeon**
- **Borrowed:** `levels/Level.java` `create()` rolls a level *feeling* from the level's seed (one in two levels, DARK among them), stores it with the level (`storeInBundle` and `restoreFromBundle`, FEELING), and `scenes/GameScene.java` logs `feeling.desc()` once on arrival. From it: a per-visit variant drawn from the seed, kept with the island's text, told once on landing.
- **Rejected:** DARK's sight cut (`viewDistance` to 5/8). Our dark is the keeper's house, not the player's eyes, and the day/night light model owns sight.
- **Rejected:** CHASM and LARGE repainting the level. Our variant keeps the ground and the hash of every walk band.

**Brogue CE**
- **Borrowed:** `src/brogue/Architect.c` `buildAMachine()` picks a blueprint by raffle. It sums the `frequency` tickets of the qualifying blueprints, rolls `rand_range(1, total)`, and walks the list subtracting. Our draw is that walk over the standard and the variants.
- **Borrowed:** `src/brogue/RogueMain.c` `startLevel()` shows `levelFeelings` once, when `levels[n].visited` is first set. Our line is said once per landing.

**DCSS**
- **Borrowed:** `crawl-ref/docs/develop/levels/syntax.txt` WEIGHT: a vault is picked with weight / sum of weights. `crawl-ref/source/maps.cc` `_random_map_in_list()` skips weights of 0 or less, and treats a pick of a `dummy`-tagged map as "no vault". Our standard is that dummy: it holds its own weight, and drawing it means no variant.
- **Rejected:** CHANCE (an absolute roll before the weights). One weighted list is enough for two variants.
- **Rejected:** bones ghosts (`files.cc` `load_ghosts()`, a dead player of another game). Caridad's death comes from this run's seed, never from another run.

**Don't Starve Together**
- **Borrowed:** the World Generation page: a room is a biome variant, the same ground type with other things in it. Ours is the same island with other people and fittings.
- **Borrowed:** the Set Piece/DST page: the "failed survivor" scenes tell what happened through what lies there and are never traps. The dark house is told by what is left, and its rope is a help.
- **Borrowed:** the Sewing Kit page: one of the few repairs, a consumed item and an action. Our fix spends one rope and a hold.
- **Rejected:** the World Customization/Don't Starve Together page's player-set amounts. The variant's weight is data, not a lobby setting.

## Risks / Trade-offs

- [A run seed used by the lighthouse's tests (la-farera, la-leccion, el-faro solo) draws the dark lighthouse and loses Caridad] → the eight el-faro, la-farera and la-leccion files that need her pin the standard (`ChainVariants.pin(&"lighthouse_caridad", &"")` in `before_all`), whatever their seed draws, so a later change to the weights or the draw moves none of them. The endings thread is told.
- [`test_run_bot`'s seed 21 path passes the lighthouse at island 4 and may draw it dark] → since the integer draw seed 21 draws it dark there; the careful bot never draws from that well on this seed and talks to nobody, so its run is the same to the second (stays 553, 501, 250, 240, 430, 42) and the test passes unchanged.
- [The house's rope spent on the well leaves a raft short] → by design. The raft carries over from island to island, and the island's driftwood and routes stay.
- [A variant island's hash differs from a build without variants] → every peer runs the same build, and the hash compare already refuses another build's island.
- [A pin left set leaks into the next test] → `unpin_all()` in `after_each`, and the pin clears the cache.

## Bands

Measured 2026-12-14 in a frozen tree of this change (bd2a8755, on the storm key, the final bar and main ca888c63). Island 4 offers the lighthouse on about two runs in three (26 of seeds 1–40), so the lanes play the first 40 run seeds whose island 4 offers it (3, 6, 8, 9, 10, 12, 15, …, 54, 56; the first 20 of them for four players) with `--heading=lighthouse_caridad+main`. D = pinned dark (`--variant=lighthouse_caridad:apagado`), S = pinned standard (`--variant=lighthouse_caridad:`); the same seeds on both, compared seed by seed with a sign test on the seeds whose result differs. Careful = attentive with `--sight=11`.

| Lane | Dark (D) | Lit (S) | Only D / only S | p | Band |
|---|---|---|---|---|---|
| Careful, solo, 40 seeds | 24/40 (60%) | 25/40 (63%) | 0 / 1 | 1.00 | 35–55% |
| No still (`--water=0`), solo, 40 seeds | 25/40 | 25/40 | 2 / 2 | 1.00 | — |
| Veteran (`--meta=0`), solo, 40 seeds | 26/40 (65%) | 25/40 (63%) | 2 / 1 | 1.00 | ≤ 65% |
| Careful, four, 20 seeds | 10/20 | 10/20 | 0 / 0 | 1.00 | — |
| Novice, solo, 20 seeds | 0/20 | — | — | — | ≤ 15% |

- The dark lighthouse moves no lane: the bot carries a rope (the house's coil, or a raft spare) and the fix costs 6 s. On the 16 careful seeds where the lit well gave the bot water, the dark one was fixed on 15; on the 16th (seed 53) the bot had spent its ropes mending at night and set out before dawn, and won anyway. The four-player lane matches seed for seed.
- Careful solo stands over its band on both, as the lighthouse path did when `el-faro` measured it (25/40) and as main's careful solo has since the el-recado bot. That is for the difficulty tuning (the Duet chat), not this change. The veteran lane is at its cap, not over it, and the novice at 0% (cap 15%).
- The careful losses: thirst 9, the boa 3 (seeds 9, 26 and 54, all on the lighthouse cay; 2 on S), drownings 3, Devuelto 1. The boa is told to the coordinator for its owner.
- Not tuned: the fix's numbers (6 s, one rope) are the only levers this change owns, and no lane shows anything for them to correct.

## Migration Plan

New data and one new text line written only for a variant island. No save format changes. To roll back, empty `lighthouse_caridad.tres`'s `variants`: every island is the standard again and keeps its hash.
