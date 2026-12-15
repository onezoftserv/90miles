# Design: los-gemelos

## Context

`docs/ISLANDS.md` "Chain variants" lists the sandbar's Variant B, the twin bars: "two bars with a channel between; stingrays in the channel; players may start on different bars". The sandbar is island 1 of every run, drawn by hand (`resources/islands/sandbar.tres`, 112×92). `el-caserio` let a hand-drawn island list variants drawn whole (`IslandLayoutData.variants`, `ChainVariantData.layout`, `ChainVariants.pick_layout`/`drawn_layout`, the `variant <id>` line in the dressed text). Everything else the twin bars need exists:

- The stingray `raya` (BESTIARY row 17): a static hazard buried in shallows, 10 health a sting, countered by crouching or sandals. Its own spawn rule posts it on reefs only.
- `IslandLayoutData.creature_glyphs`: a glyph whose cells stand a creature, placed by the host before the table's posts (`CreaturePosts.place`).
- `coop_spawn_glyphs`: player *n* of a co-op party appears on the cell of the *n*-th glyph; `solo_spawn_glyph` for one player.
- The tide (`TideKeeper`, `TideBand`): twice a day (90–270 s and 450–630 s of a 720 s day) the shallows within one cell of a beach read as beach.

## Goals / Non-Goals

**Goals:** the twin bars drawn as a second sandbar layout, the same counts as the crescent split over two bars, a channel with buried stingrays and a ford that dries at low tide, split co-op starts, a sign at the ford, name and landing line, tests (unit, solo, co-op), bands.

**Non-goals:** new code paths for variants (el-caserio's are enough), new creatures (the stingray exists), a third island-1 layout, stingrays that move back after the tide moved them, new art (the sign is the existing sign).

## Reference games

- **DCSS** (`dat/des/arrival/*.des`; `docs/develop/levels/introduction.txt`, "Arrival vault", "Not too much loot!", "Be especially fair when creating arrival vaults"): the first floor's start is drawn from many hand-made arrival vaults, each with very little loot, so nobody restarts to fish for a rich one, and with little danger, because each is played very often. **Borrowed:** island 1 gets a hand-drawn alternative that holds exactly what the crescent holds, and its danger (four buried rays, 10 health each) is light and avoidable. **Rejected:** many small alternatives; one drawn layout is the docs' table.
- **Shattered Pixel Dungeon** (`levels/rooms/special/PoolRoom.java`, `actors/mobs/Piranha.java`): a pool guarded by piranhas between the door and a prize, with a potion of invisibility placed elsewhere on the floor as the way past. **Borrowed:** the water between the halves is the guarded way, and the way past is always at hand (crouch to shuffle, sandals, or wait for the low tide at the ford). **Rejected:** guards that hunt and kill; the rays only sting what steps on them.
- **Brogue CE** (`Globals.c` monster catalogue, the eel: it submerges in deep water and strikes from it): **Rejected:** a hunter in the water; the channel's danger is buried and still, read by care, not reflexes.
- **Don't Starve Together** (wiki "Florid Postern"; "Tides" is not a DST system, so nothing is taken there): every player arrives at the same portal. **Rejected** for this island: a duo starts on different bars, which gives the first minutes of a co-op run a goal of its own (meet up).

## Decisions

**D1. Drawn whole, el-caserio's way.** `resources/islands/variants/sandbar_gemelos.tres` (id `sandbar_gemelos`, outside the catalog), listed on `sandbar.tres` as variant `gemelos`. No new variant code: the draw, the copy under the island's id, the dressing, the text line and the readers are el-caserio's.

**D2. Weight 0.5** against the standard's 1.0, as every variant so far: about one run in three starts on the twin bars (measured at island 1's own index, 1: 138 of 400 seeds, the first 1, 2, 9, 10 and 13; the co-op check's seed 1 draws them).

**D3. The two bars hold the crescent's counts** ("Sandbar contents"), split between them, and its size ("Bigger handmade first islands": 1,650–1,800 land cells, tide pools included, at least four brush patches of 8–15 cells, every land cell reachable on foot or wading).
- North bar: the ruined hut as on the crescent (its 4×3 block of shade glyphs: the bench `W`, the tarp, the knife, 2 rope and 2 driftwood), the hut note `n` just south of it, 3 palms, the solo start `S` and co-op starts `1` and `3`.
- South bar: the flotsam line on its inner beach facing the channel (2 inner tubes, 3 plastic jugs, 1 rope, refreshed after a squall as on the crescent), the raft site `B` on that beach, the 3 tide pools on its outer shore, 3 palms, co-op starts `2` and `4`.
- Both bars: 6 driftwood on the beaches (3 and 3, refreshed after a squall) and 3 dry grass on the dunes (2 and 1).
- 6 palms holding 7 coconuts (2, 1, 1, 1, 1, 1 in reading order), two of them nest palms, as on the crescent.

Nothing is added, so nobody restarts a run to fish for the twin bars (DCSS's arrival vaults).

**D4. The channel.** Shallows 4 to 6 cells wide between the bars' inner beaches, running east to west and open to deep water at both ends: it is a channel, not a lagoon, and every cell of it is a swim (shallows are water to the movement model). Its width keeps its middle under water at low tide everywhere but the ford.

**D5. The ford (el paso).** At one place, two beach spits narrow the channel to exactly 2 cells. The low tide's band uncovers every shallows cell within one cell of a beach, so both of the ford's cells read as beach while the tide is out (half of every day): the bars join by a dry walk. Nothing stands on the ford's cells (a pick-up keeps its cell's water). At high tide the ford is a 2-cell swim like the rest of the channel. The ford is in the channel's east half, away from the straight line between the hut and the flotsam, so it is a choice: walk round to it, or swim straight across.

**D6. Four stingrays** stand on the layout's creature glyph `R` (`creature_glyphs = {"R": &"raya"}`, terrain shallows) in the channel, each at least 2 cells from any beach cell (the low tide never uncovers it, so the tide never moves it) and at least 4 cells from either ford cell. Two lie across the straight line between the hut and the flotsam, one across the line between the solo start and the raft site, one in the west half. Their sting, counters and album line are the stingray's own; the bars' fixed cells are the hand-drawn island's way (an arrival vault places its few monsters by hand).

**D7. A sign at the ford** (`m`, on the north spit): "Por aquí se cruza seco cuando la marea 'tá baja. Si 'tá alta, arrastra los pies, que el canal 'tá lleno de rayas." ("You cross here dry when the tide's out. When it's in, shuffle your feet: the channel's full of stingrays.")

**D8. Different starts.** Co-op `1` and `3` on the north bar, `2` and `4` on the south bar, each on dry sand at least 3 cells from the channel, and each 20–30 tiles from the next in join order, as on the crescent ("Scattered landing"): a duo starts one on each bar, three players two and one, four players two and two. The solo start `S` is within 4 tiles of the hut. A solo player crosses at least once, since the tubes and the raft site are on the south bar.

**D9. Routes and parajes as the crescent's.** `route_ids` raft and binoculars swim, the row for Ramón's boat at 0.3, and the crescent's parajes rules (zones 3 to 4, empty 10, apart 12, keep 5, site 6). The variant lays them on its own ground.

**D10. Name, description, line.** "Los bancos gemelos" / "The twin bars"; description: two bars and a channel, the hut on the north bar, the flotsam and the tide pools on the south bar. Landing line (said once when the run starts there, as any variant's line is told on an island's first load): "Dos bancos y un canal por el medio... Aquí alguien se va a mojar." ("Two bars and a channel down the middle... Somebody's getting wet here.")

**D11. Tests start on the crescent.** Every shell test starts on island 1, and a test that does not choose a seed rolls one from the global generator (fixed per test by the pre-run hook's `seed(90)`), so with a third of seeds drawing the twin bars, which tests stand on them would hang on what each test happens to roll first, and would move whenever anyone changes that. The GUT pre-run hook pins the sandbar's standard (`ChainVariants.pin(&"sandbar", &"")`) when each script starts and after each test ends (after its `after_each`, so a test that unpins everything still leaves the next one on the crescent). GUT runs `before_each` before `start_test`, so a test that wants the twin bars pins them in its `before_each`. The coast cay's village is not held this way: it is reached by fewer tests and `el-caserio` pinned the few that need the bunker. **As built:** 39 suites build a copy of the sandbar under another id to offer a route on island 3, and a copy drew its variants by its own id, so the pin missed it and some suites stood on the twin bars (three failed in la-boya's batch). The sandbar now names the island its variants belong to (`IslandLayoutData.variant_owner = &"sandbar"`, read by `variants_owner()`, which is the island's own id when unset): the draw's dice and the pin are keyed by it, so a copy draws, and is pinned, as the sandbar. Every other island keeps its own id, so no draw moves.

**D12. The co-op whole-run check** (`tests/manual/coop_full_run.gd`, CI) keeps whatever island 1 its seed draws; if its seed draws the twin bars, the script's steps are made to work there (its client may start on the other bar). **As built:** its `--seed=1` draws the twin bars. It was first measured at journey index 0, where seed 1 is the crescent, but a run's first island is index 1 (`IslandHistory` counts from 1), and the PR's co-op check failed twice before the draw was measured again at 1 (the tests' `INDEX` is now 1). The script's island 1 steps pass on the twin bars unchanged, split starts included. There the Ramón's-boat row rolls (the crescent's does not at that seed), so the run left island 1 by the night boat, which showed D16, and left the raft behind with the locker its fittings had stocked for the late joiner on island 2 (a boat leaves the raft, and the next island builds one). So when four play, the script sends the raft from the island before the late joiner's (its locker check needs the locker across) and takes no boat there. The reef's fishing boat on island 3 keeps that route, its shore fire and the next island's first look in the check.

**D13. The run bot.** No rule is planned. Its paths take the dry way when there is one and otherwise the way with the fewest water cells (water costs 12 a cell), which is the ford; it does not know the tide. The bands decide whether it needs one (crouching in the channel, or waiting for the low tide). **As built:** the probe (careful, seeds 1–3) died of thirst on island 1 every time: its path crossed the channel over a stingray, it stepped away toward land a step off, repathed over the ray again and spent its energy treading water beside it, stung each time (D15 made the rays real). So a seen static hazard standing in the water now costs four times on its swimming grid, on its cell and the ring round it, and out in a channel with no land a step away it swims off from one (`_swim_round`, `_evade`), as an attentive swimmer goes round a ray they can see. Seeds 1–3 then left island 1 after 491–567 s at full health. It still knows nothing of the tide or the shuffle.

**D14. Bands.** Frozen copy, `run_bot_table`, heading main, careful (`attentive --sight=11`) party 1 seeds 1–40 with the twin bars pinned (T) and the crescent pinned (C); the veteran (`--meta=0`), four players (seeds 1–20) and the novice (T, seeds 1–20). Targets: careful 35–55%, veteran at most 65%, novice at most 15%. If the twin bars leave a band the crescent keeps, tune only the twin bars (the rays' count first). D15's fix is measured on its own: the careful and veteran lanes with the crescent pinned, without the fix (O) against with it (C), so the reef path's win rate before and after is in the PR for the difficulty work.

**D15. Hazards in the shallows (a fix the channel needs).** Building the channel showed that no hazard in the shallows could ever touch a real player: `StaticHazard.touching` skipped anyone swimming or diving, and the movement model swims every SHALLOWS cell, so the reef's urchins (`los-erizos`) and stingrays (`lo-que-se-pisa`) let every barefoot wader pass, and the stingray's crouch counter could not fire in the water either (a crouch there is a dive). Their tests set the movement state by hand. Nobody else had it (coordinator, 2026-12-14 17:19 UTC), so it is fixed here. **The rule:** in the shallows the feet reach the bottom, so a swimmer or diver on a SHALLOWS cell (read on the body's own terrain, the one its movement swam, the tide's included) wades onto a hazard there; only a swimmer in deeper water passes over. For a crouching counter, a dive, or a swim with crouch still held once the dive ran out (`StaticHazard.keeps_low`), is the shuffle, so the stingray's hint ("Agáchate y arrastra los pies por el bajo") and the ford's sign mean what they say. A dive costs its 10 energy as before. The urchins have no crouching counter, so a diver in the shallows is pricked like a wader (no swimming under them). **Rejected:** a wading movement state in the shallows (it would change every swim, drowning, energy and dive rule for one hazard); rewording the sign and hint to sandals only (the shuffle is the stingray's own counter). The run bot already steps away from any static hazard within 1.2 tiles when it can step onto land (los-erizos), so no rule is added for it; the reef path is measured before and after (D14).

**D16. A fire of the island left behind is no smoke (a fix the co-op check found).** The check called Ramón's boat with a fire on the twin bars' shore and landed on the coast cay at night. In the first frame there the coast guard's launch saw smoke at the sandbar's fire position, landed its squad (smoke has no landing grace) and took the host at the landing before anyone could move; the run could not go on. The host's travel queues the old island's structures for deletion (`IslandTravel._clear_level`), and they stay in the tree, in the lit-fire group, until the frame ends; a slow frame (every CI runner's: 0.5 to 1.3 s) steps physics several times first, and the new island's patrol looked then. `WorldEvents.smoke_sources` and `CreatureWorld.lit_fires` now skip a node queued for deletion or hanging from one (`WorldEvents.is_leaving`), so neither the patrol's smoke watch nor the creatures that fear firelight see a fire that is going. **Rejected:** removing the structures from the tree at once, as the session's own children are: the entities' spawner replicates their freeing to the clients, and the readers are the two places that matter. Any run that leaves an island with a fire burning could meet it, the check's own fishing boat off island 3 on main included (a red run on #277 had a client captive on island 4 with no input reaching the host, which fits, though its log could not show the captor).

**Bands (4.2, 4.2b).** Frozen copy of the branch with the run-bot rule in (D13), paired by seed, island 1 pinned to the twin bars (T) and to the crescent (C), the shallows fix in both; 40 seeds a lane, 20 for four players and the novice.

| Lane | Twin bars | Crescent | Sign test |
|---|---|---|---|
| careful (`attentive --sight=11`), 1 player | 19/40 (48%) | 19/40 (48%) | p 1.00 |
| veteran (`--meta=0`) | 16/40 (40%) | 21/40 (53%) | p 0.33 |
| careful, 4 players | 9/20 (45%) | 10/20 (50%) | p 1.00 |
| novice | 0/20 | | |

All in band (careful 35–55%, veteran at most 65%, novice at most 15%), so the twin bars are not tuned. No twin-bars run died on island 1 (one careful crescent run did, seed 14); thirst stays the main loss on both, and the extra careful drownings on the twin bars (6 against 4) are on the last bar's tide, not on island 1. The careful party leaves the twin bars sooner and less thirsty (559 s against 619 s; lowest thirst there 46 against 31), the veteran later (550 s against 430 s). The veteran's gap is not significant.

The shallows fix on its own (D15), crescent pinned, the same bot without the fix (O) against with it (C):

| Lane | Without the fix | With it |
|---|---|---|
| careful, 1 player | 19/40 | 19/40 |
| veteran | 21/40 | 21/40 |

All 80 paired runs end the same way at the same game second: the run bot swims round every hazard it sees in the water in both copies (D13), so it never wades onto one and the fix costs it nothing. The reef path gets harder only for a player who wades onto urchins (5 and a bleed) or a stingray (10 and a bleed) without sandals or a crouch, which is the danger those creatures were drawn to be.

## Risks / Trade-offs

- [Island 1 is every run's start] → the counts match the crescent (D3), the danger is four rays that crouching or sandals stop, and the ford is dry half the day; the bands measure it.
- [Tests that read the crescent] → the pre-run hook holds the crescent for every test (D11); only the twin bars' own tests leave it.
- [A stingray on a cell the tide uncovers] → every ray is 2 cells from any beach (D6), so the tide never moves one; a test checks the cells.
- [The co-op check's seed] → D12.
- [The fix makes the reefs harder] → urchins and stingrays now sting waders on every reef; the bot steps around them as an attentive player does, and the before and after numbers go in the PR (D15).
- [Split starts confuse a first co-op run] → the landing line and the sign at the ford say it, and both players see each other across the channel from the start.
