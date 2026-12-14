# Design: la-cantera

## Context

See proposal.md for why. What the code holds today:

- `el-faro-apagado` built chain variants as a layer: `ChainVariants.pick` draws a variant from the run seed, the index and the chain id on its own dice (stage `variant`); `ChainVariants.apply` runs after `IslandGenerator.generate` and `ParajeDresser.generated` in `IslandSource.reef_island`, writes the variant's meta, names and `variant <id>` text line, and takes the hash again. A variant changes names, absent NPCs, broken fittings and a landing line. Nothing it lists reaches the generator.
- `IslandGenerator.generate(run_seed, index, template, catalog, extra_check)` works on `IslandShapes.at_index(IslandGrowth.at_index(template, index), run_seed, index)`: copies of the chain with the ramp stage's and the shape family's fields, each keeping the chain id. `PoiPlacer._place_pois` places `chain.signature_poi_id` first (required), then the guaranteed POIs; `IslandValidator` requires both and checks `chain.poi_walk_s` bands. Growth rows exist only for `reef_traps` and may set `poi_walk_s` and `guaranteed_poi_ids`.
- `rock_colony`: signature `colonia_de_aves` (cliff top), guaranteed `cueva_de_la_radio`, `mojon`, `pocetas`, `flotsam_line`; walk bands for all five. `test_la_piedra.gd` calls `IslandGenerator.generate` directly; `test_la_piedra_solo.gd` runs seed 1 through the shell and checks the colony.
- Water at a POI comes two ways. `PoiData.water_capacity_cups > 0` lays one pick-up stack of that many cups at the anchor (`PoiPlacer`, the limestone cave's 2 rain cups). `PoiFittings.is_well` (water item, no capacity, a time per cup) stands a `Well`: an `Interactable` the host runs (bucket up or down, `receive_bucket`, the join state), drawn with a fixed `well_frames.tres`, its prompts `draw_water`/`wait_bucket`. The run bot draws from any `Well` whose `bucket_up` is true.
- `StaticHazard` (urchins, fire ants, stingray): SET, a prick on touch (damage, then `contact_effects` or bleeding), BRISTLE for `retreat_time_s` sparing whoever it pricked; no `on_struck` of its own. `CreatureAnim.pick` plays the animation named after the state (lower case) or falls back to `idle`. `CreatureData.visibility` (VISIBLE, HIDDEN, DISGUISED) is set on four creatures and read by nothing.
- `AlbumKeeper.step` keeps any creature of a kind not yet seen within its sight of the local player. `ApuntesKeeper.is_watched` skips a creature whose synced state is in its row's `aware_states` or `away_states`.
- `creature_posts.tres` is rolled from one stream per island, each rule taking its dice in table order whether or not it applies; the rocky key's gull rule is last and posts round `colonia_de_aves`.
- Every creature needs an album sight line and an apunte row (the content tests the whole suite runs).

## Goals / Non-Goals

**Goals:**
- Let a variant swap the signature POI with no change to the standard's generation, so a quarry, a blue hole's hole or a resort's hotel can stand where the chain's signature would.
- The quarry: its pit as a finite water fitting, and scorpions that are found by being stung or by striking stones.
- A hidden creature that the album and the libreta do not spoil.

**Non-Goals:**
- Variants that change the painter (twin bars, the river mouth, the buoy): a second ground rule behind one chain id is still its own change.
- A variant changing the routes, the creatures' spawn rules, the hazards or the ambient items. The scorpions reach the quarry through a post round its POI, which only the quarry has.
- Boots taken off at night and a scorpion in them; a rain refill of the pit.

## Decisions

**D1. A variant swaps the signature POI and adds walk bands; nothing else in the generation.** `ChainVariantData.signature_poi_id` (empty keeps the chain's) and `poi_walk_s` (merged over the chain's). The signature is the one POI a chain has one of and builds its identity on (the colony, the hole, the hotel), and it is placed first and required, so swapping it changes the island's one landmark without touching how the rest is laid. Swapping any POI (a general table edit) was considered: rejected for now, as no variant in the table needs more than its signature and it would let a variant drop a POI another thread relies on (`flotsam_line` for Yunior's pages).

**D2. Applied between the ramp stage and the shape, inside the generator.** `IslandGenerator.generate` takes an optional `variant` and works on `IslandShapes.at_index(ChainVariants.generating(IslandGrowth.at_index(template, index), variant), run_seed, index)`. `generating` returns its chain unchanged for null or a variant with no signature, otherwise a copy (keeping the chain id, as growth and shapes do) with the signature and a fresh merged band dictionary. After growth so a growth row's `poi_walk_s` cannot drop the variant's band; before the shape so a shape family's walk scale shrinks the variant's band as it shrinks the colony's; inside the generator so the fallback island (`spare_island` of the working chain) is a quarry too. Applying it to the template before growth was rejected for the first reason, after the shape for the second. `IslandSource.reef_island` picks first and passes the pick; `ChainVariants.apply` still writes the meta and text afterwards (its pick is the same draw). Tests that call `IslandGenerator.generate` with no variant get the standard, as they do today.

**D3. The draw does not move.** The pick reads only the run seed, the index and the chain id on its own stage, so reading it before generation draws the same variant `el-faro-apagado` did. On a quarry island the generator's own dice then meet a different POI and may place everything differently: that is the variant, and only quarry islands change. A standard island's generation is byte-for-byte the same (the scenario compares texts and hashes).

**D4. The quarry: weight 0.5, the colony's place, the colony's band.** 500 tickets of 1,500: one rocky key in three, a little more often than the dark lighthouse (350 of 1,350), because the quarry costs the party nothing it needs to cross (the dark lighthouse costs Caridad's charts). The quarry takes the colony's walk band (6 to 30 s) and stands INTERIOR on rock (the pools' placement), 10 tiles from other anchors. Without the colony the cliff colonies are not posted (their rule needs `colonia_de_aves`) and no eggs are laid; the beach colony any island from the second on may have can still nest on the pebbles; the radio cave, the cairn, the pools and the flotsam line stay, so the swim, the boat and Yunior's pages are untouched.

**D5. The pit is a fitting, not a stack.** A standing POI with a capacity and a water item is drawn at a `Well` (`PoiData.is_drawn_water`: a time per cup, or a capacity on a standing POI); `PoiPlacer` lays the capacity stack only for water that is not drawn (the cave). A stack of 20 lying on the quarry's art would read as an item on the ground and a press would take a handful at once. The pit: 20 rain cups (it is rain gathered over years: the rain cup's "agua dulce de la lluvia" holds), a 1 s hold per cup, no wait (`seconds_per_cup` 0: the bucket never goes down), dry at 0. Not refilled by squalls: the pools are the island's rain water and refill; the pit is the quarry's one reserve, so a party rations it. Not thinned by the stage and not scaled per head, like the lighthouse well (a fitting, not laid contents).

**D6. The well fitting learns a capacity and its POI's art.** `Well`: `capacity` and `cups_left` (host), `dry`; a draw at 1 cup left makes it dry, and a dry well's bucket stays down, so the run bot's `bucket_up` test needs nothing new. The cups left ride in the bucket message and the join state. `PoiData.fitting_frames` (empty: the lighthouse well's frames) gives the quarry its own sheet; a `dry` look falls back to `down` when a sheet has none. The prompts: `draw_water` with a target per POI (`draw_water.cantera`: "de la cantera"), and `well_dry` ("Ya no queda agua", "No water left") on a dry fitting.

**D7. The scorpion is a hidden StaticHazard.** The urchins' brain already stings on touch, spares the stung through a bristle and breaks when struck. Added: `visibility` HIDDEN means it shows only while it bristles; `on_struck` brings a hidden one out (BRISTLE for its retreat time) when the blow leaves it alive. Its art makes the hiding: `idle` is a loose stone (SET falls back to it) that shows the tip of a tail at its edge for a third of a second every seven (the tell an eye on the ground can catch), `bristle` the scorpion with its tail up; nothing else is drawn differently. Numbers: damage 15 and a contact effect METER_ADD energy −30 (bestiary row 33), health 10 (every blow on a static hazard is a sneak blow, since it chases nobody: a fist's 3 × 3 = 9 brings it out, the second fist breaks it, a knife's 10 × 5 or a machete's 20 × 3 breaks it at once), touch reach 0.55 tiles, out 15 s (long enough for the libreta's 10 s watch, D8). No counter: sandals guard the soles, and a scorpion stings the ankle and the hand. Posts: a row at the end of `creature_posts.tres` (so the stream every other rule reads is unchanged): chance 1, count 4 to 6, rock, within 5 tiles of `cantera`, 4 tiles walked from the landing, clear by 1.

**D8. Seen once it shows.** `CreatureBrain.shows(creature)` (true by default); `StaticHazard` answers from the synced `state_id`, so every peer agrees with no message. `AlbumKeeper` skips a creature that does not show. The libreta needs no code: the scorpion's apunte row lists SET among its `away_states`. The hidden ambushers (moray, boa, sea snake, el viejo) already set HIDDEN but run other brains, whose `shows` stays true, so nothing about them changes.

**D9. The run bot.** It draws from the pit as from the lighthouse well (it walks to a `Well` it knows with `bucket_up`) and stops when it is dry. It does not see a scorpion until it comes out (it stung someone, or was struck); from then on it keeps clear of that stone for the rest of the stay: the stone's cell and the ring round it go off the bot's walking grids (it never moves) and every agent finds a new way, as an attentive player remembers where one came out. A novice does the same. No new task. The first plan (step away from every scorpion close up, as from urchins, seen or not) was measured and dropped: it saw what no player can, and a ring of stones round the pit locked the bot at its edge for the task's 240 s, so it never drew and died of thirst beside 20 cups (Bands).

**D10. Text and pins.** The quarry island's text has the `variant cantera` line and its `poi cantera` line; parsing gives back both. `test_la_piedra_solo.gd` and any other test that needs the colony on a seed that may draw the quarry pins the standard (`ChainVariants.pin(&"rock_colony", &"")`), as the lighthouse files do.

**D11. Bands.** Careful lane (`--policies=attentive --sight=11`), heading `rock_colony+main`, 40 rocky-key seeds, `--variant=rock_colony:` against `--variant=rock_colony:cantera`, in a frozen worktree with the paired compare. Expectation: the quarry wins at least as often (water is the rocky key's killer), the stings show up as health and energy losses, not deaths. Tune only the scorpion's numbers if a lane leaves its band.

Measured 2026-12-14 on the first 40 seeds whose island 4 offers the rocky key (1, 2, 4–7, 9–17, 19, 20, 22–24, 26, 28–35, 38, 39, 42, 45, 46, 48–50, 52, 55, 58; four players on the first 20), Q = quarry pinned, S = standard pinned, wins (paired sign test):

| Lane | Round 1: Q | Round 2: Q | S |
|---|---|---|---|
| Careful (nothing carried) | 18/40 | 22/40 | 24/40 |
| Veteran (`--meta=0`) | 18/40 | 22/40 | 21/40 |
| No still (`--water=0`) | 21/40 | 24/40 | 20/40 |
| Four players | 10/20 | 13/20 | 14/20 |
| Novice | 0/20 | 0/20 | |

- **Round 1** (the first bot, which stepped away from every scorpion close up, seen or not): careful Q 18 against S 24 (p .11). Q died on the rock on 6 seeds: 3 of thirst with no cup drawn from the pit, 3 of hunger after hour-long stays. The bot stepped away from the hidden stones round the pit, so its walk to the pit gave up after 240 s at the pit's edge. Seeing only the scorpions that had come out made it walk into stings instead (5 of the 6 seeds then died to the scorpion). The bot now keeps clear of a stone once its scorpion has come out (D9), and the 6 stuck seeds give 3 wins.
- **Round 2** (D9's bot): careful Q 22 against S 24 (p .73), veteran 22 against 21, no still 24 against 20, four 13 against 14. The careful bot drew from the pit on 11 of the 40 seeds. No run died to a scorpion. Losses, careful: Q thirst 9, drowning 6, the coast guard 1, hunger 1, a reef shark 1; S thirst 10, drowning 4, a rock in a crossing 1, hunger 1.
- Against the bands: careful 55% (in band, at its top; the standard's 60% is main's level), veteran 55% (at most 65%), novice 0% (at most 15%). The quarry is no harder than the standard rocky key: no tune.

**References (ideas only).**
- DCSS `maps.cc` `random_map_for_place`: several vault definitions share a place and one is chosen by weight. Borrowed: one place, one of several builds, chosen by weight from the level's seed. Rejected: whole-map alternatives; ours keeps the chain's ground and swaps one landmark.
- Brogue CE `Architect.c` `buildAMachine` with the blueprint catalog: a machine's features vary while its room comes from the level. Borrowed: the landmark is the variable part laid into an unchanged level.
- Shattered Pixel Dungeon `actors/blobs/WellWater.java` (a magic well's water, used up and gone) and DCSS `terrain.cc` dry fountains (`DNGN_DRY_FOUNTAIN`): borrowed: a fixed water source with a set number of uses that visibly goes dry. Rejected: one use; ours gives 20.
- Don't Starve Together, wiki "Pond": a fixed water body that never runs dry. Rejected: our pit runs dry, because thirst is the rocky key's pressure and an endless source would end it.
- Shattered Pixel Dungeon `levels/traps/Trap.java` (`reveal`, `hide`) and `actors/hero/Hero.java` `search`: a hidden hazard found by probing. Borrowed: a blow on a stone finds what hides under it. Rejected: a search action; striking is the probe.
- Brogue CE `Monsters.c` `monsterCanSubmergeNow`: a monster that hides and surfaces. Borrowed: out after striking, hidden again later.
- DCSS `dat/mons/scorpion.yaml` (a poison sting) and Shattered Pixel Dungeon `actors/mobs/Scorpio.java` `attackProc` (a crippling sting from a hunter). Borrowed: a sting that leaves you weaker after the blow (our energy loss). Rejected: a scorpion that hunts or shoots; ours waits under its stone.
- Don't Starve Together, wiki "Tentacle": hidden in the marsh ground, it rises to strike whoever walks by and sinks again. Borrowed: strike from hiding, then hide again; the tell is the ground. Rejected: a reach of several tiles; ours stings only the foot on it.

## Risks / Trade-offs

- [The quarry draws on seeds tests already use] → The colony checks pin the standard; the quarry tests pin the quarry; seed lists in docs are generic.
- [A different signature changes how the rest of the island is laid on quarry seeds] → That is the variant; 200 seeds are checked for the fallback and the walk bands.
- [A party of four shares 20 cups] → The rock pools are still there and refill on squalls; the bands lane with four players tells if it is short.
- [Hidden stones read as decor and frustrate] → The stone look is one shape only scorpions use; the album hint and the landing area teach it on the first sting, and a fist is enough to test a stone.
- [Changing `is_well` turns another POI into a fitting] → Only a standing POI with a capacity changes; the cave does not stand, the lighthouse well has no capacity; a test lists which shipped POIs are drawn water.

## Migration Plan

None: data and code ship together; a standard island is unchanged, so saved profiles and runs in other chains read the same.
