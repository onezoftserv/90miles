# Design: el-hoyo-azul

## Context

See proposal.md for why. The pieces this change stands on:

- The reef chain (`reef_traps`, painter `ReefRingPainter`, layout rule `REEF_RING`) is one long landmass round a bent spine, its sea level set by a rank cut at a drawn land target (`land_of`, which already takes an `extra_percent` for painters that carve water back), ringed by two cells of shallows, with a rock shore, a lee beach and rock patches inland. Its signature POI is the lobster traps, where Ramón (island 3, with his `las-nasas` lays), Garrido (island 3) and Eusebio (island 5) stand. Its guaranteed POIs are the flotsam line, the palm grove, the limestone cave and the empty raft. The tide's low-tide chamber is cut beside the cave's shaded rock (`TideBand.chamber`), and an island with no cave has none.
- `la-boya` added `ChainVariantData.generation_overrides` (fields of the generator's copy of the chain, set last, so they win over the variant's `poi_ids` and the stage's growth). `ChainData.LayoutRule.BLUE_HOLE` (7) and `DataEnums.TerrainFeature.DEEP_HOLE` have been listed since the generator was written; nothing paints them. `PoiData.dive_count` ("dives needed to recover the loot") is in the data and read by nothing.
- `la-desembocadura` (stacked under this change) made brackish water a POI's edge (`Placement.LAGOON_EDGE`), let posts stand on water round a POI (`CreaturePostRule.near_poi_id`), and keeps a shark's goals to the water joined to it (`CreatureNav.joined`).
- `lo-pesao` made the outboard (`wreck_motor`) a heavy find with no use of its own: Yoyo takes it as two parts, and the raft carries it as cargo. A heavy find carried within reach of a build site or raft job that still needs it goes in by itself, and `HeavyLoads.lay` lays one at runtime on every peer. The drum's fitting (`raft_tanque`) is the model: a `VESSEL_UPGRADE` recipe with the heavy find among its inputs.
- `StaticHazard` (urchins, stingray, fire ants, scorpion) touches players on foot or wading; since `los-gemelos` a swimmer on a shallows cell wades, and a swimmer in deeper water passes over. The STUNG status is a man o' war's (its own drift brain); `EffectData` `DRAIN_MULTIPLIER` is a timed drain (the manchineel's thirst ×2 for 60 s).
- The boatman's tow (`LancheroTow.towed`) cuts a crossing's plan by a share: the cut stretch never comes, later beats come sooner, a squall keeps its time, and a crossing too short to cut loses its worst beat. `Crossing.launch` applies it on the host before the plan is sent.
- Movement: a dive is a crouch in water (`MovementStep.Move.DIVE`, 10 energy, at most 5 s, crouch released before the next). The host simulates every player, so the host's body knows a client's dive.

## Goals / Non-Goals

**Goals:**
- A blue hole drawn from the reef chain by its overrides, valid for any run seed, with every place reached without swimming, and the standard reef's text and hash unchanged.
- The outboard raised by a timed dive count that works the same for one player or four, and given a use that any outboard can have.
- The lionfish as plain data on the STATIC_HAZARD brain, with the one switch it needs (touching swimmers) read from data the brain already has.

**Non-Goals:**
- Cold water (the "Deep, cold" of the set-piece row): no warmth meter exists; the dive's 10 energy and the lionfish are the cost.
- Sharks in the hole: an inland hole joins no sea, so none can swim in; the reef's sharks stay offshore.
- Water from the hole (a blue hole's fresh lens): the island loses the cave's two cups on purpose ("shade is the problem"); the coast cay's brackish drink stays the village's.
- A run-bot dive rule: the bot walks round the hole and swims round lionfish it sees; the bands measure the hole without its prize. (The bot did need one fix the hole's shapes showed, D11.)
- The motor drawn on the raft: it is spent as the crossing starts, so the crossing never draws it, and a beached raft's fitting with no look draws nothing (`RaftFittingsLook`).
- Lionfish on other reefs or in the wreck's holds (BESTIARY's "Reef, wreck holds"): the shipwreck is another thread's; the posts row is the hole's only.

## Reference games

- **Shattered Pixel Dungeon**, `levels/rooms/special/PoolRoom.java` `paint()`: a prize on a pedestal across a pool, three piranhas in the water, and `level.addItemToSpawn(new PotionOfInvisibility())` so the level holds a way past them. **Borrowed:** a prize guarded by what lives in the water round it, and the island holding the answer (the spear, the gaps between lionfish, rope for the fitting is common). **Rejected:** a prize reached by one swim: here it takes three timed dives, so co-op shares the work and solo spends the energy. `actors/mobs/Piranha.java` (a hunter bound to water) is **rejected** for the lionfish, which never moves: a hazard to go round, not a chaser.
- **Brogue CE**, `Items.c` `updateFloorItems` (`T_MOVES_ITEMS`: deep water carries an item to a neighbouring cell each turn) is **rejected**: the outboard stays at the bottom until raised, so nothing is lost to the hole. `Time.c` `updatePlayerUnderwaterness` (only a body in deep water is submerged) is **borrowed** as the dive rule: only a diver on the hole's deep water reaches the bottom; a swimmer on top does nothing. The deadly lichen (`Globals.c` tile `LICHEN`, `T_CAUSES_POISON`; its monster row in `variants/GlobalsBrogue.c`) is **borrowed** for the lionfish: a thing that never moves, hurts whoever touches it with an effect that lingers, and is best killed from a step away.
- **DCSS**, `terrain.cc` `feat_eliminates_items()`: an item in deep water is out of reach for good unless the species likes water. **Inverted:** the hole keeps its prize for anyone who dives; breath is the limit, not the species.
- **Don't Starve Together** (wiki pages "Pinchin' Winch", "Sunken Chest", "Heavy Objects"): a sunken thing raised from the sea floor with effort comes up as a heavy object carried in both hands. **Borrowed:** the raised prize as a heavy find (already `lo-pesao`'s). **Rejected:** the boat-mounted winch: the party dives. "Overheating" (summer shade from trees and umbrellas) is the shade problem the missing cave leaves. The Shipwrecked "Jellyfish" page (a sea creature that stings whoever strikes it in melee) is **borrowed** loosely: the lionfish is answered from reach, the spear's two tiles.

## Decisions

### D1. The variant is data on the reef chain

`reef_traps.tres` lists `hoyo` (weight 0.5), named "El hoyo azul", with its description and landing line, the hole (`hoyo_azul`) as its signature POI, `poi_walk_s` {`hoyo_azul`: 0–60 s} and `generation_overrides` {`layout_rule`: `BLUE_HOLE`, `guaranteed_poi_ids`: [`lobster_traps`, `flotsam_line`, `palm_grove`, `balsa_vacia`], `poi_chances`: {`uvero`: 0.5}, `poi_count`: 5–6}.

- **The hole is the signature, and the traps stay as a guaranteed POI.** The placer puts the signature first, and the hole has the fewest places to go (the 40 rim cells) while the traps can stand on most of the rocky shore. Placed after the traps, the hole lost its rim to their 16 tiles' spacing on about half the attempts (probe at the smallest reef, island 3: 2.97 attempts an island against the standard's 1.30). The traps are still placed on every blue hole, so Ramón's first meeting and his `las-nasas` lays, Garrido and Eusebio (their NPC spawn rules name `lobster_traps`) are where they always were, and the docs' table line ("a variant swaps the signature POI") holds.
- **No lower walk bound for the hole.** The painter puts the hole where the land is widest, and that is often right behind the lee beach where the party lands: a probe at islands 3 and 6 found the rim 1–8 s from the landing on about a third of the attempts, and a lower bound of 8 s threw each of those islands away. A hole by the landing is the first thing a party sees, which suits the island's signature.
- **The guaranteed list is overridden, not added to.** The variant's `poi_ids` (el-hotel) add a POI and raise the POI count; they cannot take the cave away. One override puts the traps in the cave's slot.
- **The rolled zones and the count too, because of the growth table.** On the reef's first two stages (`island_growth.tres`) the cave is not guaranteed but rolled among the zones (`poi_chances` {cave 1.0, sea grape}, one drawn), and the POI count is 4–5. The overrides are set after the stage, so `poi_chances` {`uvero`: 0.5} keeps the cave off every stage, and `poi_count` 5–6 makes room for the hole's five required POIs and the sea grape on every stage.
- **Alternative rejected:** a new chain `reef_blue_hole`. The fork graph, the growth table and every reader of the reef's id would need it.

### D2. The hole painter cuts after the reef's painting

`BlueHolePainter.paint` calls `ReefRingPainter.paint(chain, land_rng, bands_rng, HOLE_CELLS)`: the reef's own steps with the rank cut taking `HOLE_CELLS` more land (a new last parameter, default 0, so the standard reef draws and cuts exactly as before). Then:

1. **The middle:** the land cells whose Chebyshev distance to water is largest; with that distance under `HOLE_FROM_SEA` (7) the attempt fails ("hole: no land 7 cells from the sea") and the generator draws again. Ties are broken by one draw of the land dice, after every draw the reef made.
2. **The cut:** every cell within squared distance 12 of the middle is deep water (a disc of 37 cells, radius 3); every other cell beside one of those, 8 ways, is brackish water (the ring, one cell wide, 32 cells); every land cell beside the ring, 8 ways, is limestone rock (the rim). `HOLE_CELLS` is the disc and the ring (69 cells), counted from the same rule, so the land count after the cut is what the rank cut was aiming at.
3. **The rest is recomputed:** the land mask, the land count and `to_water`, so the POI placer's distances see the hole.

With the middle 7 cells from the sea, the ring 4 cells round it and the rim 5, at least one more land cell stands between the rim and the shore on every side: the hole never cuts the island in two, and it joins no other water. **Alternative rejected:** a hole in the reef flat off the beach (Dean's Blue Hole's look). The reef's shallows are 2 cells wide, so a hole there would be a bite out of the ocean, with sharks in it and nothing to tell it from the sea.

### D3. The ring is brackish

The ring is the rain lying on top of the hole, and on the reef only the hole has brackish water. That makes the hole findable from data alone: the POI anchors `LAGOON_EDGE` (land beside brackish, `la-desembocadura`) and the lionfish's posts take brackish cells round the POI, with no new placement and no painter output read outside the painter. Brackish water is swum, as deep water is, so nothing about moving changes.

### D4. The hole's POI asks for dives

`pois/hoyo_azul.tres`: `LAGOON_EDGE`, anchor on rock, standing with a sign (las-noventa-millas' POI sign), no shade, no loot, and three new dive fields beside the old `dive_count` (3): `dive_s` (3.0, the seconds of one dive spent near the middle), `dive_reach_tiles` (1.5) and `dive_prize_id` (`wreck_motor`). `dive_count`'s comment changes from "to recover the loot" to "to raise the prize". A prize is raised at the hole's middle, not laid by the placer: a heavy find is never a pick-up.

### D5. `HoleDive` counts the dives on the host

A keeper furnished on every peer for an island whose layout places a POI with `dive_count` above 0. From the POI's anchor it fills the brackish and deep water it touches; the middle is the deep cell farthest from anything that is not deep (one cell for the disc). Each physics tick the host looks at each player in the run: diving (`Move.DIVE`) on a deep cell within `dive_reach_tiles` of the middle adds the tick to that player's dive; when it reaches `dive_s`, the dive counts once; leaving the dive clears it. Each counted dive goes to every peer as one RPC with the count (a late joiner gets the count silently with the island's state). At the last, the host lays the prize with `HeavyLoads.lay` on the rim cell nearest the middle that is not the sign's cell. The count lives with the keeper, so it is the island's and goes with it.

The lines go on the run HUD's notice row (`DiveWatch`, beside the flood watch, news priority, 3 s), from `hud_text.tres`: `hole_dive` "Un tirón más a lo que hay en el fondo (%d/%d)." and `hole_raised` "¡Salió del fondo! Quedó en el borde.", each with a POI's own line under `hole_dive.<poi id>` / `hole_raised.<poi id>` when it has one; the blue hole's are "Un tirón más al motor de Chicho (%d/%d)." and "¡Salió el motor! Quedó en el borde del hoyo." (the Chicho of the sign's second hand). A line per POI keeps the keeper free of words, so another hole can ask for dives with its own prize.

- **Why time in reach, not a press:** a dive already holds crouch, and the interaction picker does not run under water. Three seconds of a five-second dive need the diver to go down at the middle and stay there.
- **Why the party's count:** a lone player makes all three dives (30 energy and the swim); two players share it. Nothing needs a teammate.

### D6. The outboard fitting is spent as the crossing starts

`recipes/raft_fuera_borda.tres` ("Motor en la popa" / "Outboard on the stern"): 1 outboard and 2 rope, 20 s, no station, Construcción's speed-up as the drum's, `VESSEL_UPGRADE` with no integrity and one modifier: `SET VESSEL_MOTOR_SHARE 0.35` (the stat appended to `ModifierData.Stat`). `MotorPush` (new, pure) reads the largest share the fittings set, cuts the plan with `LancheroTow.towed` (`CrossingTuning.motor_min_left_s`, 60 s, as the boatman's), and gives the fittings without the motor. `Crossing.launch` cuts the host's plan after the tow, and every peer hands `setup` the spent fittings, so the crossing, its snapshot, its result and the next island's raft have no motor.

- **Why one crossing:** a jug's worth of fuel. A motor that pushed every crossing for the rest of the run would outweigh every other fitting; one push equals Yoyo's tow, which is the motor's other use.
- **Why a new stat and not the sail's pace:** every fitting that multiplies `VESSEL_CROSSING_PACE` is treated as the sail (`CrossingSail`: furled, ripped by a squall).
- **No look on the raft:** the fitting lasts until the launch and `RaftFittingsLook.PIECES` lists no motor, so a beached raft shows nothing for it; a stern piece is left for the art pass.
- **Any outboard counts:** lo-pesao's motor rolled on any reef can be fitted too. That is the "favour" lo-pesao left open; the bands of this change measure the hole, and the standard reef's paired runs use the same build.

### D7. Lionfish: data on the static hazard

`creatures/pez_leon.tres`: `STATIC_HAZARD`, domains `SHALLOW` and `DEEP`, visible, 6 health, 15 damage, reach 0.55 tiles, bristle 4 s (`retreat_time_s`), `contact_effects` [`DRAIN_MULTIPLIER` thirst ×1.5 for 60 s], loot one raw fish, codex texts, sheet. The bestiary's "heat ×1.5 for 60 s" is that drain; the STUNG status stays the man o' war's (its time is a global tuning, and `APPLY_STATUS` does not start it).

A hazard whose domains name `DEEP` hangs in the water column (`StaticHazard.in_the_water_column`): `touching` takes whoever is in the water within its reach (`CreatureWorld.in_water` at the body), swimming, diving or wading, and never a body on land beside it. Every other static hazard keeps the shallows' rule (a swimmer touches only where it wades). No shipped static hazard named `DEEP` before, so the urchins, the stingray, the ants and the scorpion are unchanged.

- **Why the water and not the swim:** a lionfish on the hole's brackish ring would otherwise sting a player standing on the rim within its 0.55 tiles; on land the spines are out of reach whatever the distance says.

### D8. Posts round the hole

A row appended to `creature_posts.tres`: `pez_leon`, chance 1, from island 2, on brackish water within 12 tiles of `hoyo_azul`, 5–7, `clear_tiles` 1 (no two in neighbouring cells: each at least 2 cells from the others and from the sign), at least 8 tiles from the landing, chain `reef_traps`. With `clear_tiles` 2 the 32-cell ring held only 4 on seeds 13, 17 and 18; with 1, every seed 1–20 stands 5–7. Appended last, so every earlier row draws as before; the standard reef has no hole POI and gets none.

### D9. Album, libreta, sign and art

The lionfish's sight line, codex text and hint; a libreta row (`mark_states` SET and BRISTLE, as the urchins'). The sign's two lines. The sheet's source is a hand-drawn 64×16 strip in `tools/art/fixes/creatures/pez_leon.png` (four 16×16 frames in the master palette's reds and creams, facing right as every side frame does: two of it hanging, fins fanned, then two with the spines raised), built into `game/assets/art/creatures/pez_leon.png` by `tools/art/creatures.py` from its `creature_sheets.json` entry (rim and outline as the other sea creatures), credited as own work. `pez_leon_frames.tres` names `idle` and `bristle`: `CreatureAnim.pick` plays the state's name, and BRISTLE is the state a hazard shows when it is out (la-cantera's scorpion's name).

### D10. Water shut in by land is no one's sea

The hole is the first deep water on any drawn island that does not reach the grid's edge, and two readers took any water cell of the right kind: `CreatureSpawner._offshore_spots` (the reef shark and the tiger shark on deep water 2 to 10 cells from land, the barracudas' school, the patrol boats) and `IslandRoutes.shore_water_cell` (where a carrier floats: deep or shallow water beside something else, and the hole's disc is beside its brackish ring). Either could have put a shark or the fishing boat in the hole. `TerrainQuery.open_sea(terrain, size)` marks the water joined to the grid's edge through water (4 ways, over the island as drawn); `CreatureNav.open_sea(cell)` keeps it for the spawner; a water cell outside it is skipped by both. Land cells are untouched (the crabs' beach rule reads the same list). The tide runs through mangrove roots: the flood crosses MANGROVE cells as well as water, so the maze's ponds behind the roots are the sea's. With water alone the first build read them as shut in, and the skiff's carrier was moved off its pond to the coast (`test_la_desembocadura`).

- **Why every water cell and not only deep:** a boat in a pond is as wrong as one in the hole. No shipped rule spawns in shut-in water (the old crocodile stands by its skiff through `poi_ids`, which this does not touch), and a sighting is the nearest open cell, so a standard island's cells are the same. Probe, every shipped island and variant (seeds 1–5 at two indices): water shut in by land lies only in the blue hole (69 cells), the coast cay's closed lagoon (76, on both its faces) and the crescent's and twin bars' tide pools (3). On the coast cay and the sandbar, over seeds 0–7, no spawn rule that applies there and no carrier's cell changes (the rules that list shallows are the reef's).
- **Alternative rejected:** a brackish disc (no deep water at all) keeps every reader as it is, but the hole would neither look nor read deep, and a dive is made in deep water.
- **Borrowed:** Brogue CE's `Architect.c`: `designLakes` keeps a lake only where `lakeDisruptsPassability` finds the level still connected (the hole's rim and the land beyond it, D2), and `fillLakes` fills each lake by its own rule, apart from the rest of the level; here the sea's rules keep to the sea and the hole's posts (D8) are its own.

### D11. The run bot keeps off targets beside a seen hazard

The hole itself needs no run-bot rule: the bot walks round it and swims round the lionfish it sees. The first probe (careful, seeds 1 to 3, the hole pinned on every reef) showed a stall that the hole's island shapes happened to make. On seed 2's island 3 a palm stands at the shore with an urchin field one tile off in the shallows. The bot steps away from a seen static hazard within 1.2 tiles (`_evade`, `los-erizos`), walked back to the palm on its next step, and kept that up for 450 s until a raid came; it died of thirst there, where the standard reef's seed 2 left in 24 s. `_free_for` now also skips a palm or pick-up within that distance of a seen static hazard the agent does not wear the counter to (`_by_a_hazard`), as `la-jauria`'s ringed dens are skipped, and the agent picks another. A standard reef can draw the same conflict, so both arms of the bands run on the fixed bot. With it, seed 2 wins on the hole (island 3 left after 71 s).

- **Alternative rejected:** a shorter step-away distance for static hazards. Every reef's bands would move, and a bot at a field's edge would wade in on a misstep.

### D12. Tests start on the standard reef

Run seed 1 draws the hole at island 4, and suites pick their reefs by run seed and read the standard reef's text, cave and shape (`test_reef_growth` lands on island 4 and compares its hash). As `los-gemelos` did for the crescent, the GUT pre-run hook pins `reef_traps` to its standard when each script starts and after each test ends. The hole's tests pin the hole; the draw test and the co-op test unpin the reef alone with the new `ChainVariants.unpin(chain_id)`, so the sandbar stays the crescent.

- **Alternative rejected:** re-pinning each suite that lands on a reef. Every later suite would have to know about the hole, and one that did not would pass or fail by its run seed's draw.

### D13. Bands

In a frozen copy: `--heading=main` with `--variant=reef_traps:hoyo` (the hole on every reef stop, islands 3 to 5, the harsh case) against `--variant=reef_traps:` (the standard reef on every stop), the same seeds both ways: careful solo 1–40, veteran (`--meta=0`) solo 1–40, careful four 1–20, novice 1–20. The bot never dives, so the hole is measured without its prize. Tune the hole only if a lane leaves its band (careful 35–55%, veteran at most 65%, novice at most 15%, four 35–55%) because of the hole.

**Bands (measured).** Frozen copy of the branch at the tests' commit (bf5990b0) with the fire fix and the run bot's D11 fix in both arms, `run_bot_table`, paired by seed, the blue hole (H) against the standard reef (S):

| Lane | Blue hole | Standard reef | Sign test |
|---|---|---|---|
| careful (`attentive --sight=11`), 1 player | 26/40 (65%) | 23/40 (58%) | p 0.51 |
| veteran (`--meta=0`) | 22/40 (55%) | 23/40 (58%) | p 1.00 |
| careful, 4 players | 9/20 (45%) | 10/20 (50%) | p 1.00 |
| novice | 0/20 | 0/20 | |

No run in any lane ended to a lionfish: the bot swims round the ones it sees. Runs that ended on a reef, hole against standard: careful 6 and 4, veteran 8 and 7, four players 7 and 5, novice 14 and 14, nearly all of thirst. With no cave to wait at, the bot leaves a hole sooner (careful: 462 s on the reefs of a run against 554 s). The careful lane runs over 55% on both arms: 23 of 40 is the standard reef's own number on this heading with the fixed bot, and the hole's three more wins are inside the noise of 40 runs. The hole moves no lane, so nothing was tuned.

## Risks / Trade-offs

- [A narrow spine has no land 7 cells from the sea] → the attempt is drawn again. The probe (20 seeds at each reef index, the hole pinned against the standard): attempts an island and time, standard / hole, island 3 1.30 (438 ms) / 1.05 (448 ms), island 4 1.30 (689 ms) / 1.35 (694 ms), island 5 2.95 (4.5 s) / 3.85 (5.3 s), island 6 2.57 (3.1 s) / 4.55 (3.45 s); no fallback on either. The worker thread draws the next island during the crossing, so the extra attempts on the biggest reefs cost no frame.
- [The motor fitting changes standard reefs where lo-pesao rolls a motor] → it only helps a party that carries it to the raft and spends 2 rope; the paired bands run on one build.
- [The run bot never dives] → the bands measure the harder case; the prize is a one-crossing cut, so the gap is bounded.
- [A client's dive is judged on the host's simulation] → the host owns movement; the net test drives a client's dive and checks the count on both peers.
- [Lionfish within reach of the rim touch a player on land?] → `touching` reads distance only: a lionfish on the ring is 1 cell (16 px) from a rim cell's middle, past its 0.55-tile reach (8.8 px), so a player standing on the rim is safe unless they step to the water's very edge beside one.
- [Shut-in deep water is new] → before it, every generated island's water reached the grid's edge through water or mangrove roots, so the offshore spawns and the carriers' sightings could take any water cell. D10 keeps both to the open sea; on an island with no shut-in water the lists of cells are the same, and on the two hand-drawn islands with some (the coast cay's lagoon, the sandbar's pools) the probe in D10 found nothing moved.

## Migration Plan

Data and code ship together. Saved runs are not kept between sessions, so nothing migrates. The standard reef's hash is unchanged (D2's extra is 0 for it), and the posts row is last.

## Open Questions

None.
