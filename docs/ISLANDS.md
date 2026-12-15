# 90 Millas — Islands and Resource Places

Islands are generated from **chain templates**. A run is 6–8 islands: island 1 is always the sandbar; island 2 is always a coast-chain island; from island 3 the route branches between chains; the last island is always the final approach. Branching (`los-rumbos`, 2026-12-13): each stop of the journey (`journey.tres`) is a pool of chains; the run seed deals what a stop offers, and at a fork the party sets its heading at the arrow post beside the raft site (any player, last turn stands, held once a crossing leaves). Every path is 6 islands at the same miles and ramp stages; the shipped graph, as the chains land: island 3 from reef, mangrove and rocky key; island 4 from reef, rocky key, lighthouse and mangrove; island 5 from storm key and shipwreck reef; island 6 the final approach. A chain two stops hold is offered at one of them in a run at most (`el-reparto`, 2026-12-15): the run seed deals the stops in order, and a stop leaves out every chain an earlier stop offered, the reef (the main line) excepted, so no run meets the mangrove or the rocky key twice and the deal still reads only the seed and the index. Each island rolls 2–3 escape routes and 3–6 points of interest (POIs) from its chain's table. The one exception is the secret cay, an off-graph detour that never counts as one of the 6–8 islands and has only the routes its layout lists (see "Secret: El cayo sin norte").

Generation: `IslandGenerator` builds a landmass from seeded integer steps (height bumps along a spine, integer smoothing, a sea level picked by rank; no floating-point noise, so every peer builds the same island from the run seed) on the chain template's grid (the reef cay: 128×96), places biome bands (deep water → shallows → beach → dunes/mangrove/rock → interior), then places POIs with a rule set (min distance, shoreline access, no two of the same kind). Escape routes are POIs with a flag. See `openspec/specs/island-generation/spec.md`.

---

## Chains and distance

| Distance | Chains available | Threat level |
| --- | --- | --- |
| Islands 1–2 (coast) | Sandbar, Coast cay | Guardacostas at full strength, reef sharks |
| Islands 3–5 (mid) | Mangrove, Reef, Rocky key, Lighthouse | Crocodiles, barracuda, tiger shark, fewer patrols (a 30% chance per island, rolled from the run seed; then as many boats as a coast island) |
| Islands 6–7 (far) | Storm key, Shipwreck reef, Bahamas family | Hurricane, open water, no patrols |
| Island 8 (final) | Final approach | The Florida Straits |

---

## Chain templates

### 1. Sandbar cay (*el banco de arena*)

**Lore.** The first cay out of Cuba is barely an island: a crescent of sand with a dozen palms and a single ruined fisherman's hut. Every balsero who ever left washed up here or on one like it. The sand is full of flip-flops.

**Biome.** 70% beach, 20% dune with sea grapes, a few palms. No shade at noon except the hut. No fresh water except rain and coconuts.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Ruined hut | Tarp, 2 driftwood planks, a rusted knife, 2 rope, the first bottle note | Only shade; a workbench. The 2 rope are never refreshed |
| Palm grove (6 palms) | Coconuts, 7 for one player (`tuning-pass-1`, 2026-12-10; it was 10); climbing costs energy, throwing costs a coconut | Gulls nest in two of them |
| Flotsam line | Inner tubes ×2, plastic jugs ×3, rope ×1, random shiny item | Refreshes after a squall. With the hut the island holds 3 rope, the raft's 3 |
| Tide pools | Crabs at night, one man o' war, sea urchins (bleeding if stepped on) | Low tide only |
| La señora's camp | The woman who never left; water for stories | 50% chance |
| Raft for sale (*se vende balsa*) | A half-finished inner-tube raft with a hand-painted SE VENDE sign: 2 inner tubes, 3 driftwood, rope (50%), a note | 20% on either variant; the builder changed his mind. Salvage that speeds up the raft without replacing it |
| Scattered landing | Each player starts 20–30 tiles from the next in join order, spread along the arc | Co-op: find each other first |

**Escape routes.** Raft (always), binoculars-and-swim (the next island is visible on clear days), signal the fishing boat (Ramón, 30%: a rolled row of the sandbar's own, `la-esperanza`; his lamp shows off the beach in the boat's two hours).

**Threats.** Patrol every 3 minutes, gulls, crabs, the sun, and one reef shark offshore (deep and shallow water at least 2 tiles from shore; it circles swimmers and strikes only a bleeding swimmer or one below 20 energy; `creatures-ai`, owner-confirmed 2026-11-08; a spawn chance of 0 in `reef_shark.tres` turns it off).

---

### 2. Coast cay (*el cayo de la costa*)

**Lore.** Close enough to Cuba that on clear nights you see the glow of Havana. Close enough that the patrol passes twice an hour. A concrete observation post from the 1980s rots on the point, slogans still painted on it. On about one run in four the point holds a fishing village instead (`el-caserio`, "Chain variants" below).

**Biome.** Beach, dunes, a rocky point, a small lagoon.

**Size.** Base variant, handmade (`coast_cay.tres`, owner-confirmed 2026-11-08): 88×64 cells, 1,018 land cells (18.1%) in a C round shallow flats (reshaped by `coast-cay-reshape`, 2026-11-22): a north band whose bay shore bends north in a bight, a west arm and a north coast that step in and out every few cells, and a rocky point that narrows to its tip south of the observation post. Scrub grows in 7 clumps on the dune, driftwood lies in small groups. A long axis of 60 tiles (about 15 s) and a 42-cell brackish lagoon in the north-west corner. Four landing cells within 3 tiles of each other on the south-west beach. Walks from the first landing cell: workbench 2 s, raft site 3 s, flotsam 3–4 s, lagoon 7 s, aloe 8–9 s, rope cache 12 s, observation post 14 s. The lagoon never runs dry (thirst +10, then −5 after 30 s). Counts are fixed: nails ×4, mirror ×1, aloe ×4, rope ×4, lighter ×1, tubes ×2, jugs ×2, driftwood 8, dry grass ×2, 5 palms with 10 coconuts; one workbench (`coast-cay-bench`, 2026-11-14), no noni yet.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Observation post | Nails, a mirror (signal), a dead radio, wall slogans | Best hiding spot from searchlights |
| The lagoon | Fresh-ish water (brackish: thirst +10, then −5), fish | Crocodile 20% on mid chains only |
| Dune with aloe | Aloe ×4, noni tree | |
| Rope cache | A buried bag: rope ×4, a lighter | Marked by a crossed-stick sign, Navigation ≥1 to notice |
| Flat rock | A workbench, where fire and rain-catcher sites are placed; dry grass ×2 on the dune just north of it | On the bay side of the west arm, 2 s from the landing, out of the patrol's searchlight, and far enough from the sea that a night fire beside it is not seen (`coast-cay-bench`). With the cache's lighter and the beach's driftwood, the cay holds a whole fire |
| Ramón's cove | Ramón and *La Esperanza II* | 40% |
| Other balseros' camp | 2–3 NPCs competing for the palms | 50% |
| Raft for sale | As on the sandbar: 2 tubes, 3 driftwood, rope (50%), a note | Bunker 25%, village 30% |
| Fishermen's houses (village variant) | Grapefruit ×1–3 (respawns daily), bicycle tubes ×1–2, 2 drums (guaranteed), a botija (30%); in one house, a finished raft that does not fit the door (set piece) | Wall slogans on the walls, each with a reply written below |
| Village dock (village variant) | A fuel jug (guaranteed) | |
| The almendrón (village variant) | A rusted 1950s car behind the houses, drive shaft in place: pliers, a propeller, 6 nails, 2 drums, 2 rope, shade under the chassis | Rolled route, weight 0.6; "Detrás de las casas hay un almendrón. Flotar, no flota... todavía." |

**Escape routes.** Raft, Ramón's boat (quest), tarp sail (trade wind days), Gulf Stream (needs charts, rare this early). On the village variant, also the almendrón (rolled, never guaranteed; the raft stays guaranteed).

**Threats.** Patrols at full strength (searchlight every night), reef sharks, the cutter on the crossing out.

---

### 3. Mangrove cay (*el cayo de mangle*)

**Lore.** A maze of red mangrove roots and black water. Tourist excursions from Varadero used to come here for "eco" tours until one boat sank. Its wreck is still here, with its menu board.

**Biome.** 60% mangrove (slow movement, hidden from searchlights standing or crouching, no sun), channels (swim or wade), a sand spit, one dry hammock with hardwood.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Tourist boat wreck | Tarp ×2, life vests ×2, a cooler (sealed storage), rum | Las jineteras and El turista are here |
| The repairable boat | A fishing skiff on its side in a channel; needs nails ×6, resin ×2, oars or fuel | Guarded by the old crocodile's nest |
| Mangrove oysters | Food, 10 per cluster, no cooking needed | Cuts hands (bleeding) without gloves/cloth |
| Hardwood hammock | Mast-quality wood ×2, dry grass | Only dry campsite; mosquitoes at dusk |
| Crab mounds | Land crabs by the hundred at night | Food farm if you have fire |
| El Chino's hideout | El Chino, hiding from a patrol | 60% |
| Camp ruin | *El diario del Período Especial*; 40% *El sobre de tres generaciones* (the envelope) | |
| Rental shack (maze variant) | A wrecked excursion hut by the tourist wreck: 1–2 surfboards, a tarp, hardwood and 2 rope, all guaranteed; shade and a workbench | Rolled board route, weight 0.4; the tourist wreck can also hold a board (30%) |

**Escape routes.** Repair the boat (boss), raft (hardwood makes it stronger), follow the dolphins (dawn, from the sand spit). On the maze variant, also the board (trade wind; rolled, never guaranteed).

**Threats.** Crocodiles, mosquito clouds, the old crocodile (boss), patrols only at the spit.

**Built as (`el-manglar`, 2026-12-13).** Chain `mangrove_maze` (family mangrove, mid band, the maze variant), offered on island 3 beside the reef: the seed deals which comes first (about half the runs each), and the party turns the arrow post on the coast cay to pick; the second act is now "Los cayos". A round generated key (104×84 grid, 1,900–2,400 land cells, its far end 18–40 s from the landing at root speed), the same at any index: a west beach with a sand spit, red mangrove on every other coast and through the inside, two or three wading channels winding in to the ponds, and one hardwood hammock of 30–45 cells on its highest ground. The roots are walked at half speed in every posture (the same energy a second, so twice the energy a tile), hide a player in any posture, shade from the sun but not from the rain, and take no building; the hammock is dry ground at full speed and the one inland campsite (the fire, the still and the rain catcher stand there). Its five POIs: the sunk tour boat with its menu board (2 tarps, 2 life vests, rum, 2 inner tubes, 2 rope), the hardwood hammock (2 hardwood, 2 dry grass, a rope), the crab mounds (2 raw crabs a night), the oyster roots (4 oysters) and the spit's palms; the rental shack when the board rolls. With the driftwood on the beach and in the roots a lone player has a whole raft. The skiff (`esquife`) is always offered: bail it, nail on 6 planks, caulk it with 2 resin and give it an oar or a fuel drum (the key lays the parts); everyone within 6 tiles boards a boat of 160. Threats: land crabs on the beach at night; the mid-band patrol (30% a run) can see the party only on the beach, the spit, the hammock or the water; no sea creature comes into the channels. Not yet: the crocodiles, the old crocodile and its nest by the skiff (the croc-boss thread), the mosquitoes, El Chino's hideout, the camp ruin's texts, the cooler and the river-mouth variant. Since `el-reparto` (2026-12-15) the mangrove may also be offered at island 4 when island 3 did not offer it (about one run in ten, at the ramp's stage 2); no run is offered it twice, and Ramón stands on it only as island 3.

---

### 4. Reef cay (*el cayo del arrecife*)

**Lore.** A limestone island ringed by a reef that drops to deep blue. Lobster traps everywhere, half of them Ramón's. The reef is beautiful and will cut you to pieces.

**Biome.** Rocky shore, a beach on the lee side, reef flats at low tide, deep water 3 tiles out.

**Size.** Since `reef-growth` (2026-12-10) the reef grows along the journey from `island_growth.tres`, read by ramp stage: island 3 is 96×72 with 1,100–1,450 land cells and 4–5 zones, island 4 128×96 with 2,000–2,600 and 4–5, island 5 128×112 with 2,700–3,300 and 5–6, island 6 128×128 with 3,400–4,100 and 5–6; the collect-everything tour with harvest holds is about 120, 150, 173 and 196 s (medians). Every reef keeps the traps, the flotsam line, the grove and the empty raft; the cave is on every reef from island 5 and on a few earlier ones. The numbers after this sentence describe the template itself (the reef before the ramp, close to island 4). Generated (`reef_traps.tres`, `island-generator`, made bigger and split into zones by `island-zones`, 2026-12-08; measured over run seeds 1–20 at islands 3 and 6, attempts over run seeds 1–200): 128×96 cells, 2,036–2,580 land cells (16–22%, median 2,271) in one long rocky island bent like a horseshoe round a bay, with a beach on its west-facing coast, every land cell within 16 tiles of water. Four landing cells on that beach. Six zones, their anchors at least 16 tiles apart; walks from the first landing cell: raft site 5.3–5.6 s (band 3–8), flotsam line 4–14 s (band 4–15), palm grove 9–29 s (8–30), lobster traps 13–33 s (12–45), limestone cave 16–28 s (15–40), the empty raft 21–33 s (20–45), the sea grape thicket 11–31 s (10–40), the far end 25.5–35 s (25–45). Counts: trap rope ×6 and lobster ×2 (in the shallows beside rock), tubes ×2, jugs 2–3, flotsam rope ×2, driftwood 8 in three places (3 on the beach, 2 on the rock shore at least 30 tiles apart, 3 at the empty raft, which also holds 1 rope), one 2-cup seep in the cave refilled each dawn, a grove of 3 palms with 5 coconuts on every reef, and on 92 of 200 reefs a thicket with 4 sea grapes. Since `agua-dulce` (2026-12-12) every reef also lays a nailon (the solar still's plastic sheet) on walkable land within 6 tiles of the landing, one more per extra player, after everything else and with its own dice, so nothing else moves. Per-head and ramp scaling are `la-travesia`'s (driftwood 8/10/12/14, rope 9/10/11/12 for 1–4 players). Under a raft's driftwood and rope lie within 10 s of the landing; a mend's (1 driftwood, 1 rope) was a 19 s and a 14 s round on run seed 1's first and last reef. Collecting everything and walking back to the raft site is 64–104 s of walking (median 86; it was 46 s); with the harvest holds of `tuning-pass-1` (a lobster 5 s, trap rope 3 s, the empty raft's planks 3 s and rope 4 s, the far rocks' driftwood 3 s, a bunch of grapes 1.5 s, a climb 2 s a coconut) the first reef's tour is 131–164 s, median 150. No workbench. Mean 1.7 attempts per island (most 6), about 0.2 s each, 0.3 s per island.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Lobster traps (6) | Lobster (food 35) in two of them, rope ×1 each, a moray in two of them (later) | Ramón's quest |
| Reef flats | Fish (spear), sea urchins, man o' war, conch (food + shell horn) | Low tide only; rip current on the north side |
| The ghost net (*la red fantasma*) | Vieja the turtle, tangled | 70% (since `el-nido`, 2026-12-12: the reef's `turtle` route row's `chance`; without the net the turtle is not offered and the slot goes to another route). Since `la-red-fantasma` (2026-12-12) the net is a set piece the generator lays on the rock shore beside the shallows, 12–36 s from the landing on island 3 up to 14–60 s on island 6, and Vieja waits on the water beside it. No loot |
| The haul-out (*el varadero*) | The stranded launch of `wreck_repair`, and Papo beside it | Comes with the wreck route when it is rolled. Since `el-varadero` (2026-12-12) a set piece the generator lays on the beach sand beside the shallows, 6–36 s from the landing on island 3 up to 6–60 s on island 6, with the launch on the water beside it; where it fits nowhere the launch lies by the raft site as before. No loot (the route's finds lay the nails, resin and drum) |
| Limestone cave | Shade, fresh water seep (2 rain cups, refilled each dawn), bats | Only shade; echoes carry (noise ×2) |
| Low-tide chamber (`mareas`) | Beside the cave, 2 to 4 tiles from its shade: a cache of rarer finds in a crevice (4 s to search, once) | Dry only at low tide; deep water at high tide; staying past the turn costs energy, morale and maybe the item in hand |
| Palm grove (every reef since `island-zones`) | 3 palms, 5 coconuts | The reef's only coconuts, 9–29 s from the landing |
| Sea grape thicket (*el uvero*, about half the reefs) | 4 sea grapes (hunger +5 each) | In the scrub at least 5 tiles from water |
| Blue hole (*el hoyo azul*; only on the blue-hole variant, since `el-hoyo-azul`, 2026-12-15) | A sunk outboard motor at the bottom, raised onto the rim after 3 counted dives (3 s each on the deep water by the middle, anyone's) | The island has no cave; 5–7 lionfish hang on the ring; no sharks, since the hole joins no sea |
| Dayana's camp | Dayana with the broken ankle | 60% |
| Empty raft (*balsa vacía*, *balsa marcada*) | One washed-up raft: a tube (70%), rope, a plastic jug (50%). Marked: a spray-painted tube, no morale change. Unmarked: morale −5 to players nearby, once per run | 20% each on every reef, rock, lighthouse, storm and yacht variant; never on the freighter (its raft is Ramón's son's). No jokes. On `reef_traps` a plain one (*la balsa vacía*, `balsa_vacia.tres`) is on every reef since `island-zones`, on the far rock shore with 3 driftwood and 1 rope; the tube, the jug, the mark and the morale change wait for their own change |

**Escape routes.** Turtle (quest), binoculars-and-swim (the next island is always visible from the cave roof), raft.

**Threats.** Reef sharks ×3, barracuda, morays, the tiger shark on the shipwreck variant.

---

### 5. Rocky key (*el cayo de piedra*)

**Lore.** A black volcanic-looking rock (it is really ironshore limestone) with ten thousand birds and one hermit with a radio. The guano is ankle-deep. Nothing grows.

**Biome.** Rock, cliffs, a shingle beach, nests everywhere.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Bird colony | Eggs ×40, feathers, gull swarms | Loudest place in the game |
| The radio cave | El loco de la radio; radio fragments; a car battery | Sells "news"; charger for Yunior's phone (50%) |
| Cliff top | Binoculars (always, hidden in a cairn) | Only place binoculars are guaranteed |
| Rain cisterns | Three natural rock bowls; full after rain (10 cups) | The only water |
| Shingle beach | Driftwood ×10 (storms pile it here) | Best raft-building site |

**Escape routes.** Binoculars-and-swim (always), raft, signal boat (the cliff fire is visible for miles; also to patrols).

**Threats.** Gulls, fire ants, falling (cliff edges), no shade.

**Built as (`la-piedra`, 2026-12-13).** Chain `rock_colony` (family rock, mid band, the colony variant), dealt at island 4 with the reef and the lighthouse: the run seed offers two of the three (each about two runs in three), and the party turns the arrow post on island 3 to pick. A generated rock (72×96 grid, its spine running north and south, 1,300–1,700 land cells, the far end 8–24 s from the landing), the same at any index: bare rock, a band of cliff tops two cells deep along the windward (east) coast that drops straight into deep water, and a stony beach on the lee (beach for every rule, drawn as shingle; rock, shingle and cliff meet without a sand seam). The cliff tops are walked like rock; a step off them into the water is a fall: 10 health, the cause "la caída", one line on the notice row and a splash, decided by the host and told to every peer. Its five POIs: the bird colony on the cliffs (6 eggs, back each dawn; 3–4 gull colonies roost round it), the radio cave (the island's only shade and roof, 3×3; a rope and a cloth; El Loco stands there and reads out Radio Bemba as news), the cairn on the cliffs (the binoculars beside it, the only ones on the island; climbed for 5 energy it finds the routes and names the next cay), the rain pools (three stacks of 3 rain cups, full again after every squall, a pool drunk in part too) and the reef's flotsam on the beach. With the driftwood (6 on the beach, 2 on the rock) a lone player has a whole raft. Iguanas (`la-iguana`, 2026-12-14): 2–3 stand on the rock, at least 6 tiles walked from the landing, the quarry's rock too; one caught from behind at noon is a raw iguana. Routes: the raft and the binoculars swim always, the fishing boat rolled. One rocky key in three is the quarry (`la-cantera`, see Chain variants). Not yet: the fire ants (the backlog thread), Yunior's phone charger and the car battery (the companions thread), radio fragments, feathers and the cliff fire seen by patrols. Since `el-reparto` (2026-12-15) the rocky key is also a guest at island 3, at a quarter weight (about three runs in ten), and island 4 then leaves it out (it is offered there on about half the runs); as island 3 Ramón stands beside its flotsam line with his traps' favour.

---

### 6. Lighthouse key (*el cayo del faro*)

**Lore.** A Spanish-era lighthouse, 1859, dark since 1991. La Vieja Caridad lives in the keeper's house with her charts, her kerosene lamp and her list. Everyone who passes scratches a name on the wall. Some names are crossed out in a different hand.

**Biome.** A proper small island: beach, scrub, a well, the lighthouse and house, a dock.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Keeper's house | Caridad, charts (quest), compass, *La lista*; 40% *El sobre de tres generaciones* | Safe at night: patrols leave her alone |
| The well | Fresh water, unlimited, slow (1 cup / 20 s) | The only unlimited water in the game |
| Lighthouse top | Spot every island in the chain; lamp (needs kerosene) | Navigation lesson here |
| The dock | A rowboat with no oars | Papo can make oars from hardwood |
| Old garden | Noni, aloe, a mango tree (food 20, thirst 10), grapefruit | Gulls |

**Escape routes.** Rowboat (needs oars), Gulf Stream (charts + compass from Caridad), raft.

**Threats.** Few. This is the breath before the far chains. One patrol passes at dawn and does not stop.

**Built as (`el-faro`, 2026-12-13).** Chain `lighthouse_caridad` (family lighthouse, mid band), offered on island 4 beside the reef: the seed deals which comes first (half the runs each), and the party turns the arrow post on island 3 to pick. A compact generated oval (88×68 grid, 1,250–1,600 land cells, its far end 8–24 s from the landing) with a rock shore, a west beach and scrub inside, the same at any index. Its five POIs stand at their cells (`PoiData.stands`, a `poi` line in the island text, so other threads can find them: `poi_cells[&"keepers_house"]` is the house): the keeper's house over a 3×3 shaded porch (the island's shelter, with a coil of rope), the tower on the rock shore (a 3 s climb for 5 energy finds every route of the island and names every island left ahead on the notice row; the libreta's route keeps them, listed under each fork's miles: `la-ruta-marcada`, 2026-12-14), the well (a 1 s hold draws one well cup, 30 thirst; the bucket is up again 20 s later; never thinned), the dock beside the shallows (2 driftwood, 2 rope, 2 inner tubes; the keeper's rowboat is tied there with no oars) and the old garden (a mango tree whose 2 mangoes grow back each dawn, 2 sea grapes, an aloe; the noni waits for the identify game). Beach and rock-shore driftwood and scrub grass make up a whole raft for a lone player. Threats: land crabs on the beach at night; the patrol never comes. Routes: the raft and the rowboat, then one or two of the Gulf Stream, the fishing boat, the dolphins and the sail. The rowboat (`bote_remos`, built by `los-remos`, 2026-12-14) is offered on every lighthouse, standard or dark: the dock is its starter, so it floats on the water beside the dock (a starter the island already stands is that POI, with no second copy and nothing laid again). Bail it with an 8 s hold, then give it two oars, one a hold of 12 s each, a piece of hardwood shaped on the spot or a ready shovel oar; Papo beside it halves both holds (his repair skill), and the key lays 2 hardwood as the route's find. Everyone within 5 tiles boards a boat of 120, slower than the raft (75–90 s), with sharks and squalls at three quarters and nobody thrown off; it is not beached on the next island. Caridad, her lamp, her list and her lesson are built by the endings thread (`la-farera`, `la-leccion`, `el-trato`). Not yet: the gulls, the dawn patrol pass. The dark lighthouse is built as a chain variant (`el-faro-apagado`, see Chain variants).

---

### 7. Storm key (*el cayo de la tormenta*)

**Lore.** The last Bahamian cay before open water. A Cuban family who gave up settled here in 2015 and built a house from wreck wood. They know when the hurricane comes.

**Biome.** Low, long, dune-backed beach, casuarina trees that scream in wind.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| The family house | Los cubanos de Bahamas; a bed (costs a day, restores everything); hurricane warning | They offer you to stay. Forever. |
| Casuarina grove | Mast wood, needles for fire | |
| Wreck field | After the hurricane: everything respawns ×3 | |
| The dune | The only shelter from the hurricane | Dig in with hands or oars |
| Papo's wreck | Papo repairing a boat | 50% |

**Escape routes.** Raft (rebuilt after the storm), tarp sail (the post-hurricane wind is perfect), the family's boat if you helped them tie it down. On the resort variant, also the almendrón (weight 0.8) and the board (weight 1.0), both rolled; the raft stays guaranteed. The resort's generator ("fuel!") holds 2–4 drums, 1–2 fuel jugs and a botija (50%), and since `el-apagon` (2026-12-15) a jug poured into it lights the hotel at night (set piece 8); a rental shack by the pool holds the boards.

**Threats.** The hurricane (boss), then nothing: everything is gone.

**Built as (`el-ciclon`, 2026-12-14).** Chain `storm_family` (family storm, late band), dealt at island 5 with the reef: both are offered on every run, and the party turns the arrow post on island 4 to pick (the tiger stays on the reef). A generated long, low key (64×104 grid, 1,500–1,900 land cells, the far end 10–28 s from the landing), the same at any index: the windward (east) beach 3–4 cells deep with a dune ridge 2–3 deep behind it, never within 4 tiles of the water, a beach rim round the rest of the coast and scrub inside. Its POIs: the family's house (a 3×3 roofed room, the island's shelter; Rosita at the door warns of the storm, calls the party in and talks after it; 2 rain cups and 2 coconuts each dawn), the casuarina grove (2 hardwood, 3 dry grass, back after a squall), the wreck field on the windward beach (3 driftwood, a rope and an inner tube; the caulking recipe, Ramón's son's photo and Yunior's uncle's watch can lie there as they do beside a reef's empty raft), the reef's flotsam on the beach, 6 driftwood on the windward beach and, on half the keys, the sea-grape tree. No palms. Its creatures are the ones every cay's posts stand (a crab nest, gulls, a stray dog) and, its own, 2–3 iguanas on the dune and scrub (`la-iguana`, 2026-12-14), which keep to their ground through the hurricane. The hurricane is the boss, a weather: warned at the landing (a countdown in the weather window, a line from the player, Rosita), it comes in 150 s later for 240 s of dark and rain. Fires go out, stills and rain catchers are taken, the wind pushes anyone out in it a tile a second west and takes 0.5 health a second ("el ciclón"); under a roof or down in a pit nothing does. A pit is dug by hand while it is warned or blowing ("Hueco a mano": an empty hand on beach or dune, 12 s, 10 energy), but the sea climbs three rings over two minutes and fills a pit on the beach, puts out fires and takes what lies there, then falls by the end. An untied raft is smashed (2 driftwood and a rope left, a fresh build site); one tied down ("Amarrar la balsa": 2 rope, 3 s, closed 2 s before the storm) loses 25 integrity, never below 5. The sea is closed until it passes ("La mar 'tá muy picá…"), and a bar shows its time left and whether the sea is rising. Then the trade wind blows for 180 s (it fills a sail), the wreck field lies three times as full and the squall's pick-ups are laid again. Routes: the raft and the sail always, Papo's boat at the slipway half the time. Lightning (`los-rayos`, 2026-12-14): from 30 s before the hurricane comes in until it passes, and in the key's squalls, a strike every 9 to 15 s is marked on the ground for 1.5 s (a ring of crackling sparks) and falls as a bolt with a flash (none with "Reducir destellos") and thunder. It goes to a player standing out in the storm, or to the casuarina grove when the grove stands within 3 tiles of them, and takes 20 health from anyone standing within a tile ("el rayo"); crouched, diving, under the roof or down in a pit, nobody is struck, and with nobody out it strikes the grove or open ground far from everyone. The first bolt that falls within 6 tiles of a player makes them say "¡Ñó, cayó cerquita! Pa'l piso, pa'l piso." once on the key. Not yet: the family's bed and their boat (tie it down, take it), digging with oars (the resort itself is `el-hotel`, its dogs `la-jauria` and its botija `la-botija`, see Chain variants), lightning at sea and the mast as a rod.

---

### 8. Shipwreck reef (*el arrecife del naufragio*)

**Lore.** A 1960s freighter broken on the reef, half above water. Three decades of balseros have camped in its hull. Someone painted *¡Patria y Vida!* on the side; someone else painted over it; someone painted it again.

**Biome.** The wreck (a dungeon: decks, holds, ladders), reef flats, a tiny beach.

**POIs.**
| POI | Resources | Notes |
| --- | --- | --- |
| Captain's cabin | A sealed chest: pick one of three (binoculars, fishing net, solar charger); the others lock | Brogue vault rule |
| Engine room (flooded) | The outboard / oars for the boat (3 dives) | Tiger shark hunts here |
| Galley | Nails ×8, a pot (cooking, water boiling), canned food ×3 (1990s, 20% poison) | |
| The hull camp | Beds, graffiti, *Las cartas de la Yuma*, El ahogado on the beach below | Yunior's uncle's watch |
| Ramón's son's raft | A raft frame with a photo nailed inside | Ramón's quest |

**Escape routes.** Repair the boat with the engine (boss), raft, signal boat (El pescador de Miami, far chains only). On the yacht-graveyard variant, also the board (weight 0.5): one yacht vault is a surfboard and a forced shack holds the tarp, hardwood and rope for the sail. The galley also holds sugar ×1–2.

**Threats.** The tiger shark (boss), morays, the structure itself (falling through rotten decks).

---

### 9. Final approach (*las noventa millas*)

**Lore.** No island. A sandbar at low tide that is gone at high tide, 20 miles from Key West. You can see the glow. You have one tide to build what you need and one night to cross.

**POIs.** The sandbar (driftwood ×6, that's it), whatever you brought.

**Escape route.** Cross. That is the only route.

**The piling (sandbar variant).** Six tiles off the sandbar stands a concrete piling from an old bridge, with a faded official board bolted to it (set piece *El pilote*, 50%). Reading the board gives a bureaucratic ruling on whether a piling counts as land. It is a landmark, not a refuge: the tide still forces departure at 360 s. Tomás or Ramón in the party plays a short exchange about the old dry-feet rule, which ended in 2017.

**The buoy (`la-boya`, 2026-12-14).** About one final island in three is a weather buoy in open water instead of the bar: the same tide, kit and routes on a disc of steel deck ("Chain variants", below).

**The Miami fisherman (`el-canal-68`, 2026-12-15).** Two ways to meet him, each a run flag. The VHF handset (`docs/ITEMS.md`), found in the fishing village's middle house, calls him from a far or final island (the storm key, the shipwreck, the last bar or the buoy) and sets `pescador_radio`; nearer Cuba it hears only static. On the buoy the mast's dark lamp burns a fuel jug poured into it by a player holding the jug in hand (6 s; 75 s a use of the jug, a full jug the whole night; it cannot be put out and the mast's sign keeps the button while it burns); at night it lights the deck (4.5 tiles) and the first moment it burns in the dark the host sets `pescador_farol`: every player reads that a boat far off flashed its lights three times. Either flag puts him on the Strait in the last patrol's place: no last cutter, his boat with no lights alongside where the last stretch starts, a tow over 20 s of the stretch's 30 (the reef line and the end come 20 s sooner) and two lines of his ("¡Tiren el cabo, que los arrimo!"; "Hasta aquí: más cerca me cogen a mí. ¿Cobrarles? Na', mi papá vino en el 94."); the opening's last page names him. The squall, the fins and the Stream are the Strait's own. Measured with the run bot started with the flag (it never calls or lights the lamp itself), the same seeds against none: every run is the same up to the last crossing, a win there ends about 20 s sooner, and 6 of 120 runs lost on the Strait are won (careful 24/40 against 22/40, veteran 25/40 against 22/40, four players 11/20 against 10/20; `el-canal-68` design D11).

**The final passenger.** As the party pushes off the final island, a laughing gull (*galleguito*) lands on one player's head and rides the whole crossing out. It is a creature, not a set piece, so it never competes with the piling for the island's set-piece roll. See `BESTIARY.md`.

**Threats.** The Florida Straits (boss): night, the Gulf Stream pushing east, a squall at the halfway mark, one last patrol (or the Miami fisherman, if you met him), sharks following any blood. The lighthouse beam if Caridad lit it.

**Built as (`las-noventa-millas`, 2026-12-13).** Chain `final_sandbar` (family final, final band), island 6 of every run at mile 70 (island 5 moves to mile 52, so the last leg stays the longest); the journey stays 6 islands and 90 miles and islands 3 to 5 keep their pools. A generated crescent of sand (64×48 grid, 140–200 cells, a ridge two to four cells deep and never more than 4 tiles from water) in a ring of 6–8 tiles of flats, then deep water; the same at any index. No palms, water, shade or creatures. The wrack line lays six driftwood, never refilled. On about half the bars the piling stands in the flats exactly six tiles off the sand, a broken concrete column with its official board, read like any sign (a POI with `PoiData` sign fields, placed `OFFSHORE`). Routes: the raft, the raft under sail and the raft on the Gulf Stream, all guaranteed. The last tide replaces the day's: from the landing the host's clock runs (held by a solo pause, the same for 1 or 4 players); at 180 s the bar's edge goes under, at 270 s all but its ridge, at 360 s the rest; each step is said by the local player, shown in the weather window and on the tide mark, and the norte keeps quiet; a fire on flooded sand goes out and a player on it swims. At 360 s the raft leaves with everyone still on the bar who can board, wherever they are, with nothing checked or spent and its integrity as it stands; with no raft nobody leaves. A party that lands with no raft (a swim, a carrier, a release) finds someone else's raft in the site: 2 inner tubes, 6 ropes and 6 driftwood, up to what its raft needs, so a lone player only puts in the work and four finish it with the bar's own six sticks. Key West glows on the north edge of the screen, faint at dawn and dusk and strong at night. Not yet: the galleguito on the last crossing (`BESTIARY.md`), Tomás's or Ramón's dry-feet exchange at the piling.

---

## Secret: El cayo sin norte (off-graph)

**Secret and off-graph** (change `secret-cay`). Not a chain and not one of the run's 6–8 islands. No chart, binoculars, lighthouse, keepsake, NPC, route discovery, carried map knowledge, HUD marker or AI ever shows or mentions it. The generator never builds, lists or numbers it. Layout: `game/resources/islands/cayo_sin_norte.tres` (`off_graph`, `secret`).

**How you get there.** In 1 run in 3, a *Brújula rota* and a *Mapa sin norte* hide on two different islands from 2 to 5 (never the sandbar or the final approach), one per island, concealed until a player is within 3 tiles, with a short shimmer every 6 s. A piece hides on a land cell (beach, dune or scrub, never shallows), measured from the landing (the layout's solo spawn): between the 50th and 85th percentile of walking distance over the reachable land cells, and 4–10 tiles in a straight line from the nearest feature the tuning lists (a palm, a non-secret pick-up, a tide pool, the workbench or the raft site). On an island too crowded for that, the rule relaxes in a fixed order (a wider band, then no feature limit, then any reachable land cell off the features and spawns), so the piece is always placed. The map's text names the kind of spot where the compass hides. Holding both, the party can choose *Seguir la aguja* on leaving an island from index 3 on (later work: crossing, arrival and the departure choice). Everything in `ITEMS.md` "Secret items".

**Lore.** A sand teardrop no fisherman talks about. Someone got here first and left minutes ago: the embers are still warm, a cigar stub is still smoking, a fresh raft-drag mark runs from the camp to the water, and a cut mooring line hangs from a post. He is coming back on Thursday. Nobody died here and nothing here is a memorial.

**Layout.** 48×27 tiles: about 200 cells of sand and scrub, a ring of reef shallows, deep water around.

| Place | What is there |
| --- | --- |
| South beach | The landing: everyone arrives within 5 tiles of each other |
| Waist | A palm-frond lean-to (the only shade) with the *sombrero de yarey con cinta roja* hanging on it, the warm embers, the smoking cigar stub, a knife, 2 rain cups, 3 palms with 7 coconuts |
| East cove | A raft build site with at least the raft recipe's inputs on the sand (today 6 driftwood, 2 inner tubes, 3 rope) |
| Waterline | The drag mark and the post with the cut mooring line |
| North tip | The chest, on the land (non-shallows) cell farthest by walking from the landing (any one of them on a tie): open it (hold 1 s) and it holds only the note *Llegaste tarde*. A tiny Platino figurine sits on its ledge (DawnLike's character, a courtesy to its author) |

**Escape route.** Only the raft (the cay lists one route instead of rolling 2–3), which one player with an empty inventory can gather, build and launch alone. After the cay the party goes on to the island it was heading for.

**Rules.** No Experiencia point, no Experiencia-level driftwood or coconut, no party-size scaling: the contents are the same for 1–4 players, and no pick-up respawns after a squall or a night. No creatures, patrols or set pieces, even with the patrols-everywhere challenge; the sun, thirst and hunger still work. A captured party never restarts here.

**Threats.** The sun, thirst, and the extra crossing.

---

## Resource rules (for the generator and balance)

| Resource | Base per island | Scales with |
| --- | --- | --- |
| Driftwood | 8 | +4 after squall, ×0.8 per extra player |
| Coconuts | 7 (sandbar; 10 until `tuning-pass-1`), 10 (coast), 0 (rock, storm) | |
| Fresh water | 0 except lighthouse well, rock cisterns, cave seep | Rain gives 2 cups per catcher per squall |
| Crabs | 6 per night per beach | Fire halves them (they flee light) |
| Fish | Infinite with skill; 1 per 30 s base, 1 per 10 s for a Pescador | |
| Rope | 2–4 | Lobster traps +1 each |
| Tubes/jugs | 2–3 on flotsam | Respawn after squall |
| Unknown plants | 3–4 on every journey island (none on the secret cay), on dune and scrub a walk from the landing (the beach when short); one is the manchineel on 50% of islands, the rest by spawn weight | `fruta-roja` (2026-12-13): 3–4 rather than 3–5 because the reefs were just thinned (`el-recorte`); never scaled by party size, they are a gamble, not a ration |
| Keepsake/text | 1 important text + 1–3 bottle notes | |

Off-graph handmade layouts (today only the secret cay) skip this table: they place exactly the pick-ups their layout lists, never scaled by party size or Experiencia, and none respawns after a squall or a night.

## Set pieces (Brogue "machines")

Scripted mini-situations the generator can drop onto any island, max one per island:

- **The floating cooler:** a sealed cooler drifting 6 tiles out, full of food and one beer. Sharks are circling it.
- **The other raft:** a raft of 3 NPC balseros beached and arguing. They need a mechanic; you need their tubes.
- **The patrol dinghy:** a guardacostas dinghy left unattended on the beach while the squad searches. Steal it (escape route, but Rodríguez remembers).
- **The signal fire someone else lit:** a fire on the far point is already drawing a patrol. Put it out or use the distraction.
- **The turtle nest:** eggs in the sand; taking them gives food but Vieja will never follow you.
- **The message in the bottle, returned:** a bottle note that is a reply to one you wrote on an earlier island (AI).

---

# Expansion — chain variants and more set pieces

## Chain variants (9 chains → 18 playable layouts)

Each chain has two variants. The generator picks one per visit; a run rarely sees both. Variants share the chain's POI table and swap the layout rule, the signature POI and the threat mix.

| Chain | Variant A | Variant B |
| --- | --- | --- |
| Sandbar | **Crescent**: one beach, hut on the point, flotsam on the inside curve | **Twin bars**: two bars with a channel between; stingrays in the channel; players may start on different bars |
| Coast cay | **The bunker**: observation post on a point, lagoon behind | **The village**: three abandoned fishermen's houses, a rusted well (brackish), a dock, other balseros always present |
| Mangrove | **The maze**: channels, the tourist wreck, the repairable skiff | **The river mouth**: brackish river with bull sharks, the hardwood hammock upstream, a half-sunk ferry |
| Reef | **The traps**: lobster traps, ghost net, cave | **The blue hole**: a deep hole with the outboard, a lionfish ring, no cave (shade is the problem) |
| Rocky key | **The colony**: birds and cliffs | **The quarry**: an abandoned stone quarry with a flooded pit (fresh water, 20 cups) and scorpions |
| Lighthouse | **Caridad's**: the standard | **The dark lighthouse**: Caridad has died this run; her list, her lamp and a letter remain; Alfredo may be there instead; no well water (pump broken; Papo fixes it) |
| Storm key | **The family**: the Bahamian Cubans | **The abandoned resort**: a half-built hotel from 2008 with a pool (green water, boil it), feral dogs, a generator (fuel!) |
| Shipwreck reef | **The freighter**: the standard dungeon | **The yacht graveyard**: six small wrecks on a flat, each a one-room vault; pick three to dive, the tiger shark circles all |
| Final approach | **The sandbar**: the standard | **The buoy**: no land at all; a weather buoy to cling to for one tide; the Miami fisherman's VHF channel is painted on it |

**Built as (`el-faro-apagado`, 2026-12-14).** A variant is a layer on its chain, not a chain of its own. `ChainData.variants` lists `ChainVariantData` entries: an id, a weight against the chain's own `variant_weight` (1), the island's name and description, the NPCs it leaves out, the POIs whose fittings start broken, and a landing line. After the dressing, `ChainVariants` draws one per visit on its own dice (a weighted raffle in which the standard holds its own weight); run seed 0 always gives the standard. The island keeps its chain id, its ground and its walk bands, so everything that reads the chain still works. Its text gains one `variant <id>` line after `chain` (a standard island's text and hash are unchanged), so every peer reads the same variant with nothing sent. Other threads read `ChainVariants.variant_id(layout)`; tests pin a variant with `ChainVariants.pin(chain, id)` and `unpin_all()`.

The first variant shipped is the lighthouse's **dark lighthouse** (`apagado`, weight 0.35: about one lighthouse key in four, 92 of 400 seeds at island 4). The island is named "El faro a oscuras". Caridad never stands at her house, which still shelters and keeps its coil of rope. The well's rope has rotted: it draws nothing and its prompt says "Falta una soga para el pozo". Tying a new rope to it spends one rope and a 6 s hold (3 s with Papo beside it); from then on it draws as on the standard island. On landing each player says "Esa casa 'tá a oscuras... Aquí no queda nadie." once (on the notice row when they cannot speak). The run bot fixes the well when it carries a rope. Still to come from the endings thread: her list, her lamp, the letter and Alfredo on the dark island.

**Built as (`la-cantera`, 2026-12-14).** A variant may also change what is generated: `ChainVariantData.signature_poi_id` and `poi_walk_s` give it a signature POI and walk band of its own, and the generator builds that island from a copy of the chain that carries them (`ChainVariants.generating`, after the stage's growth and before the shape family, so the family scales its band), still under the chain's id. The rocky key's **quarry** (`cantera`, weight 0.5: about one rocky key in three, 134 of 400 seeds at island 4) is the first. The island is named "La cantera". The old stone quarry stands where the bird colony would (inland on the rock, 6–30 s from the landing), so no eggs are laid and no gull colony roosts on the rock (a colony may still nest on the pebble beach, as on any island from the second on); the radio cave, the cairn, the pools and the flotsam line stay. Its flooded pit is a fitting like the lighthouse well: a 1 s hold draws one rain cup, with no wait between cups; after 20 it is dry for the rest of the stay (drawn dry, "Ya no queda agua"), no squall fills it, the stage does not thin it and the 20 cups are the whole party's. Four to six scorpions (`alacran`, BESTIARY row 33) hide under loose stones on the rock within 5 tiles of the quarry: each is drawn as a stone (the tip of a tail shows at its edge now and then) and stings whoever steps on it, for 15 health and 30 energy, sandals or not; stung or struck, it comes out with its tail up for 15 s. A fist on a stone brings one out and the second breaks it (a static hazard chases nobody, so every blow is a sneak blow); a blade breaks it at once. The album and the libreta count a scorpion only once it is out. On landing each player says "Bloques corta'os... Esto fue una cantera. Por ahí tiene que haber agua." once. 200 seeds at island 4 build the quarry with no fallback (300 attempts). Not built: the table's other variants; the ones that swap the layout rule would each be a second generator rule behind the same chain id.

**Built as (`el-hotel`, 2026-12-14).** A variant may also add POIs and route rows of its own (`ChainVariantData.poi_ids`, `routes`, `route_count`): the generator's copy of the chain places them as well as the chain's, each required like a guaranteed POI, right after the signature (with the house's spacing of 10 tiles), and rolls the variant's rows with the chain's; nothing of the chain is taken away. The building over the island's roofed shelter is chosen by chain and variant first (`shelter_art.tres` key `storm_family:hotel`). The storm key's **abandoned resort** (`hotel`, weight 0.5: about one storm key in three; at island 5, run seed 2 draws it and seed 1 the family) is "El hotel a medio hacer", a resort started in 2008 and left half-built. The hotel's concrete shell stands where the family's house would (the same ground and walk band): a 3×3 roofed floor under an open upper floor, rebar and a faded "HOTEL" sign, the island's shelter from the hurricane, the wind and lightning, with no bed and no daily cups or coconuts. Rosita and her family are not there, so nobody calls the party in: the weather window's countdown and each player's warning line tell the storm. The old pool (3–24 s from the landing) is a fitting drawn like a well that never runs dry or waits: a 1 s hold scoops a cup of pool water (+25 thirst, but half the time the raw-water sickness, 20 health over 30 s; it never stands up a teammate); on a fire's sticks ("Hervir:", 20 s) it becomes a cup of boiled water (+25, and it stands up a downed teammate like a rain cup). The generator shed holds 2–4 55-gallon drums, 1–2 fuel jugs and, half the time, a botija (`la-botija`, 2026-12-15). Routes: 3–4 (the family's key offers 2–3): the raft and the tarp sail always, Papo's launch at half, and the almendrón (weight 0.8, its beached car) and the board (weight 1.0, the rental shack) rolled; a route whose starter finds no place is dropped (2 routes on 1 island in 200). The car's and the shack's shade are roofs too. On landing each player says "¡Un hotel a medio hacer! Si aguantó tanto ciclón, aguanta otro con nosotros adentro." once. 200 seeds at island 5 build the resort with no fallback (217 attempts). The run bot (all but the novice) boils pool water before drinking it, lighting a fogatica for it when it has to. The apagón set piece is `el-apagon` (set piece 8, 2026-12-15); the dogs are `la-jauria`, below.

**Built as (`la-jauria`, 2026-12-14).** The resort keeps a pack of 3–5 feral dogs (`perro_jibaro`, BESTIARY row 28) posted within 4 tiles of the generator shed, on scrub, dune or beach; their post rule rolls after every other, so no other island's creatures move, and the family's key has none ("the family feeds them"). Each dog's post is its den. By day, at dusk and at dawn they lie there: a player within 5 tiles of a den is growled at, and one within 2.5 tiles is driven off, the dogs biting until the player is 5 tiles out. At night they prowl within 16 tiles of their dens. One that sees a player on their feet within 8 tiles calls up to 4 more within 12, and they circle the player 3.5 tiles out and come in one at a time: a 0.6 s crouch (the tell, and what the libreta note marks), a dart at 8 tiles a second for at most 1.5 s, a 6-health bite ("el perro jíbaro"), then 2–3.5 s before any dog crouches again. A dog bites at most 3 times a night, then keeps to its den till dawn. Of several players they hunt the one with the fewest teammates within 5 tiles. They catch a walker; a runner outpaces them. Water, a lit fire's or a lamp's light and the raft are safe: a player there ends the hunt, and the dogs go home and rest 30 s. A downed, captive or taken player, or a solo player in their last stand, is left alone. Meat is taken instead of a bite: a dart takes one raw fish or piece of meat from the hand, a player within 1.5 tiles can hand one over, and a prowling dog fetches meat lying in its sight (by day within 5 tiles of its den). It eats where it took it for 45 s, and the pack lies round it. A Músico's song calms the dogs within its 8 tiles until 30 s after it ends. A blow on a crouching dog sends it back for 4 s. A dog has 15 health (two knife blows), and the meat it holds falls where it dies. Two dead dogs break the pack: the rest keep to their dens, cowed, for the stay (they still growl and take meat handed to them), and the libreta writes the feat. The hurricane keeps them at their dens. The run bot (all but the novice) keeps clear of the dens and waits a hunt out in the shallows.

**Built as (`el-caserio`, 2026-12-14).** A hand-drawn island may list variants too (`IslandLayoutData.variants` against its own `variant_weight` of 1), drawn per visit on the chains' raffle keyed by the island's id; run seed 0 gives the standard. A hand-drawn variant is a whole second drawing (`ChainVariantData.layout`, kept in `resources/islands/variants/`, outside the catalog): it stands in the island's place under the island's id (with its next island, family and graph flags), is dressed with its parajes as the standard is, and names itself in the island's text (one `variant <id>` line after `base`; a standard island's text and hash are unchanged). Every block of roofed cells gets a building of its own (`Shelter`, `Shelter2`, ...). Tests pin it with `ChainVariants.pin(&"coast_cay", &"caserio")`, or `&""` for the bunker. The coast cay's **fishing village** (`caserio`, weight 0.5: 110 of 400 seeds at island 2, the first at seed 4) is "El caserío": the same coast, landing, lagoon, bench, rope cache, aloe, palms and flotsam, with the observation post gone and three fishermen's houses on the rocky point. Each house is a 3×3 roof with a slogan on its back wall (a reply scrawled under it) and a grapefruit that is back every dawn; house 1 also holds a mirror and a bicycle tube, house 2 a bicycle tube, house 3 two 55-gallon drums and a botija (`la-botija`, 2026-12-15: always, since a drawn island lays what it draws; the village itself comes on about one coast cay in three). A rusted well among the houses draws the lagoon's brackish water (thirst +10, then −5 after 30 s), and a dock of sticks holds a fuel jug. On the point's east shore, behind the houses, lie a stripped almendrón's parts (pliers, the propeller, 6 nails, 2 drums, 2 rope), whether or not the car is offered. Routes: the raft always, Ramón's cove at 0.4 and the almendrón at 0.6 (its car aground off the point; when offered, its finds are laid as on any island, so its care steps are met). Tania is not there: her story is the post's. Two bicycle tubes and a resin make an inner tube at the bench (30 s). The grapefruit (+5, thirst −2) roasts on a fire's sticks into the grapefruit steak (+8, and morale +5 once a day for each eater). On landing each player says "Casas de pescadores y ni un alma. Aquí se fue hasta el perro." once. The run bot needs no rule of its own there. Bands (40 paired seeds against the bunker): careful 22 wins to 19, veteran 18 to 24, four players 8 to 10 of 20, novice 0 of 20; all in band, nothing tuned. Not built: the other balseros (their camp, la cola, the wedding, la balsa en la sala), the flotsam line's bicycle tubes and the old garden's grapefruit.

**Built as (`los-gemelos`, 2026-12-14).** The sandbar's **twin bars** (`gemelos`, weight 0.5: 138 of 400 run seeds, run seed 1 among them, so the co-op check plays them) are drawn whole, `el-caserio`'s way (`resources/islands/variants/sandbar_gemelos.tres`), and named "Los bancos gemelos". The crescent's counts are split over two bars of beach, dune and sea-grape brush (1,720 land cells, five brush patches): the north bar has the ruined hut (shade, bench, tarp, knife, 2 rope, 2 driftwood), the first note, three palms and the solo start by the hut; the south bar has the flotsam line (2 inner tubes, 3 plastic jugs, a rope) on the channel beach, the raft's build site, the three tide pools and three palms; driftwood and dry grass lie on both. Between them runs a channel of shallows 4 to 6 cells wide, open to the sea at both ends. In its east half two beach spits narrow it to a 2-cell ford that the low tide's band uncovers, so twice a day (90–270 s and 450–630 s of the 720 s day) the bars join by a dry walk; a sign on the north spit says so ("Por aquí se cruza seco cuando la marea 'tá baja..."). Four stingrays lie buried in the channel (the layout's `R` glyph, `creature_glyphs`), each at least 2 cells from land and 4 from the ford, two of them across the line between the hut and the flotsam. Co-op starts 1 and 3 are on the north bar and 2 and 4 on the south, 20–30 tiles apart in join order, so a duo starts one on each bar. Routes and parajes are the crescent's. On the first load each player says "Dos bancos y un canal por el medio... Aquí alguien se va a mojar." once. Every GUT test starts on the crescent: the pre-run hook pins it (`ChainVariants.pin(&"sandbar", &"")`) at each script's start and after each test, and a test that wants the twin bars pins them in its `before_each`. Bands (careful party 1, paired against the crescent): careful 19/40 and 19/40, veteran 16/40 and 21/40, four players 9/20 and 10/20, novice 0/20 on the twin bars; all in band, so nothing was tuned, and no twin-bars run died on island 1.

**Hazards in the shallows (`los-gemelos`).** Building the channel showed that no hazard standing in the shallows had ever touched a real player: everyone in the shallows swims, and a swimmer passed over every hazard, so the reef's urchins and stingrays never stung anyone and the crouch could not shuffle (a crouch in the water is a dive). In the shallows the feet now reach the bottom: a swimmer or diver there wades onto a hazard, and a crouch held in the water (a dive, or a swim with crouch still held after the dive ran out) is the stingray's shuffle; only a swimmer in deeper water passes over one. The run bot swims round a hazard it can see in the water (its cell and the ring round it cost four times on its swimming grid). Measured on its own (crescent pinned, the same bot without the fix and with it): careful 19/40 and 19/40, veteran 21/40 and 21/40, every one of the 80 paired runs ending the same way at the same second, since the bot never wades onto a hazard it sees; the fix bites a player who wades onto urchins or a stingray without sandals or a crouch.

**Built as (`la-boya`, 2026-12-14).** A variant may also set the generator's own numbers (`ChainVariantData.generation_overrides`, a field name to a value, set last on the generator's copy of the chain; the content check reports a key that names no field of a chain, one of the chain's own (its id, family, variants or routes) or a value of another type). With them a variant is painted by another painter, at another size, and landed on other ground. The final approach's **buoy** (`boya`, weight 0.5: about one final island in three, 11 of the first 40 seeds) is the first. There is no land at all: a disc of steel deck (`STEEL_DECK`, a terrain appended to the list: dry, walkable, a POI and an NPC stand on it, a fire burns on it, its tiles a steel recolour of the wreck's planks) of 29, 37 or 45 cells within 3 tiles of the grid's middle (the BUOY painter), a skirt of shallows one tile wide, and deep water. The party lands on the deck (`ChainData.landing_terrain`, beach on every other chain) and the raft's site lies tied alongside on the rim (`raft_site_beside_water`), so the raft is worked from the deck and never from the mast's cell. The mast stands in the middle, its sign the fisherman's: «PESCADOR. CANAL 68. SI TE VES BOTA'O, LLAMA», and under it «y el que no tenga radio, que grite duro». Six sticks are caught on the deck, as the bar's six (the kit for a raftless landing counts on them); there is no piling. The last tide is the bar's, at the same times: the swell takes the rim at 180 s, all but the mast's ground at 270 s and the buoy at 360 s, when the raft leaves with everyone. Each step is said in the buoy's own words (the variant's flood lines and hints), and the weather window reads «Marejada en la orilla», «Queda el mástil», «Boya tapada». The island is named "La boya", and each player says "Ni un grano de arena... Una boya en el medio del Estrecho. Agárrense, que esto es lo último antes de Cayo Hueso." once. Measured with the run bot (island 6 pinned, the first 40 seeds, paired): the careful bot won 18 of 40 on the buoy and 20 on the bar, the veteran 23 and 22, four players 8 of 20 on both, the novice none, all in band; the two careful seeds lost only on the buoy still had a raft too loose to go at the last tide, with nothing left to stand on. No tuning.

**Built as (`la-desembocadura`, 2026-12-14).** The mangrove's **river mouth** (`rio`, weight 0.5: 146 of 400 seeds at island 3, run seed 1 among them) is the first generated variant with a painter of its own: its `generation_overrides` set the layout rule to `RIVER_MOUTH`, and everything else is the maze's (size, land, spit, lee beach, hammock, walk bands, routes, guaranteed POIs and pick-ups). The river painter lays the maze's ground, then cuts one river of brackish water from a mouth on the far half of the mangrove coast (the landing beach is on the other side) down the ground's slope to within 6 cells of the hardwood hammock: 4 cells wide for its first 3 steps, then 2 to 4, its line and width drifting as it goes; any land it cuts off from the island's body that touches no sea becomes river, and the ponds take what is left of the water as on the maze. Brackish water is swum, never waded, and the island's text writes it as `(` only where it is painted, so the maze and every other island keep their text and hash. Every place on the island is reached over land and shallows: the river is walked round, at its head or by wading the coast's shallows past its mouth. The eco-tour boat's place is taken by a passenger launch (`lancha_de_pasaje`, on the river's bank, 10–45 s from the landing), run aground stern first on a mud bank with its bow in the brown water, holding 3 life vests, 2 inner tubes, 2 rope, a tarp and 2 driftwood. Two bull sharks (`tiburon_toro`, BESTIARY row 16) lie in the river within 12 tiles of the launch; their posts roll after every other post rule, so no other island's creatures move, and the maze has none. A bull shark keeps to water within 14 tiles of its post that is joined to where it swims, with no shore margin, so it comes right up to the bank. It circles a swimmer in hearing (8 tiles) for 4–7 s, its fin rising through the last second, and then strikes for 30 and bleeding only one who bleeds, is below 20 energy, or is alone (no other player and no living companion within 5 tiles); a swimmer with company is left alone 20 s. Climbing onto the bank before the circle ends is safe. Any noise that reaches it (a guamo's 15 tiles, a blow's 5, a swing's 2) sends it off from everyone for 20 s, a spear hit in its tell for 15 s, and the sleeping bait puts it to sleep. On landing each player says "Huele a fango de río... Este cayo tiene río, y donde hay río hay toro. En esa agua nadie se mete solo." once. The run bot walks round the river and never swims it; circled by a bull shark in the coast's water, every bot but the novice runs for land. Bands (40 paired seeds against the maze, the mangrove taken at island 3): careful 24 wins to 23, veteran 23 to 22, four players 8 to 9 of 20, novice 0 of 20 (a bull shark took one novice); the careful lane is a run over 55% on the maze too, so nothing was tuned.

**Built as (`el-hoyo-azul`, 2026-12-15).** The reef's **blue hole** (`hoyo`, weight 0.5: 122, 131 and 143 of 400 run seeds where the reef stands at island 3, 4 and 5; run seed 1 draws it at island 4, so the co-op check plays it there) is the reef painted by its own steps and then cut. Its `generation_overrides` set the layout rule to `BLUE_HOLE`, the guaranteed POIs to the lobster traps (Ramón, Garrido and Eusebio stand there as on any reef), the flotsam line, the palm grove and the empty raft, the rolled zones to the sea grape alone and the POI count to 5–6, so no stage of the reef's growth builds the limestone cave: no cave shade, no seep and no low-tide chamber ("shade is the problem"). The hole painter lays the reef with 69 more land cells, then cuts a round hole where the land is widest, at least 7 cells from the sea (with less room the attempt is drawn again): a disc of 37 cells of deep water, a ring of brackish water one cell wide round it (the rain lying on top) and limestone rock round that, so the land count is the reef's and the hole touches no other water. Water shut in by land is no one's sea: no shark, barracuda school, patrol boat or carrier spawns or floats in it, on this island or any other. The hole (`hoyo_azul`) is the variant's signature POI, standing on its rim within 60 s of the landing with a sign: «CUIDAO: HOYO AZUL. EL FONDO NO SE VE.», and under it, in another hand, «Ahí abajo 'tá el motor de Chicho. El que lo saque, que lo use... si los peces león lo dejan». The outboard lies at the bottom. A dive (crouch in the water) that spends 3 s on the deep water within 1.5 tiles of the middle counts once, and after three counted dives by anyone (the party's total; a lone player makes all three for 30 energy) the motor comes up onto the rim as `lo-pesao`'s heavy find; each dive is told on the notice row ("Un tirón más al motor de Chicho (1/3).", then "¡Salió el motor! Quedó en el borde del hoyo."). Carried to the raft, it makes the outboard fitting (`raft_fuera_borda`, "Motor en la popa": the outboard and 2 rope, 20 s), which pushes the next crossing only: its plan is cut by 0.35 through the boatman's tow rule (never under 60 s, later beats come sooner, a squall keeps its time), and the motor is spent as the crossing starts. Any outboard counts, so `lo-pesao`'s motor on a standard reef has that use too. Five to seven lionfish (`pez_leon`, BESTIARY row 19) hang on the brackish ring, no two in neighbouring cells; their posts roll after every other post rule, so no other island's creatures move, and the standard reef has none. A lionfish never moves: whoever is in the water within 0.55 tiles of it (swimming, diving or wading, never someone on the bank) takes 15 and drains thirst ×1.5 for 60 s, once a second; a spear kills it in one blow from two tiles, and it leaves a raw fish. On landing each player says "Mira eso: un hoyo azul en el medio del cayo. Ni una cueva pa' coger sombra... y allá abajo brilla algo." once. The run bot needs no rule (it walks round the hole and swims round the lionfish it sees) and never dives, so the bands measure the hole without its prize. Bands (40 paired seeds, the hole on every reef stop against the standard reef): careful 26 wins to 23, veteran 22 to 23, four players 9 to 10 of 20, novice 0 of 20; no run ended to a lionfish. The careful lane runs over 55% on the standard reef too, and the hole moves no lane, so nothing was tuned. Every GUT test starts on the standard reef: the pre-run hook holds it as it holds the crescent, a test that wants the hole pins it in its `before_each`, and a test of the natural draw unpins the reef alone (`ChainVariants.unpin(&"reef_traps")`).

## Set pieces (6 → 17)

| # | Set piece | Where | What happens |
| --- | --- | --- | --- |
| 1 | The floating cooler | Any | A sealed cooler 6 tiles out, sharks circling |
| 2 | The other raft | Any beach | 3 NPC balseros need a mechanic; you need their tubes |
| 3 | The patrol dinghy | Coast | Unattended during a squad search; steal it, Rodríguez remembers |
| 4 | Someone else's signal fire | Any | A fire on the far point already drawing a patrol |
| 5 | The turtle nest | Sandbar, reef | Eggs = food, but Vieja never follows you. Built by `el-nido` (2026-12-12): on 60% of the islands that offer Vieja, in the dry sand nearest her; four eggs, and she refuses everyone for the rest of that island |
| 6 | The reply bottle | Later island | A reply to a note you wrote (AI) |
| 7 | **La cola** | Village cay | Other balseros queuing at the well for a "turn"; cut the line (fight), wait (a phase), or organize it (Maestro: morale +10 all) |
| 8 | **El apagón** | Lighthouse, resort | The generator/lamp dies at the worst moment; fix it in the dark with the crocodile or dogs around. Built by `el-apagon` (2026-12-15) on the resort only (the lighthouse's lamp is Caridad's and stays as it is): the shed's generator starts with a fuel jug poured in whole (6 s, 75 s of running a use: a full jug is one night), stops with a short hold keeping its fuel, burns by day too, and while it runs at night lights the hotel's floor (6.5 tiles; the dogs and the raid's crabs keep 5 off and a player inside is sheltered; a patrol in sight makes them out from 18). On half the stays (its own dice, never at run seed 0) the light goes when a dog of the pack sets out after someone, or at midnight with no hunt: "¡Se fue la luz!". A 10 s fix in the dark (5 s with Papo) runs it again on its fuel, once a stay |
| 9 | **The drone** | Far chains, 10% | A US Coast Guard drone passes; wave (Miami fisherman odds ×2) or hide (nothing). Built by `el-dron` (2026-12-15) on the far and final islands (the storm key, the shipwreck, the last bar and its buoy), on one far stay in ten (its own dice, rolled on every far stay; never at run seed 0): 40 to 100 s after the landing it comes in low over a player out on the island ("¡Un dron de los guardacostas americanos! ¿Lo saludan o se esconden?"), circles them 5 tiles out for 18 s and flies off north, about 40 s in all. A player out in the open (no roof over them, not swimming) within 9 tiles of the point under it holds *Saludar al dron* 1.5 s: it blinks green and dips, and the run flag `pescador_dron` is set, a third way to bring the Miami fisherman to tow the raft on the Strait (he already comes whenever met, so the odds ×2 became one more flag). Hiding, or not waving, changes nothing; it calls no patrol |
| 10 | **The bale** | Any crossing, 5% | A floating bale of something wrapped in plastic. Take it: smugglers come looking (rob or trade). Leave it: nothing |
| 11 | **The radio contest** | Rock cave | El loco's radio picks up a Miami station giving away a prize to "the first balsero who calls"; the VHF is the only way. Built by `el-concurso` (2026-12-15) on the rocky key in both its looks (the bird colony and the quarry), at El Loco's radio cave, on one rocky-key stay in two (its own dice; never at run seed 0), until a run wins it once. The first moment of a night between 21:00 and 01:00 with somebody on the island, the radio catches a Miami station ("¡Premio pa'l primer balsero que llame!") and stays on the air 150 s (five hours of the clock), music and notes rising from the cave mouth. A player carrying the VHF (the fishing village's handset, the only way) holds *Llamar a la emisora* 3 s there: the VHF's one call is spent, the players within 6 tiles gain 15 Ánimo (their names on the air) and the run flag `pescador_concurso` is set, a fourth way to bring the Miami fisherman to tow the raft on the Strait (the prize itself is an orthopedic mattress). With no call, "una señora de Hialeah" wins and the signal goes |
| 12 | **The dominoes night** | Any camp, 2+ players | Dominoes found; a full night of play restores morale to 100 for all, costs the night, crabs eat everything unsealed |
| 13 | **The funeral** | Any island after a companion dies | Their body washes up; bury it (shovel, a phase, morale +15) or leave it (morale −15, gulls) |
| 14 | **The patrol that stops** | Coast | Rodríguez's boat anchors offshore for a full day phase: his crew is swimming. Steal from the boat, or be seen |
| 15 | **The wedding** | Village cay, rare | Two NPC balseros marry on the beach before leaving; attend (morale +30, a day) and they join the ending credits |
| 16 | **La balsa en la sala** | Village cay, 60%, once per run, island 2+ | A finished raft fills a fishermen's house and will not fit the door. Take it apart (3 tubes, 2 rope, 2 driftwood), knock the wall down (everything, but noise 20 tiles and a 40% patrol alert: somebody reports you even on an empty cay) or take it out the window on its edge (everything, quiet, morale +5 to the party; needs a Mecánico or 2 players within 5 tiles). Built by `la-balsa-en-la-sala` (2026-12-15): the first set piece with choices. The village names its cell (`set_piece_cells`: the middle house's door) and the piece stands on 60% of the runs that draw it from island 2 (its own dice; never at run seed 0), once a run (a run flag keeps it closed on a revisit). The house is drawn with the padded raft jammed in its door; a press there opens a panel of three rows. *Desarmarla* lays 3 tubes, 2 rope and 2 driftwood at the door; *Tumbar la pared* lays the raft whole at the raft site (115 of 115 with the rubber padding, anything already deposited there laid back beside it; with a raft already there, its parts at the door instead), a 20-tile noise, and 40% of the time the patrol comes now (the informer's call), the house then drawn with its wall down; *Por la ventana, de canto* lays it whole, quiet, +5 Ánimo to everyone within 5 tiles, and needs a Mecánico or a second player within 5 tiles who can lend a hand |
| 17 | **El pilote** | Final sandbar, 50% | A piling six tiles offshore with an official board; read it (morale +5 on first read) for a ruling on whether a piling is land. Tomás or Ramón in the party adds an exchange |

## Parajes on the handmade islands (built by `los-parajes`, 2026-12-12)

The sandbar and the coast cay are drawn by hand, but every run dresses them from the run seed: 3 or 4 *parajes* (places) go on the ground that is farthest from anything standing, so no two runs start on the same sandbar. The island's own places (the hut, the palms, the flotsam line, the post, the lagoon, the bench, every spawn and pick-up) and the ground within 5 tiles of each never move. Every piece laid stays reachable on foot. A run seed of 0 keeps the island as drawn (tests, dev scenes). Each paraje is a data file in `game/resources/parajes/`.

| Paraje | Where | What it holds | Odds (60 seeds) |
| --- | --- | --- | --- |
| Se vende balsa (raft for sale) | Beach or dune 1–5 tiles from the sea | A half-built raft and a SE VENDE sign; 2 inner tubes, 3 driftwood, rope 50% | Weight 0.3: ~40% of sandbars, ~25% of coast cays |
| El bote varao (the stranded boat) | In a cove bitten 6–12 cells into the shore | A holed boat with its name on the bow; nails ×3, a rag 60%, fishing line 40% | ~80% sandbar, ~60% cay |
| El campamento de los que se fueron (the camp of the ones who left) | 3–8 tiles inland | A tarp lean-to whose shade is a roof to rest under, cold embers, a drag mark to the water, their note; a rag, dry grass ×2, a rain cup 40% | ~80% sandbar, ~70% cay |
| El diente de perro (the dogtooth) | A rock point grown 8–16 cells into the sea | 2–3 tide pools; oysters ×3 on rock beside the water, conch 60%, salt 50% | ~70% sandbar, ~60% cay |
| El monte (the thicket) | 24–40 cells of scrub inland | Cover to hide in; sea grapes ×3, dry grass ×2, wild tobacco 30%, a hutía 70% | ~70% sandbar, ~60% cay |
| La colonia (the rookery) | Coast cay only: a sand point of 8–14 cells | A gull colony that screams at anyone walking by upright; bird eggs ×3 | ~80% cay |

The raft for sale replaces the "20% on either variant" and "Bunker 25%" rows above: it is laid more often on the sandbar because the sandbar rolls from fewer kinds.

### Parajes on the reefs (built by `parajes-del-arrecife`, 2026-12-12)

The generated reefs (islands 3–6) are dressed the same way once the generator has made them: everything the generator stood (landings, raft site, palms, pick-ups, shade, every POI's anchor and centre) and the ground within 5 tiles of it stays, so its walk bands and routes hold. A bigger reef gets more parajes: its land reached on foot over 900 cells, or one more, between 2 and 5 (island 3: 2–3, island 4: 2–4, island 5: 3–5, island 6: 4–5). Empty ground over seeds 1–20: island 3 30% → 14%, island 4 38% → 19%, island 5 38% → 18%, island 6 41% → 23%. Seed 0 keeps the reef as generated.

| Paraje | Where | What it holds |
| --- | --- | --- |
| El campamento de los que se fueron | As on the handmade islands | As on the handmade islands |
| El diente de perro | As on the handmade islands | As on the handmade islands |
| El monte | As on the handmade islands (a reef's scrub) | As on the handmade islands |
| La luz muerta (the dead light), reef only | Rock 1–3 tiles from the water, on a rock patch of 8–14 cells | A dead light tower three tiles tall; its plate «LUZ AUTOMÁTICA. FUERA DE SERVICIO.» with «como to' allá» scratched under it; bird eggs ×2–3 70%, rope 60% |
| El palo de los nombres (the pole of names), reef only | Beach or scrub 2–8 tiles from the water | A driftwood pole in a cairn with the names of the rafts that came through cut into it and their rags tied on; cloth ×2, rope 50% |

The raft for sale stays off the reefs (a reef's 8 driftwood are its raft and its mends), and so does the stranded boat (the wreck route's launch already lies on the reef's shore) and the rookery.

## Density after expansion

18 layouts, 17 set pieces, ~50 POI types, 39 creatures, 113 items, 8 companions. A 7-island run uses roughly a third of the pool.
