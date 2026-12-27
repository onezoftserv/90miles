# island-generation

## Purpose
Procedural islands from chain templates, with biome bands, POIs and escape routes placed by rules. Study: Shattered Pixel Dungeon `levels/builders` and `levels/painters` for the room/painter split; Brogue `Architect.c` for lakes, bridges and machines.

## Requirements

### Requirement: Seeded generation
An island SHALL be generated deterministically from (run seed, island index, chain id). The host generates and sends the seed; clients regenerate locally and verify a hash. Party size, which peers are connected and anything drawn only for looks are never inputs. Regenerating the same reference, as after a capture, gives the same island. With exactly 1 player, offline, the island is the one a host with three clients gets from the same run seed.

#### Scenario: Client verifies the island
- GIVEN the host generated island 3 of chain C from run seed S
- WHEN a client regenerates it from the seed the host sent
- THEN the client's island hash matches the host's

#### Scenario: A solo island is the same every time
- GIVEN a 1-player run, offline, with run seed 1
- WHEN island 3 of `reef_traps` is generated twice offline, and once more by a host with one client and the same run seed
- THEN the three islands have the same rows, the same legend and the same island hash

### Requirement: Landmass
The generator SHALL produce a grid of the chain template's size with a landmass shaped by the template's layout rule from seeded integer steps, never floating-point noise, with its land cell count inside the template's land band, no land inside the template's edge margin, and no land cell farther from water than the template allows. Bands from the shoreline: deep water, shallows (the template's width, 2 tiles on the reef), the shore band (the template's width, 2–4 tiles on the reef: beach, or the template's shore terrain with beach on its lee side), then the chain's interior biome (dune, mangrove, rock, scrub). No grid is larger than 128×128, the size a peer accepts as island text. With exactly 1 player the landmass is the one 4 players get.

#### Scenario: Sandbar
- **GIVEN** chain = sandbar
- **WHEN** an island is generated
- **THEN** land is 10–20% of tiles, its interior is dune with patches of brush, and no tile is more than 6 tiles from water

#### Scenario: The reef cay's landmass
- **GIVEN** a 1-player run, offline
- **WHEN** island 3 of `reef_traps` is generated for each of 200 run seeds
- **THEN** every island is 112×84 with 1,900–2,300 land cells in one 4-connected landmass, no land within 8 cells of the grid's edge, every land cell within 16 tiles of water, every water cell within 2 tiles of land is shallows and every other water cell is deep, the shore band is 2–4 tiles deep with beach on the west-facing coast and rock elsewhere, and rock covers 20–40% of the interior beyond it with scrub on the rest

### Requirement: Biome rules
Mangrove tiles SHALL only touch shallow or brackish water. Rock chains SHALL have cliff edges (they stop nobody: a step off one into the sea is a fall, player-movement "Falling off a cliff"). Lagoons SHALL be enclosed shallow water with one channel.

#### Scenario: Lagoon and mangrove rules
- GIVEN a generated island with a lagoon and mangrove
- WHEN its tiles are checked
- THEN the lagoon is enclosed shallow water with exactly one channel, and no mangrove tile touches water other than shallow or brackish

### Requirement: POI placement
The generator SHALL place the POIs of the chain's table (`docs/ISLANDS.md`), as many as the template's POI count allows, honoring: the minimum distance each POI's data names between its anchor and every other anchor (12 tiles unless the data says otherwise), shoreline access for boats and wrecks, no duplicate kinds. Guaranteed POIs SHALL always be placed. The table is the chain template's: its signature and guaranteed POIs first, in the template's order, then the rolled ones by their chances; a rolled POI that finds no valid spot is skipped, never forced. Each POI's anchor goes on a cell its data allows (placement, anchor terrain, distance from water, shoreline access), reachable from the first landing cell over land and shallows; its pieces (pick-ups, palms, shaded cells, a water source) go on the cells its data names around the anchor, and its centre lies inside the template's walk band for that POI ("POI anchors, pieces and centres"). No data names a cell: where a POI may go is a data change, and a new POI made of existing items is a data file. Set pieces are not drawn here: each stands by its own rule and dice (content-data "A set piece's place filters"), so an island may stand more than one. With exactly 1 player the same POIs are placed, and each can be reached alone.

#### Scenario: Rock island POIs
- **GIVEN** chain = rock
- **WHEN** an island is generated
- **THEN** it has 5 POIs from the rock table, at least 10 tiles apart, no two of the same kind, and the binoculars cairn among them

#### Scenario: The reef cay's zones
- **GIVEN** a 1-player run, offline
- **WHEN** island 3 of `reef_traps` is generated for each of 200 run seeds
- **THEN** every island has the lobster traps, the flotsam line, the palm grove and the empty raft, and at most one of the limestone cave and the sea grape thicket, no two POIs are of the same kind, every pair of POI anchors is at least 16 tiles apart, and no island has a set piece

#### Scenario: The reef cay's POIs
- GIVEN a 1-player run, offline
- WHEN island 3 of `reef_traps` is generated for each of 200 run seeds
- THEN every island has the lobster traps, the flotsam line and the palm grove with its palms, no two POIs are of the same kind, every pair of POI anchors is at least 16 tiles apart, and no island has a set piece

### Requirement: Escape routes
Each island SHALL expose as many escape routes as its data asks for, chosen from the chain's allowed list (2–3 on the reef, the rocky key and the shipwreck, 3–4 on the mangrove, the lighthouse and the storm key, 3 on the last island; a handmade island its own and those it rolls), with at least one always-buildable route (raft) unless the chain says otherwise. An island set up for exactly one living, connected player SHALL also expose at least one reachable route that needs no background skill and no starting item (docs/GAME_DESIGN.md §10), even where the chain overrides the raft rule. Solo otherwise uses the same base numbers as co-op but for thirst (survival-meters "Thirst"). An off-graph handmade layout (the secret cay, secret-cay) exposes only the routes its layout lists; the cay lists only the raft, which one player with an empty inventory can gather, build and launch, so it meets the solo guarantee. (Changes docs/ISLANDS.md "Each island rolls 2–3 escape routes" for off-graph layouts.)

#### Scenario: Raft always offered
- GIVEN a chain that does not override the raft rule
- WHEN an island is generated
- THEN it exposes its chain's number of escape routes from the chain's allowed list, one of them the raft

#### Scenario: Solo island where the chain drops the raft
- GIVEN a 1-player run whose only player is a Músico, and a chain whose allowed list overrides the raft rule
- WHEN island 5 is generated
- THEN at least one of its escape routes needs no background skill and no starting item, and is reachable from the player spawn

#### Scenario: Last survivor gets the same guarantee
- GIVEN a 3-player run in which 2 players died
- WHEN the next island is set up
- THEN it counts 1 living player and exposes at least one escape route that needs no background skill and no starting item

#### Scenario: The cay's one route
- **GIVEN** one offline player with an empty inventory on the secret cay
- **WHEN** its escape routes are listed
- **THEN** the raft is the only route, it needs no background skill and no starting item, and its build site is reachable from the solo spawn

### Requirement: Resource spawns
Resources SHALL spawn per `docs/ISLANDS.md` resource rules, scaled by party size, with respawn hooks for squalls and nights. Party size SHALL be the number of living, connected players when the island is set up (the count coop-networking's difficulty scaling uses), and respawns on that island use the same count. An off-graph handmade layout (the secret cay, secret-cay) instead places exactly the pick-ups its layout lists, never scaled by party size, and none of them respawns after a squall or a night. (Changes docs/ISLANDS.md "Resource rules" for off-graph layouts.)

#### Scenario: Squall respawn
- GIVEN an island whose resources spawned per `docs/ISLANDS.md`
- WHEN a squall passes
- THEN the squall respawn hook runs and resources respawn per those rules, scaled by party size

#### Scenario: Solo island
- GIVEN a 1-player run
- WHEN island 2 is set up
- THEN party size is 1 and resources spawn at the `docs/ISLANDS.md` amounts with no party-size reduction (×1)

#### Scenario: Dead players do not count
- GIVEN a run that started with 4 players, 3 of whom died on island 3
- WHEN island 4 is set up
- THEN party size is 1, the same as a 1-player run

#### Scenario: Nothing respawns on the cay
- **GIVEN** one offline player on the secret cay who has taken every driftwood
- **WHEN** a squall passes and a night ends
- **THEN** no pick-up has respawned

### Requirement: Navigation data
The island's navigation data SHALL come from its terrain, handmade or generated, through the creature navigation grids (creatures-ai "Creature navigation"): an `AStarGrid2D` with costs: beach 1, dune 1.5, mangrove 3, shallows 2 (wade), rock 1, scrub 1, deep water impassable for land AI; and a separate water grid for sea creatures. The generator outputs terrain and placements only, never a second navigation grid. With exactly 1 player the grids are the same.

#### Scenario: Path costs
- GIVEN a generated island
- WHEN its navigation data is read
- THEN the `AStarGrid2D` costs beach 1, dune 1.5, mangrove 3, shallows 2, deep water is impassable for land AI, and a separate water grid exists for sea creatures

#### Scenario: A solo reef's grids
- GIVEN island 3 of `reef_traps` generated for a 1-player run
- WHEN the creature navigation grids are built from its terrain
- THEN rock and scrub cells cost 1 on the land grid, every deep-water cell is solid on it, and the water grid holds only shallow and deep water

### Requirement: Validation
A generated island SHALL be rejected and regenerated if any POI is unreachable from the player spawn by land+shallows, or if no escape route is reachable. The player spawn is the first landing cell. An island is also rejected if its land count or land share leaves the template's band, land lies inside the edge margin, it has more than one landmass, a land cell is farther from water than the template allows, a guaranteed POI is missing, two POI anchors are closer than their minimum distance, a landing cell, the raft build site, a pick-up, a palm or a shaded cell cannot be reached from the first landing cell over land and shallows, the landing is not the template's number of beach cells within its spread, a lone arrival's walk to the raft site, a POI's centre or the farthest land cell leaves the template's band, or its layout reads with problems. Each regeneration is the next attempt with its own derived seeds, so every peer makes the same attempts and accepts the same one. The template caps the attempts (50 for the reef cay) and names how many of the last ones skip rolled POIs (5); if every attempt fails, the island is the chain's fallback island, the first valid attempt from the template's own fallback seed, the same on every peer. No check depends on party size: the island that passes for one player is the island for four. An attempt MAY be rejected as soon as one of these is known to fail (the far-end band is checked before any POI is tried, and an attempt whose placement failed is not written or checked further); every peer still rejects the same attempts and accepts the same one.

#### Scenario: Unreachable POI
- **GIVEN** a generated island where one POI cannot be reached from the player spawn by land and shallows
- **WHEN** validation runs
- **THEN** the island is rejected and regenerated

#### Scenario: A lone arrival reaches everything
- **GIVEN** island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- **WHEN** paths over land and shallows are checked from the first landing cell
- **THEN** every landing cell, the raft build site, every pick-up, every palm and every shaded cell can be reached, and every island was accepted within 50 attempts

#### Scenario: The cap gives the fallback island
- **GIVEN** a 1-player run with run seed 1 and an extra check, added by the test, that rejects every attempt made from run seed 1
- **WHEN** island 3 of `reef_traps` is generated twice
- **THEN** both stop after 50 attempts and give the same island, marked as the fallback, which is the first valid attempt from the template's fallback seed with id `reef_traps_3`, and it passes every check of `reef_traps`

#### Scenario: The last attempts drop rolled POIs
- **GIVEN** a 1-player run, a copy of the `reef_traps` template with the sea grape thicket at chance 1, and an extra check, added by the test, that rejects every attempt before the relaxed ones
- **WHEN** island 3 is generated
- **THEN** the accepted island is one of attempts 46 to 50 and has no thicket

#### Scenario: An island whose far end is too near is rerolled
- **GIVEN** a 1-player run, offline, and an attempt whose farthest land is a shorter walk from its first landing cell than its band allows
- **WHEN** the attempt is checked
- **THEN** it is rejected for its far end, no POI is placed on it, and the next attempt is tried

#### Scenario: The fallback island of the bigger reef
- **GIVEN** the `reef_traps` template, generated for a 1-player run, offline
- **WHEN** its fallback island (run seed 9090, index 0) is generated
- **THEN** it is accepted without a fallback, passes every check of the new bands, and has the recorded hash

### Requirement: Handmade sandbar
The first island of every run SHALL be the handmade sandbar (*el banco de arena*, `docs/ISLANDS.md` §1), read from an island layout data file, not generated: an open crescent of beach, dune and sea-grape brush opening east, in shallows and deep water, larger than the 640×360 view, with 1,650–1,800 land cells (tide pools included), land 10–20% of its cells and no land cell more than 6 tiles from water. From tip to tip along the land it is about 140 tiles, a walk of about 35 s for one player at the walking speed (4 tiles/s). Moving or adding a palm, a pick-up or a spawn point SHALL need only a data change. On about one run in three the sandbar draws its variant, the twin bars ("The twin bars"), in the crescent's place under the same id; the rules of this requirement and of the sandbar's other requirements describe the crescent.

#### Scenario: The sandbar is data
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it is larger than 640×360 px, it has 1,650–1,800 land cells, 10–20% of its cells are land, and no land cell is more than 6 tiles from water

### Requirement: Sandbar contents
The sandbar SHALL hold the ruined hut, a palm grove, the flotsam line and tide pools (always there until a tide exists), spread along the crescent: the hut on the north horn, the palm grove mid-arc (every palm at least 20 tiles from the hut), the tide pools on the south horn, the flotsam line on the inside curve and the raft build site on the beach where the flotsam lands. Every pick-up, palm, tide pool, the workbench and the raft build site SHALL be reachable on foot or wading from every spawn point, so exactly 1 player, offline, can reach and take all of it alone. The island holds 3 rope in all (1 on the flotsam line, 2 in the hut) so a player can build the raft on day 1. Its 6 palms hold 7 coconuts for one player (2, 1, 1, 1, 1, 1 in reading order; it was 10 until tuning-pass-1): enough for the day a run spends there and for a second day on the meters alone, and few enough that a careful lone player ends the first day under 40 thirst. A party gets its share by the per-head rule (14, 21 and 28 for 2, 3 and 4 players).

#### Scenario: The sandbar loads
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it has 6 palms holding 7 coconuts in all (`docs/ISLANDS.md` "Resource rules"), one workbench, the hut's cells are the only shaded cells, and its pick-ups are 1 tarp, 2 driftwood, 1 knife and 2 rope in the hut, 2 inner tubes, 3 plastic jugs and 1 rope on the flotsam line, 6 driftwood on the beach and 3 dry grass on the dune

#### Scenario: Everything is in reach of a lone player
- GIVEN the built sandbar and its solo spawn point
- WHEN paths over land and shallows are checked from that point
- THEN every palm, pick-up, tide pool, the workbench and the raft build site can be reached, and the same holds from every co-op spawn point

#### Scenario: A lone player's walks
- GIVEN one offline player at the solo spawn point, walking at 4 tiles/s
- WHEN the shortest walk over land and shallows is measured
- THEN every palm is 6–11 s away, the raft build site 4.5–8 s and every tide pool 13–17.5 s, and the far horn is 15 s or more

#### Scenario: Two solo days on the sandbar's coconuts
- **GIVEN** a 1-player run on the meters alone, half of each day in the sun and each night by a fire, drinking a coconut whenever thirst is under 15
- **WHEN** two days pass
- **THEN** hunger never reached 0, 1 of the 7 coconuts was left at the second nightfall, and thirst runs out at the end of the second night (a-solas)

### Requirement: Palm climbing
A player SHALL gather a coconut by holding interact on a palm that still has one for the timed-interaction hold (2 s): the host puts 1 coconut in their inventory and takes 5 energy from them. A palm with no coconut left, or a player whose inventory cannot take the coconut, gains nothing and pays nothing. Climbing needs no teammate; exactly 1 player can take all 7 coconuts alone.

#### Scenario: A solo player climbs every palm
- GIVEN one offline player at energy 100 on the sandbar with room for 7 coconuts
- WHEN they climb the 6 palms until none has a coconut left
- THEN they hold 7 coconuts, their energy is 65 and climbing again gives nothing and costs nothing

#### Scenario: Opening the first coconut with the hut's knife
- GIVEN one offline player who climbed a palm and picked up the hut's knife
- WHEN they drink the coconut
- THEN thirst rises 15, hunger 5, energy 10, the coconut is gone and the knife has 39 uses left

### Requirement: Flotsam refresh
When a squall ends on the sandbar the host SHALL put back every flotsam-line pick-up (inner tubes, plastic jugs, rope) and every beach driftwood pick-up that was taken, at its own spot; pick-ups still lying there are not doubled, and hut loot never comes back. A client sees the refreshed pick-ups. With exactly 1 player, offline, the same refresh happens.

#### Scenario: A solo player's flotsam comes back after a squall
- GIVEN one offline player who picked up both inner tubes and one plastic jug, and the hut's knife
- WHEN a squall starts and then ends
- THEN the flotsam line again holds 2 inner tubes, 3 plastic jugs and 1 rope, and the knife is not back in the hut

#### Scenario: No refresh while the squall falls
- GIVEN a taken inner tube
- WHEN a squall starts and has not ended
- THEN the tube is not back

### Requirement: Scattered landing
On the sandbar each player SHALL spawn at a layout spawn point on the sand. In co-op each spawn point in use is 20–30 tiles from the next one in join order (1 to 2, 2 to 3, 3 to 4; `docs/ISLANDS.md` §1, "Scattered landing"), spread along the arc, so the party has to find each other first; the first and the last may be much farther apart. Exactly 1 player, offline, spawns at the solo spawn point near the hut, with no one to look for.

#### Scenario: Four players land apart
- GIVEN a co-op run on the sandbar
- WHEN 2, 3 or 4 players spawn
- THEN each is at least 20 and at most 30 tiles from the next in join order, each on beach or dune

#### Scenario: A solo landing
- GIVEN a solo run
- WHEN the player spawns
- THEN they stand on the solo spawn point, on sand, within 4 tiles of the hut

### Requirement: The run starts on the sandbar
A run started from the game shell (solo, hosted, or a client joining) SHALL start on the handmade sandbar; the camera stays inside the island. The host places the island's pick-ups and refreshes them; a client sees the host's pick-ups appear and vanish and never places or removes one itself. A client's pick-up on the sandbar is applied by the host. With exactly 1 player, offline, the run starts on the sandbar with every pick-up placed and no network port open.

#### Scenario: Solo run on the sandbar
- GIVEN the title screen
- WHEN the one player starts a solo run
- THEN the island is the sandbar, the player is at its solo spawn point, and the hut's 5 pick-ups, the flotsam line's 6 pick-ups and the 6 palms are there

#### Scenario: Hosted run on the sandbar
- GIVEN a host and a client in the lobby
- WHEN the host begins the run
- THEN both are on the sandbar at co-op spawn points 20–30 tiles from the next in join order, and the client sees the same pick-ups as the host

#### Scenario: A client's pick-up is applied by the host
- GIVEN a hosted sandbar run and a client next to an inner tube
- WHEN the client interacts with it
- THEN the host puts the tube in the client's inventory, the client's inventory shows it, and the tube is gone on both peers

### Requirement: Handmade coast cay
The second island of every run SHALL be the handmade coast cay (*el cayo de la costa*, `docs/ISLANDS.md` §2, base variant), read from a layout data file, not generated: beach, dunes, a rocky point and a small brackish lagoon, larger than the 640×360 view, with 1,750–1,900 land cells, lagoon included (16–22% of its cells), and no land cell more than 6 tiles from water. Its long axis is about 90 tiles. The layout names its chain family (coast) and no next island yet. Exactly 1 player changes none of this.

#### Scenario: The coast cay is data
- GIVEN the coast cay layout file
- WHEN the island is built
- THEN it is larger than 640×360 px, it has 1,750–1,900 land cells, lagoon included, 16–22% of its cells are land, no land cell is more than 6 tiles from water, and its chain family is coast

### Requirement: Coast cay landing
The coast cay SHALL have a landing of 4 beach cells, every pair at most 5 tiles apart, read from its layout; players land on them in join order, and the first is also where a lone arrival stands. Moving or adding a point of interest, a pick-up or the landing SHALL need only a data change. Exactly 1 player lands alone on the first cell.

#### Scenario: The landing
- GIVEN the built coast cay
- WHEN its landing cells are read
- THEN there are 4, all beach, every pair at most 5 tiles apart, and the first is where a lone arrival stands

### Requirement: Coast cay contents
The coast cay's standard face (the bunker) SHALL hold the observation post on the rocky point (4 nails, 1 mirror; a dead radio and two wall slogans as signs; the only shade), the lagoon, 4 aloe on a dune, a rope cache on the north dune (4 rope, 1 lighter, a crossed-stick sign), a flotsam line (2 inner tubes, 2 plastic jugs), 8 driftwood, 2 dry grass on the dune beside the workbench, 5 palms with 10 coconuts and the raft build site. This changes the counts in `docs/ISLANDS.md` §2, which listed no dry grass. Flotsam and driftwood return after a squall; the dry grass does not. These are one player's counts; a party gets its share by the per-head rules ("Per-head island contents", "Consumables per extra player"). Under the post's second slogan a scratched note SHALL warn of the coast guard cutter that waits on the crossing out of the coast, and name a rider's two answers to its light: tie down flat on the raft, or paddle out of it, words that hold by day too (la-garita). The line fits the sign note in both languages. The fishing village (`caserio`) keeps all of these but the post and holds its own instead. Exactly 1 player finds the same counts.

#### Scenario: The coast cay loads
- GIVEN the coast cay layout file
- WHEN the island is built
- THEN it has 5 palms holding 10 coconuts, its pick-ups are 4 nails and 1 mirror at the post, 4 aloe on the dune, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood on the beach and 2 dry grass on the dune within 3 tiles of the workbench, it has 4 signs (the radio and two slogans at the post, and the crossed-stick sign), one lagoon drinking spot and one raft build site, and the post's cells are the only shaded cells

#### Scenario: Solo reads the warning at the post
- **GIVEN** one offline player on the coast cay, standing at the post's second slogan
- **WHEN** they press E
- **THEN** the sign note shows the slogan and, under it, the warning naming the guardacostas, tying down and paddling out of the light, within the note's eight lines

### Requirement: Coast cay reach
Every pick-up, palm, sign, the lagoon shore and the raft build site on the coast cay SHALL be reachable on foot or wading from every landing cell, and a lone arrival's walks SHALL fit the bands below, so exactly 1 player, offline, can reach and take all of it and build a raft alone.

#### Scenario: Everything is in reach of a lone arrival
- GIVEN the built coast cay
- WHEN paths over land and shallows are checked from every landing cell
- THEN every palm, pick-up, sign, the lagoon drinking spot and the raft build site can be reached

#### Scenario: A lone arrival's walks
- GIVEN one offline player on the first landing cell, walking at 4 tiles/s
- WHEN the shortest walk over land and shallows is measured
- THEN the raft build site is 0.5–3 s away, the flotsam line 2–7 s, the lagoon drinking spot 4–9 s, the aloe 7–13 s, the rope cache 9–15 s and the observation post 13–19 s

#### Scenario: A solo player builds a raft on the cay
- GIVEN one offline player on the coast cay
- WHEN they take the nails and mirror, 2 inner tubes, 6 driftwood and the 4 rope and build at the raft site
- THEN a raft stands at integrity 100 and nobody else was needed

### Requirement: Drinking from the lagoon
A player SHALL drink from the coast cay's lagoon by holding interact on its shore for the timed-interaction hold (2 s): the host raises their thirst by 10 at once and lowers it by 5 thirty seconds later (`docs/ISLANDS.md` §2, brackish). The effects are the layout's data. The lagoon never runs dry (confirmed by the owner, 2026-11-08). A brackish drink is not a fresh-water cup and never revives. Exactly 1 player, offline, drinks the same way.

#### Scenario: A solo player drinks brackish water
- GIVEN one offline player on the coast cay at thirst 50 with thirst drain stopped
- WHEN they hold interact at the lagoon shore for 2 s
- THEN their thirst is 60 at once and 55 after 30 more seconds, and a fifth drink works as the first did

### Requirement: Flavour signs
A layout MAY list signs: a glyph with a Spanish and an English line. A player who interacts with a sign SHALL see its line in a sign note on their own HUD (inventory-hud "Sign note"), in the game's language; teammates see nothing, and reading changes nothing else, but on a POI's sign whose POI names read effects ("A POI's sign rewards its reading"). A sign's interact prompt reads "[E] Mirar" ("[E] Look" in English), because signs are looked at as much as read. The observation post's dead radio and wall slogans, and the cache's crossed sticks, are signs; their lines satirise the system and daily life and never quote a real person. The post's first slogan is the invented «EL GUSANO SE VA, LA PATRIA SE QUEDA», with a charcoal reply under it about the worm who comes back a year later as a butterfly loaded with presents. Exactly 1 player, offline, reads them the same way.

#### Scenario: A solo player reads the wall
- GIVEN one offline player beside a wall slogan on the coast cay, language Spanish
- WHEN they interact with it
- THEN a sign note shows the slogan's Spanish line and the player's inventory and meters are unchanged

#### Scenario: A teammate's reading stays on their screen
- GIVEN a host and a client on the coast cay, the client beside the dead radio
- WHEN the client interacts with it
- THEN the client's HUD shows the radio's line in a note, and the host's HUD shows no note and no bubble

#### Scenario: A sign's prompt has its verb
- **GIVEN** one offline player within 1 tile of a sign on the coast cay and of nothing else, language Spanish
- **WHEN** the HUD is drawn
- **THEN** the prompt over the sign reads "[E] Mirar"

#### Scenario: No real slogan on a wall
- **GIVEN** every island layout's signs and the consignas walls
- **WHEN** their Spanish lines are read
- **THEN** none carries a slogan a real person said, and the post's first slogan is the gusano one with its reply

### Requirement: Any handmade layout builds the island
The island scene SHALL build whatever handmade layout it is given before it enters the tree (terrain, palms, pick-ups, markers, bounds, drinking spots, signs), so the sandbar and the coast cay share one scene and one code path, and the creature spawner reads the layout's chain family. A layout with no workbench gets none, and a layout marked off-graph (the secret cay, secret-cay) gets no creature spawner. With exactly 1 player nothing differs.

#### Scenario: The island scene builds the coast cay
- GIVEN the island scene with the coast cay layout set before it enters the tree
- WHEN it is built
- THEN its terrain, bounds and palms are the coast cay's, not the sandbar's

#### Scenario: No workbench and no creatures on the secret cay
- **GIVEN** one offline player and the island scene with the secret cay layout set before it enters the tree
- **WHEN** it is built and furnished
- **THEN** its size, palms, coconuts and spawn points are the cay's, and the session holds no workbench and no creature spawner

### Requirement: Off-graph handmade layouts
A handmade layout marked off-graph (the secret cay) SHALL never be generated, enumerated as an island of a chain or the run graph, given an island index, counted as an island, or scaled by party size or Experiencia. Only the feature that owns it opens it. The one listing of the layouts a run may use as numbered islands leaves it out. With 1 player it is set aside the same way.

#### Scenario: Listing the islands skips the cay
- **GIVEN** the island layouts in the content folder, one of them the cay marked off-graph
- **WHEN** the layouts a run may use as numbered islands are listed for a 1-player run
- **THEN** the sandbar is listed and the cay is not

### Requirement: Coast cay workbench
The coast cay SHALL hold one workbench, a flat rock placed by its layout data (this changes `docs/ISLANDS.md` §2, "no workbench"). It lies on an unshaded beach cell on the bay side of the west arm, the lee arm, beside the landing, on no other feature's cell. It is reachable on foot from every landing cell, within a 1–4 s walk of the first one at 4 tiles/s. Moving it needs only a data change. Exactly 1 player, offline, reaches it alone.

#### Scenario: The bench is data
- **GIVEN** the coast cay layout file
- **WHEN** the island is built
- **THEN** it has one workbench on an unshaded beach cell that holds no palm, pick-up, sign, spawn point, drinking spot or raft site
- **AND** the observation post's cells are still the only shaded cells, and the land count is unchanged

#### Scenario: A lone arrival reaches the bench
- **GIVEN** the built coast cay and one offline player on the first landing cell, walking at 4 tiles/s
- **WHEN** paths over land and shallows are checked from every landing cell and the shortest walk is measured
- **THEN** the bench can be reached from every landing cell, and it is 1–4 s from the first

### Requirement: Coast cay workbench out of the patrol's sight
The coast cay's workbench SHALL stand where a fire placed at it is hidden from the patrol at night. Every land cell within 2 tiles of it is more than 2 tiles from the sea (guardacostas-stealth smoke rule), and the bench and the 8 cells round it lie outside the searchlight's sweep for a whole lap (guardacostas-stealth design decisions 3–5). A day fire there is still seen. Exactly 1 player is covered the same way.

#### Scenario: No night smoke from the bench
- **GIVEN** the built coast cay, with the sea as deep or shallow water joined to the map edge
- **WHEN** the distance to the sea is measured from every land cell within 2 tiles of the bench
- **THEN** every one is more than 2 tiles

### Requirement: Fire at the coast cay's workbench
A player within reach of the coast cay's workbench SHALL be able to place fire and rain-catcher sites there, as at any workbench (crafting-inventory "Workbench", "Placing a build site"). The cay holds everything a fire needs: the cache's lighter, the beach's driftwood and its own dry grass. The bench, and what is built at it, SHALL reach every peer. Exactly 1 player, offline, places and lights a fire there alone with what the cay holds.

#### Scenario: A solo player lights a fire at the coast cay's bench
- **GIVEN** one offline player who has landed on the coast cay carrying nothing
- **WHEN** they take the lighter from the rope cache, 3 driftwood from the beach and 1 dry grass from the dune beside the bench, choose the fire at the bench, deposit everything and work the site
- **THEN** there is no fire at 0.9 s, one lit fire stands at 1 s within 2 tiles of the bench, and the lighter has 19 uses left

#### Scenario: The bench and its fire on a client
- **GIVEN** a host and a client whose party has travelled to the coast cay
- **WHEN** the client's player places a fire site at the bench, and the fire is built
- **THEN** the client's bench stands where the host's does, on the layout's bench cell, and the client's copy of the fire is lit where the host's is

### Requirement: Island seeds and hash
Each stage of generation (landmass, bands, landing, POIs, pick-ups, routes, starter POIs) SHALL draw from its own random stream whose seed is derived from the run seed, island index, chain id, attempt and stage name through SHA-256, never the engine's `hash()`, and every choice the generator makes SHALL be integer arithmetic, so peers on Windows and Linux build the same cells. The island hash is the SHA-256 of the island's canonical text (its rows, legend and marker fields in a fixed order).

#### Scenario: A POI roll never moves the land
- **GIVEN** a 1-player run with run seed 1 and a copy of the `reef_traps` template whose sea grape thicket chance is 1 instead of 0.5
- **WHEN** island 3 is generated from each template
- **THEN** the first attempt of each has the same terrain, cell for cell, though their POIs may differ

### Requirement: Generated islands between peers
The run seed SHALL be the one the host keeps in the world state, which every joiner receives. The host's travel message names the chain, the island index and the island's hash, and every peer, a late joiner included, regenerates the island from them before anyone lands. A client whose hash differs from the host's logs a warning and builds the host's layout instead, sent once by the host.

#### Scenario: A late joiner builds the same island
- GIVEN a host on island 3 of `reef_traps` generated from its run seed
- WHEN a client joins and receives the world state
- THEN the client builds island 3 of `reef_traps` from the run seed, island index and chain in the world state, and its island hash equals the host's

#### Scenario: A mismatched client takes the host's island
- GIVEN a host and a client on island 3 of `reef_traps`, where the client's regenerated island hash differs from the host's
- WHEN the client checks the hash
- THEN it logs a warning, asks the host once, receives the host's layout, and ends on an island whose hash is the host's

### Requirement: Island bands
A generated island's terrain SHALL run in bands from the shoreline: deep water, shallows (the template's width, 2 tiles on the reef), the shore band (the template's width, 2–4 tiles on the reef: beach, or the template's shore terrain with beach on its lee side), then the chain's interior biome (dune, mangrove, rock, scrub).

#### Scenario: The reef cay's bands
- GIVEN a 1-player run, offline
- WHEN island 3 of `reef_traps` is generated for each of 200 run seeds
- THEN every water cell within 2 tiles of land is shallows and every other water cell is deep, the shore band is 2–4 tiles deep with beach on the west-facing coast and rock elsewhere, and rock covers 20–40% of the interior beyond it with scrub on the rest

### Requirement: POI anchors, pieces and centres
Each POI's anchor SHALL go on a cell its data allows, at least its minimum distance from every other anchor and reachable from the first landing cell over land and shallows; its pieces (pick-ups, palms, shade, water) go on the cells its data names around it. Its centre, of its anchor and pieces the reached cell nearest their mean, is inside the template's walk band for that POI (owner, 2026-12-08). Solo, each POI can be reached alone.

#### Scenario: A POI's walk is timed to its centre
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 50 run seeds
- WHEN a lone arrival's walk from the first landing cell to each POI's centre is measured at 4 tiles/s
- THEN each centre lies among that POI's cells and every walk is inside that POI's band

### Requirement: Template checks
A generated island SHALL also be rejected if its land count or land share leaves the template's band, land lies inside the edge margin, it has more than one landmass, a land cell is farther from water than the template allows, a guaranteed POI is missing, or two POI anchors are closer than their minimum distance.

#### Scenario: POIs too close
- GIVEN a generated reef whose second POI anchor is moved to 11 tiles from the first
- WHEN validation runs
- THEN the island is rejected for the anchors' distance

### Requirement: Reach and walk checks
A generated island SHALL also be rejected if a landing cell, the raft build site, a pick-up, a palm or a shaded cell cannot be reached from the first landing cell over land and shallows, the landing is not the template's number of beach cells within its spread, a lone arrival's walk to the raft site, a POI's centre or the farthest land cell leaves the template's band, or its layout reads with problems.

#### Scenario: A lone arrival reaches everything
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- WHEN paths over land and shallows are checked from the first landing cell
- THEN every landing cell, the raft build site, every pick-up, every palm and every shaded cell can be reached, and every island was accepted within 50 attempts

### Requirement: Attempts and the fallback island
Each regeneration SHALL be the next attempt with its own derived seeds, so every peer makes the same attempts and accepts the same one. The template caps the attempts (50 for the reef cay) and names how many of the last ones skip rolled POIs (5); if every attempt fails, the island is the chain's fallback island, the first valid attempt from the template's own fallback seed, the same on every peer.

#### Scenario: The cap gives the fallback island
- GIVEN a 1-player run with run seed 1 and an extra check, added by the test, that rejects every attempt made from run seed 1
- WHEN island 3 of `reef_traps` is generated twice
- THEN both stop after 50 attempts and give the same island, marked as the fallback, which is the first valid attempt from the template's fallback seed with id `reef_traps_3`, and it passes every check of `reef_traps`

#### Scenario: The last attempts drop rolled POIs
- GIVEN a 1-player run, a copy of the `reef_traps` template with the sea grape thicket at chance 1, and an extra check, added by the test, that rejects any island with a thicket
- WHEN island 3 is generated
- THEN no attempt from the 46th on rolls a thicket, and the accepted island has none

### Requirement: Chain template as data
A chain template SHALL be a `ChainData` file in `game/resources/chains/`, its POIs `PoiData` files in `game/resources/pois/`, together holding every number and rule the generator reads. The layout rule names a painter in code: a chain whose rule has a painter needs no script edit, and changing a POI, a pick-up or a number is a data change. Creature rules stay on the creatures' spawn rules. With exactly 1 player the template is read the same way.

#### Scenario: The reef cay's template loads
- GIVEN the content catalog
- WHEN `chains/reef_traps.tres` and the POI files `lobster_traps`, `limestone_cave`, `flotsam_line` and `palm_grove` load
- THEN `reef_traps` has family reef, layout rule reef ring, a 128×96 grid, edge margin 8, land 2,000–2,600 cells, inland limit 16, shallows 2, a shore band 2–4 of rock with beach on the west, the lobster traps as signature, the flotsam line, the palm grove, the cave and the empty raft guaranteed, the sea grape thicket at 0.5, 5–6 POIs, the raft guaranteed and nine routes to roll ("Reef cay routes"), 50 attempts with 5 relaxed, and the content check reports no errors

#### Scenario: A re-weighted POI is data
- GIVEN a 1-player run and two copies of the `reef_traps` template made in a test, one with the sea grape thicket at chance 1 and one at chance 0
- WHEN island 3 is generated from each, with no growth row, for 20 run seeds
- THEN the thicket stands on islands from the first, no island from the second has one, and no script changed

### Requirement: A generated island builds like a handmade one
The generator SHALL output an island layout of the same kind as a handmade one, held in memory and never written to the content folders, so the island scene, the creature spawner and island travel build it as they build the coast cay, and its terrain is a `GridTerrain` like theirs. Its id is the chain id and island index (`reef_traps_3`) and it reads with no problems; a layout that names no palm glyph has no palms, which is not a problem. With exactly 1 player nothing differs.

#### Scenario: The island scene builds a generated reef
- GIVEN island 3 of `reef_traps` generated for a 1-player run
- WHEN the island scene is given its layout before it enters the tree
- THEN its terrain, bounds (112×84 cells) and palms are the generated island's, its layout reads with no problems, and the creature spawner reads chain family reef

#### Scenario: A reef with no grove is sound
- GIVEN a copy of the `reef_traps` template, made in a test, that lists no palm grove, and island 3 generated from it for a 1-player run, with no growth row
- WHEN its layout is read
- THEN it has no palms and its layout reports no problems

### Requirement: Reef cay contents
Island `reef_traps` SHALL hold up to six kinds of zone, each with one job, with the counts and cell rules of its template and POI files: on every reef the flotsam line (2 inner tubes, 2–3 plastic jugs, 2 rope), the palm grove (3 palms, 5 coconuts), the lobster traps (6 rope and 2 lobsters) and the empty raft (3 driftwood and 1 rope); the limestone cave (the island's only shade but a route POI's, with a 2-cup seep that refills each dawn) on every reef from island 5 and on the earlier reefs that draw it; and the sea grape thicket (4 sea grapes) where it is drawn or rolled ("Zones by stage"). Its 8 driftwood lie in three places: 3 on the beach, 2 on the rock shore and 3 at the empty raft. What the flotsam line and the empty raft may hold besides has its own rules ("Wreck and flotsam finds", "What the empty raft kept", "Bicycle tubes on the flotsam line"), and a route's POI brings its own pieces. It has no workbench but the rental shack's ("A POI's workbench"), and no drinking spot or tide pool. The other `docs/ISLANDS.md` §4 reef POIs join as data when their items exist. Exactly 1 player finds all of it.

#### Scenario: A solo reef's contents
- **GIVEN** island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pick-ups, palms and shaded cells are counted
- **THEN** it has 6 trap rope and 2 lobsters, 2 inner tubes, 2–3 plastic jugs, 2 flotsam rope, 3 driftwood and 1 rope at the empty raft, 3 driftwood on the beach and 2 on the rock shore (8 driftwood and 9 rope in all), 2 dry grass in the scrub, one pick-up of 2 rain cups that comes back at dawn when it has a cave and none otherwise, 4 sea grapes when it has a thicket and none otherwise, nothing else but the finds those rules add and what its routes bring, its shaded cells are the cave's 9 when it has one and a route POI's 9 (the rental shack, the beached car) and none otherwise, and it has 3 palms holding 5 coconuts

#### Scenario: Where a solo reef's pieces lie
- **GIVEN** island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pieces are located
- **THEN** each trap rope and each lobster lies on a shallows cell beside rock within 10 tiles of the traps' anchor on shoreline rock, at least 3 tiles from the others of its kind, and never comes back; a cave's anchor is rock with the 3×3 round it shaded and the rain cups on it; each flotsam pick-up lies on beach within 6 tiles of its anchor, at least 2 tiles from the others of its kind, and comes back after a squall; the empty raft's anchor is shoreline rock beside shallows and its planks and rope lie on rock within 4 tiles of it and never come back; each sea grape lies on scrub within 4 tiles of its anchor, at least 2 tiles from the others; each beach driftwood lies on beach at least 6 tiles from the others, each rock-shore driftwood on rock beside shallows at least 30 tiles from the other, and both come back after a squall; and each palm stands on beach within 5 tiles of its anchor, at least 2 tiles from the others, and is climbed as on the sandbar (2 s, 5 energy)

#### Scenario: The raft's materials are spread, and one player can still build
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, offline, for each of 20 run seeds
- **WHEN** the driftwood and rope are counted by their walk from the first landing cell
- **THEN** fewer than 6 driftwood and fewer than 3 rope lie within 10 s of the landing, the island holds at least 7 driftwood, 2 inner tubes and 4 rope (one player's raft and one mend), and every pick-up, palm, the cave when there is one and the raft site can be walked to over land and shallows

#### Scenario: One player mends alone
- **GIVEN** exactly 1 player, offline, landed on island 3 (and on island 6) of `reef_traps` for run seed 1 with the raft beached at integrity 40
- **WHEN** they walk to the nearest driftwood and the nearest rope, take them, walk to the raft and mend it
- **THEN** the walk is under 90 s, the raft's integrity is higher than 40, and nobody else was needed

### Requirement: Reef cay landing
Island `reef_traps` SHALL have a landing of 4 beach cells beside shallows on its west-facing beach, every pair at most 5 tiles apart; players land on them in join order, and the first is where a lone arrival stands. Its raft build site is a beach cell that is not a landing cell. Exactly 1 player lands alone on the first cell.

#### Scenario: The reef's landing
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- WHEN its landing cells are read
- THEN there are 4, all beach and each beside shallows, every pair at most 5 tiles apart, the first is where a lone arrival stands, and the raft build site is a beach cell that is none of them

### Requirement: Reef cay walks
A lone arrival's shortest walk over land and shallows at 4 tiles/s from the first landing cell of a `reef_traps` island SHALL lie inside the bands of that island's growth row: to the raft site, to the centre of each zone it has, and to the farthest land cell. Shipped bands, in seconds, for islands 3, 4, 5 and 6: raft site 3–8 on all four; flotsam line 4–16, 4–15, 4–18, 4–20; palm grove 5–30, 8–30, 8–36, 8–42; lobster traps 14–40, 12–45, 14–56, 16–68; limestone cave 10–38, 15–40, 18–50, 20–60; empty raft 13–40, 20–45, 22–56, 25–68; sea grape thicket 7–36, 10–40, 12–50, 14–60; farthest land 18–40, 25–45, 24–56, 27–68. A shape family with a spine of its own lowers the least walks ("Shape families"). So exactly 1 player, offline, can reach and take everything and build the raft alone on every reef.

#### Scenario: A lone arrival's walks on the reef
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, for each of 20 run seeds, and one offline player on the first landing cell walking at 4 tiles/s
- **WHEN** the shortest walks over land and shallows are measured
- **THEN** every walk is inside its island's band

#### Scenario: A solo player builds a raft on the reef
- **GIVEN** one offline player on the first landing cell of island 3 of `reef_traps` for run seed 1
- **WHEN** they take 6 driftwood, both inner tubes and 3 rope and build at the raft site
- **THEN** a raft stands at integrity 100 and nobody else was needed

### Requirement: Reef cay routes
Island `reef_traps` SHALL offer the raft (always) and roll one or two more of its table (binoculars-and-swim, the dolphins, the fishing boat, the turtle, the raft under sail, the wreck, the Gulf Stream, the board, the almendrón), so it has 2 or 3 routes; the raft needs no background skill and no starting item, so an island set up for one living player always has a route they can take. The board and the almendrón are offered only where their POI fits ("A required starter"). Exactly 1 player can build and launch the raft alone.

#### Scenario: A solo reef's routes
- GIVEN island 3 of `reef_traps` generated for a 1-player run whose only player is a Músico with no binoculars
- WHEN its routes are listed
- THEN they are the raft and one or two of its table's other routes, the raft needs no background skill and no starting item, and its build site is reachable from the first landing cell

### Requirement: Reef cay creatures
On island `reef_traps` the creature spawner SHALL place 3 reef sharks offshore (deep water at least 2 tiles from shore) and, at night, land crabs on each beach as on the coast cay; it places no gulls of its own, since the reef has no nest palms (a gull colony may be posted there: creatures-ai "Posts rolled per island"). These come from the creatures' own spawn rules naming the reef family; no script names the reef. With exactly 1 player there are 3 sharks (4 from island 5, "The ramp on islands") and 6 crabs per beach.

#### Scenario: A solo reef's creatures
- GIVEN the host of a 1-player run on island 3 of `reef_traps`
- WHEN the creature spawner starts and the night begins
- THEN 3 reef sharks swim in deep water at least 2 tiles from shore, each beach of at least 8 cells has 6 land crabs, and no gull is out until a posted colony is set off

### Requirement: Party scaling on generated islands
On a generated island the host SHALL lay a party's share by "Per-head island contents" as it places pick-ups, players being the living, connected players; no group is ever cut for a party, and a group's own party factor is not read. The layout and its hash never change; a client never places a pick-up. With exactly 1 player nothing is scaled.

#### Scenario: The reef's driftwood by party size
- GIVEN island 3 of `reef_traps`, whose layout holds 8 driftwood
- WHEN its host places the pick-ups for 1, 2, 3 and 4 living, connected players
- THEN 8, 10, 12 and 14 driftwood are placed

#### Scenario: A solo reef keeps every driftwood
- GIVEN the host of a 1-player run, offline, arriving on island 3 of `reef_traps`
- WHEN the pick-ups are placed
- THEN all 8 driftwood are placed, as listed in the layout

#### Scenario: Four players never lose the raft
- GIVEN a host with 3 clients arriving on island 3 of `reef_traps`
- WHEN the host places the pick-ups
- THEN 14 driftwood, 12 rope and the layout's inner tubes are placed, every client sees the same pick-ups, and the island hash is the one a 1-player run gets

### Requirement: Dawn refill
When dawn begins, the host SHALL put back every pick-up whose respawn is daily and that was taken, at its own cell; pick-ups still lying there are not doubled. A client sees the refilled pick-ups and never places one. With exactly 1 player, offline, the same refill happens.

#### Scenario: A solo player's seep fills again
- GIVEN one offline player on island 3 of `reef_traps` who took the cave's 2 rain cups during the day
- WHEN the next dawn begins
- THEN a pick-up of 2 rain cups lies on the cave's anchor again, and the trap rope they took is not back

### Requirement: Travelling to a generated island
A layout's next island SHALL be able to name a chain template; island travel then generates it from the run seed, the next island index and that chain on every peer and lands the riders as on a handmade island. The host's travel message carries the island id, its index (1–8) and, for a chain or a handmade island dressed from the run seed, the island hash; any other message is ignored. A handmade layout with `parajes` rules is accepted with an empty hash (seed 0, as drawn) or a well-formed one; any other handmade layout only with an empty hash. The world state tells joiners the same three. With exactly 1 player, offline, the crossing's end loads it at once.

#### Scenario: A solo crossing lands on a generated reef
- **GIVEN** a 1-player run, offline, on a test copy of the coast cay whose next island names `reef_traps`, with run seed 1
- **WHEN** the player's raft crossing ends with the raft at integrity 70
- **THEN** the island is island 3 of `reef_traps` for run seed 1, the player stands on its first landing cell, a raft with integrity 70 stands at its raft build site, and the run has not ended

#### Scenario: Host and client land on the same reef
- **GIVEN** a host and a client on a test copy of the coast cay whose next island names `reef_traps`
- **WHEN** the host travels
- **THEN** both peers build island 3 of `reef_traps` with the same island hash, both players stand on its landing cells, and the client sees the host's pick-ups

#### Scenario: A bad travel message is ignored
- **GIVEN** a client in a hosted run
- **WHEN** a travel message arrives from the client itself, or names an unknown id, or carries index 9 or a hash that is not 64 hex characters, or carries a hash for a handmade layout with no `parajes` rules
- **THEN** no island is loaded on any peer

### Requirement: Dev scene for generated islands
A dev scene SHALL build a generated island from a chain, a run seed and an island index, let one offline player walk it from its first landing cell, step to the next or previous seed on a key, and show the template's numbers it measured (land cells, attempts, whether it is the fallback island, the walks to the raft site and the POIs, the generation time). It lives in `game/scenes/dev/`, outside the content folders, so no run offers it.

#### Scenario: Walking generated reefs alone
- GIVEN the dev scene with chain `reef_traps`, run seed 1 and island index 3
- WHEN it loads, and then steps to run seed 2
- THEN one offline player stands on each island's first landing cell, the shown numbers are that island's, and no error is logged

### Requirement: Coast cay coastline
The coast cay's coast SHALL bend and step rather than run in ruler lines (this replaces `docs/ISLANDS.md` §2's "a C of two 12-wide strips and a rocky spur round shallow flats"). No more than 10 consecutive land cells along one row or column have water (deep, shallows or brackish) on the same side, and the rock meets the sand in no straight seam longer than 10 cells. The shallows ring keeps its width. Exactly 1 player, offline, finds the same coast.

#### Scenario: No ruler-straight coast
- **GIVEN** the coast cay layout file, built for one offline player
- **WHEN** every row and column is scanned for land cells with water on the same side, and for rock cells with beach, dune or scrub on the same side
- **THEN** no such run is longer than 10 cells

### Requirement: Coast cay rocky point
The coast cay's rocky point SHALL narrow toward its southern tip: each of its southmost three rows is at most half as wide, in rock cells, as its widest row. On the standard face the observation post keeps its cells and has rock on all four sides; the fishing village's point is the same rock with the village on it. Exactly 1 player, offline, finds the same point.

#### Scenario: The rocky point narrows round the post
- **GIVEN** the built coast cay
- **WHEN** the rock cells of the rocky point are counted row by row
- **THEN** each of its southmost three rows holds at most half as many rock cells as its widest row
- **AND** every cell next to the observation post's block, on all four sides, is rock

### Requirement: Coast cay driftwood and scrub
The coast cay's 8 driftwood SHALL lie in groups of 1 to 3 (pieces within 2 tiles of each other are one group), with no more than 3 on any row or column. Its scrub SHALL grow in clumps: every 8-connected clump holds at least 4 scrub cells and a 2×2 block of scrub, and the cay holds 80 to 100 scrub cells. Exactly 1 player, offline, finds the same groups.

#### Scenario: Driftwood and scrub in groups
- **GIVEN** the built coast cay
- **WHEN** its driftwood and scrub cells are read
- **THEN** no group of driftwood holds more than 3 pieces, no row or column holds more than 3 driftwood, there are 80 to 100 scrub cells, and every clump of scrub holds at least 4 cells and a 2×2 block

### Requirement: Coast cay pick-ups off outer corners
No pick-up, palm or sign on the coast cay SHALL stand on an outer corner of the coast: each stands on a cell with at least two land corners, a corner counting as land when all four cells that share it are land. Exactly 1 player, offline, finds them the same way.

#### Scenario: Nothing stands on an outer corner
- **GIVEN** the built coast cay
- **WHEN** the four corners of every pick-up's, palm's and sign's cell are read
- **THEN** each of those cells has at least two land corners

### Requirement: Coast cay reshape keeps its places
Reshaping the coast cay SHALL keep the cells of its landing, raft site, workbench and dry grass, observation post, rope cache, aloe, lagoon and drinking spot, and every rule of its other requirements: the land band, counts, reach, walk bands and the workbench's patrol and smoke rules. Changing the outline needs only a data change. Exactly 1 player, offline, reaches everything and builds a raft alone.

#### Scenario: A lone arrival on the new outline
- **GIVEN** the reshaped coast cay built for one offline player, standing on the first landing cell
- **WHEN** the shortest walks over land and shallows are measured at 4 tiles/s and the player gathers alone
- **THEN** every walk band of "Coast cay reach" holds, the workbench is a 1–4 s walk, and with the nails, the mirror, 2 inner tubes, 6 driftwood and the 4 rope the player builds a raft at integrity 100 with nobody else

### Requirement: Sandbar bay tips have no notch
The sandbar's inner bay SHALL end at its two tips without a 2-cell notch: cells (45, 20), (46, 20), (45, 51) and (46, 51) are beach (the owner's QC1 answer, 2026-11-15). Every other rule of "Handmade sandbar" and "Sandbar contents" holds. Exactly 1 player, offline, finds the same sandbar.

#### Scenario: The filled tips, solo
- **GIVEN** the sandbar built for one offline player
- **WHEN** its cells are read
- **THEN** (45, 20), (46, 20), (45, 51) and (46, 51) are beach, it has 1,747 land cells (its 3 tide pools apart), and its land band, land share and 6-tile rule still hold

### Requirement: The hut note
The sandbar SHALL hold one sign on the sand just south of the ruined hut, on the side facing the spawn points, read like every flavour sign ("Flavour signs"): a note left by an earlier balsero ("The hut note's words"). The sign is reachable on foot from every spawn point, and reading it changes nothing else. The sandbar's pick-ups, palms, tide pools, workbench and raft build site are unchanged. Exactly 1 player, offline, reads it the same way.

#### Scenario: A solo player reads the hut note
- **GIVEN** one offline player at the sandbar's solo spawn, language Spanish
- **WHEN** they walk to the hut note and press E
- **THEN** a sign note shows its Spanish line, and the player's inventory and meters are unchanged

#### Scenario: The note is in reach from every spawn
- **GIVEN** the built sandbar
- **WHEN** paths over land and shallows are checked from the solo spawn and every co-op spawn point
- **THEN** the hut note's cell can be reached from each

#### Scenario: The sandbar's contents are unchanged
- **GIVEN** the sandbar layout file with the hut note
- **WHEN** the island is built
- **THEN** it holds the same palms, coconuts, pick-ups, workbench and raft build site as before, and one sign

### Requirement: The hut note's words
The hut note's Spanish line SHALL state the run's goal in Cuban voice: Florida lies ninety miles to the north, a raft is built from wood, inner tubes and rope, and the crossing starts at night or in a squall, since by day the patrol sees a launch. It names no recipe count and quotes no real person. Its English line says the same and keeps the slang. Each wraps to at most 8 lines in the sign note. With exactly 1 player, offline, the words are the same.

#### Scenario: The note names the goal
- **GIVEN** the sandbar layout file
- **WHEN** the hut note's Spanish and English lines are read
- **THEN** the Spanish line names "la Florida", "norte" and "noche", the English one "Florida", "north" and "night", neither holds a digit, and each wraps to 8 lines or fewer

### Requirement: Islands by journey index
The island keeper SHALL build island `n` of a run from the journey (journey "Travel follows the journey"): a handmade layout by its id, or a chain's island generated from the run seed and `n`, so a journey that repeats a chain (`reef_traps` cays at indexes 3, 4 and 5) gives different islands, the same on every peer. Each island knows its index, and its ramp stage is `Journey.stage(n)`. With exactly 1 player, offline, the same islands are built.

#### Scenario: Three reefs in one solo run
- **GIVEN** a 1-player run, offline, with run seed 1, on a journey that takes the reef at islands 3, 4 and 5
- **WHEN** the player reaches islands 3, 4 and 5
- **THEN** each is the `reef_traps` island generated for run seed 1 at that index, with that island hash

### Requirement: Per-head island contents
The host SHALL lay an island's contents for the living, connected players it counts (dropped and dead players do not count), on generated and handmade islands alike, without changing the layout or its hash. Consumables (the coconuts on its palms and every pick-up of an item tagged food) are the layout's units × (1 + 1 per player past the first): ×1, ×2, ×3, ×4 ("Consumables per extra player"). A water pick-up (an item tagged water and not food: the reef's seep) gives 1 more cup per player past the first: 2, 3, 4, 5, and its dawn refill gives the same. On an island with a raft site, each item the raft asks more of per player (crafting: driftwood 2, rope 1) has that many more units. Added units go one at a time round the item's cells, or the palms, in reading order. A player who joins later brings their share at once; nothing is taken back when a player dies or drops. An off-graph layout (the secret cay) is never scaled. This is the only party rule for island contents: it replaces "Party scaling on generated islands" (×0.8 driftwood per extra player), and a layout's `scaling` field is no longer read. The numbers are in `party_tuning.tres`. With exactly 1 player nothing is scaled.

#### Scenario: A solo reef is the layout
- **GIVEN** the host of a 1-player run, offline, arriving on island 3 of `reef_traps`
- **WHEN** the pick-ups are placed
- **THEN** every pick-up of the layout lies there with its count: 8 driftwood, 9 rope (8 before `island-zones`), 2 or 3 inner tubes and a seep of 2 cups

#### Scenario: The reef by party size
- **GIVEN** island 3 of `reef_traps`
- **WHEN** its host places the pick-ups for 1, 2, 3 and 4 living, connected players
- **THEN** the driftwood is 8, 10, 12 and 14, the rope 9, 10, 11 and 12 (8 to 11 before `island-zones`), the inner tubes the same each time, the seep 2, 3, 4 and 5 cups, and the island hash is the same each time

#### Scenario: The coast cay for four
- **GIVEN** the handmade coast cay, whose palms hold 10 coconuts
- **WHEN** its host lays it for 4 players
- **THEN** the palms hold 40 coconuts, there are 6 more driftwood and 3 more rope than for 1 player, and the nails are unchanged

#### Scenario: A late joiner
- **GIVEN** a reef laid for 1 player
- **WHEN** a second player joins
- **THEN** 2 more driftwood, 1 more rope and 1 more cup lie on the island, and nothing is laid twice

### Requirement: The ramp on islands
An island's consumables and water SHALL thin with its ramp stage: 30% fewer for each stage from stage 1 (island 3), never under a fifth of what the island holds for the party: ×1 at stage 0, then ×0.7 and ×0.4 at stages 1 and 2 (islands 3 and 4), and ×0.2 at stage 3 (island 5) and every later stage (`el-recorte`, 2026-12-13; it was 20% fewer for each stage from stage 1 from `la-sequia`, 20% fewer for each stage past stage 1 with no share floor before that, and `run-bot`'s 10% before that), applied with the per-head factor and rounded half up, never below 1 unit of a kind the island holds. The fifth keeps any island from stage 3 at the same share for every party size: without it four players would be left 2 coconuts of a grove of 5 on island 5 and the single unit a lone player keeps after that. The raft's materials (driftwood, rope, inner tubes) never thin, so every reef keeps the materials for a raft and for mends. On a reef these thinned counts replace the food and seep counts that "Per-head island contents" gives for island 3: a lone player's seep there gives 1 cup, not 2. A creature spawn rule may name a stage from which it spawns one more (`extra_from_stage`): the reef's sharks are 3, and 4 from stage 3 (island 5). With exactly 1 player the same holds. (Changes docs/GAME_DESIGN.md §10 "Co-op rules".)

#### Scenario: Solo reefs thin out
- **GIVEN** a 1-player run whose reef layouts hold a palm grove of 5 coconuts and a seep of 2 cups
- **WHEN** the player reaches islands 3, 4, 5 and 6 (stages 1 to 4)
- **THEN** the coconuts are 4, 2, 1 and 1, the cups 1, 1, 1 and 1, and the driftwood is 8 and the rope 9 on each

#### Scenario: Four players on the last reef
- **GIVEN** a 4-player run on island 6 (stage 4)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts (20 × 0.2) and the seep gives 1 cup (5 × 0.2)

#### Scenario: Four players already at the fifth on island 5
- **GIVEN** a 4-player run on island 5 (stage 3)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts and the seep gives 1 cup, the fifth of their share, not the 2 coconuts that 30% a stage alone would leave (20 × 0.1)

#### Scenario: The fifth holds for a party
- **GIVEN** a 4-player run on an island at ramp stage 5
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts, not the single unit that 30% a stage alone would leave

#### Scenario: One more shark
- **GIVEN** a 1-player run
- **WHEN** the reef's sharks spawn on island 4 and on island 5
- **THEN** there are 3 on island 4 and 4 on island 5

### Requirement: The raft's cost per head
The level's raft site SHALL ask, for each living, connected player still on the island past the first, 2 more driftwood and 1 more rope, added to the last build stage that lists them (the rail): 6/2/3 driftwood, inner tubes and rope for 1 player, then 8/2/4, 10/2/5 and 12/2/6. The host sets the party when the site is placed and whenever the count changes, and tells every client; deposits already made stay, and a smaller party simply asks less. A player who left by a route, at sea or waiting on the next shore, or who is held off the island, no longer counts. Every island of the journey with a raft site holds the extra units ("Per-head island contents"), so the materials for a party's raft are on the island that held a solo raft's. On an island off the journey (the secret cay), whose contents are never scaled, the raft SHALL ask any party for what it asks one player for (secret-cay "The cay asks for what it holds"). Mends and fittings cost the same for any party. With exactly 1 player the raft is the recipe as written.

#### Scenario: Solo raft
- **GIVEN** a 1-player run, offline
- **WHEN** the player reads the raft site
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope

#### Scenario: A raft for four
- **GIVEN** a 4-player run
- **WHEN** the raft site is placed
- **THEN** it asks for 12 driftwood, 2 inner tubes and 6 rope, the rail stage asking 8 driftwood and 4 rope, on every peer

#### Scenario: A second player joins mid-build
- **GIVEN** a 1-player raft site with 6 driftwood deposited
- **WHEN** a second player joins
- **THEN** the site asks for 8 driftwood and still holds the 6

#### Scenario: One of four stays behind
- **GIVEN** a 4-player run whose raft left with three of them
- **WHEN** the fourth reads the fresh site
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope, on every peer

#### Scenario: Two on the secret cay
- **GIVEN** a 2-player run on the secret cay
- **WHEN** the raft site is placed, and when one of them leaves the run
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope both times, on every peer

### Requirement: Reef cay tour
Collecting everything on a `reef_traps` island SHALL take a lone arrival longer on islands 4 and 5 than on island 3, and longest on island 6: from the first landing cell to the nearest pick-up or palm not yet visited, again and again, then to the raft site, at 4 tiles/s, plus every pick-up's harvest hold and one climb per coconut. With the holds the tour SHALL be 95–175 s on island 3, 120–200 s on island 4, 130–210 s on island 5 and 185–265 s on island 6, with a median of 130 to 170 s on island 3 and of 220 to 280 s on island 6 (measured medians: 133, 151, 162 and 225 s). Its walking alone SHALL be at least 40 s on island 3 and 100 s on island 6. With exactly 1 player, offline, the tour is the same: it reads only the layout.

#### Scenario: One player's collect-everything tour
- **GIVEN** islands 3 to 6 of `reef_traps` generated for a 1-player run, offline, for each of run seeds 1–10
- **WHEN** the nearest-neighbour tour over every pick-up and palm, ending at the raft site, is walked and its holds are added
- **THEN** every tour is inside its island's band, the medians of islands 4 and 5 are more than 10 s over island 3's and island 6's more than 10 s over both, island 3's median is 130 to 170 s and island 6's 220 to 280 s

#### Scenario: The tour's walking on the first and the last reef
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, offline, for each of 20 run seeds
- **WHEN** the tour is walked
- **THEN** its walking is at least 40 s on island 3 and 100 s on island 6, and island 6's median is over one and a half times island 3's

### Requirement: The bigger reef travels
A generated `reef_traps` island SHALL travel as before: the travel message carries the chain id, the index and the hash, and the island's canonical text, sent only to a peer whose own island differs, SHALL fit the session's limit (64 KiB) and the parser's (128×128 cells). With exactly 1 player, offline, a crossing from one reef lands on the next reef the run seed names, with no port opened.

#### Scenario: The island text fits
- **GIVEN** island 3 and island 6 of `reef_traps` for each of 20 run seeds
- **WHEN** each island's canonical text is written
- **THEN** it is under 65,536 bytes, it is 112×84 cells on island 3 and 128×128 on island 6, and the parsed text has the island's hash

#### Scenario: One player crosses from reef to reef
- **GIVEN** exactly 1 player, offline, on island 3 of `reef_traps` for run seed 1
- **WHEN** their raft crossing ends
- **THEN** they stand on the first landing cell of island 4 of `reef_traps` for run seed 1, a 128×104 island with the hash their own game generates, with the raft beached on its site

### Requirement: Generation cost
Generating one `reef_traps` island, rerolls included, SHALL stay a short pause: a mean of at most 3 attempts per island over 20 run seeds at islands 3 and 6, and a mean under 2 s per island on the test machine (measured: about 0.3 s). With exactly 1 player, offline, the cost is the same, since the party is never read.

#### Scenario: Forty reefs for one player
- **GIVEN** a 1-player run, offline
- **WHEN** islands 3 and 6 of `reef_traps` are generated for run seeds 1–20
- **THEN** none is the fallback island, the mean is at most 3 attempts per island, and the mean time per island is under 2 s

### Requirement: Reef tinder
Island `reef_traps` SHALL lay 2 dry grass as ambient pick-ups on scrub cells at least 12 tiles apart, one unit each, never respawning and the same for 1 to 4 players, after every other pick-up so that none of them moves. With the reef's 8 driftwood this lets a fire be made on a reef, which has no workbench unless the board's rental shack stands: `island-generator` decision 10 chose "no workbench on the reef" so that a fire without a bench would be its own crafting change, and `fire-anywhere` is that change. The reef has no rain catcher and no lighter. One offline player reaches both pick-ups from the first landing cell over land.

#### Scenario: Solo reef tinder
- **GIVEN** 1-player generated reefs for run seeds 1 to 20
- **WHEN** their pick-ups are counted
- **THEN** each holds exactly 2 dry grass, both on scrub, and 8 driftwood

### Requirement: The reef tour with its holds
A generated reef's collect-everything tour for a lone arrival (every pick-up and every coconut, then the raft site), counted as walking plus the harvest holds of crafting-inventory "Pick-up" and one climb per coconut, SHALL take a little over two minutes on a reef nothing has thinned: 95 to 175 s on every island of run seeds 1–20 at island 3, with a median of 125 to 170 s. No pick-up within the flotsam line or the beach's driftwood has a hold, so the raft's first materials by the landing are still a press. With exactly 1 player the tour is that player's alone; the figure does not read the party.

#### Scenario: Solo tour on twenty first reefs
- **GIVEN** the first reef of run seeds 1 to 20, for 1 player
- **WHEN** the tour's walking and holds are summed
- **THEN** each is between 95 and 175 s and the median is between 125 and 170 s (measured: 105–148 s, median 131; 74 s of it walking)

### Requirement: Growth table
The generator SHALL read, for a chain's island at journey index `index`, the row of `res://resources/island_growth.tres` whose chain is that chain and whose first stage is the highest not above `Journey.stage(index)`, and generate from the chain's template with that row's grid, land band, land share, inland limit, spine shape, walk bands, zone spread, zone count, guaranteed zones, rolled zones and drawn zone count in place of the template's. A chain with no row, or a stage under its first row, SHALL be generated from the template alone. The template file is never written to and the chain's id, seeds and names do not change. Rows are data: adding a stage or another chain's growth is an edit of that file. The party is never read; with exactly 1 player, offline, the same row is read.

#### Scenario: Each reef reads its row
- **GIVEN** a journey whose islands 3 to 6 are `reef_traps` at ramp stages 1 to 4 (the shipped one offers it at 3 to 5; its island 6 is the last bar)
- **WHEN** each is generated for a 1-player run, offline
- **THEN** island 3 is 112×84, island 4 128×104, island 5 128×120 and island 6 128×128, each from the row of its stage

#### Scenario: Before the ramp the template stands
- **GIVEN** `reef_traps` at an index whose ramp stage is 0, or a chain with no row
- **WHEN** it is generated
- **THEN** the island is the template's own (128×96 for `reef_traps`), and the template's fallback island (run seed 9090, index 0) keeps its recorded hash

#### Scenario: The stage follows the journey
- **GIVEN** a journey whose ramp starts at island 5
- **WHEN** island 3 and island 6 of `reef_traps` are generated
- **THEN** island 3 is the template's size and island 6 reads the first row, and a cached island of the shipped journey is not returned for the other

### Requirement: A reef grows along the journey
Each `reef_traps` row SHALL give a bigger island than the row before: a larger grid, a land band wholly above the one before, a longer spine and no fewer zones. The first reef (island 3) SHALL be smaller than the template's largest (under 2,600 land cells) and the last (island 6) larger (over 2,600). Shipped: 1,900–2,300, 2,400–3,100, 3,250–3,950 and 4,100–4,900 land cells. Every island passes its own row's checks (land, margin, one landmass, inland limit, landing, raft site, walk bands, reach). With exactly 1 player, offline, the islands are the same.

#### Scenario: Four reefs for one player
- **GIVEN** a 1-player run, offline, for each of run seeds 1–10
- **WHEN** islands 3, 4, 5 and 6 are generated
- **THEN** none is the fallback island, each has its row's grid, a land count inside its row's band and a zone count inside its row's, each passes every check of its row, and the median land count rises from each island to the next

#### Scenario: One player lands on four growing reefs
- **GIVEN** exactly 1 player, offline, with no port opened, on run seed 1
- **WHEN** they land on islands 3, 4, 5 and 6 in turn
- **THEN** each island is bigger than the one before, they stand on its first landing cell, the raft is beached on its site, and every pick-up can be walked to

### Requirement: Zones by stage
Every `reef_traps` island SHALL have the lobster traps, the flotsam line, the palm grove and the empty raft, so a raft's and a mend's materials (8 driftwood, 9 rope, at least 2 inner tubes for one player) and the grove's coconuts are on every reef at every stage. Island 3 SHALL hold four or five zones, drawing none or one of the limestone cave and the sea grape thicket; island 4 four or five, drawing exactly one of the two (five unless it fits nowhere); islands 5 and 6 five or six: the cave always, and the thicket rolled. A template MAY ask for a drawn number of its rolled POIs (`rolled_poi_count`): the number is drawn from the POI stage's generator, then that many are picked one at a time by weight; a relaxed attempt makes the same draws and places none. A solo player needs no teammate for any zone.

#### Scenario: Zones on each reef
- **GIVEN** islands 3 to 6 of `reef_traps` generated for a 1-player run, offline, for each of run seeds 1–10
- **WHEN** their zones and pick-ups are counted
- **THEN** each has the traps, the flotsam line, the grove with 3 palms and the empty raft, 8 driftwood, 9 rope and 2 or 3 inner tubes, apart from what a route's POI brings; islands 3 and 4 never have both the cave and the thicket; islands 5 and 6 always have the cave

#### Scenario: A relaxed attempt draws no zone
- **GIVEN** island 4's chain, which draws one of the cave and the thicket
- **WHEN** an attempt is made relaxed and not relaxed for the same seeds
- **THEN** the land is the same cell for cell, and the relaxed attempt that passes has its four guaranteed zones and no drawn one

### Requirement: One arc and a shortest spine
A template MAY ask that its spine's turns be spread evenly along it (one turn in each equal stretch, moved up to a quarter stretch by the seed) and MAY name the shortest spine an attempt keeps once the spine is cut to fit the grid. An attempt whose spine is shorter SHALL fail before any terrain is painted, with no POI tried and no layout written. A template that asks neither is painted as before, draw for draw. Every `reef_traps` row asks both.

#### Scenario: A spine cut too short
- **GIVEN** a copy of island 6's chain whose shortest spine is longer than its grid allows, for a 1-player run, offline
- **WHEN** one attempt is made
- **THEN** its only failure names the spine, nothing was painted, no POI was tried and no layout was written

#### Scenario: Accepted reefs kept their length
- **GIVEN** islands 3 to 6 for run seeds 1–10
- **WHEN** each accepted island's spine is read
- **THEN** it is at least its row's shortest spine

### Requirement: Zones spread
A template MAY name the least walk, in seconds for a lone walker over land and shallows, between its two POI centres lying farthest apart. The placer SHALL measure it once the POIs are placed (from the centre farthest from the landing to the centre farthest from that one) and fail the attempt before its pick-ups when it is under the number; validation SHALL make the same check. Shipped: none on islands 3 and 4, 32 s on island 5, 44 s on island 6. One player alone walks it; no teammate is needed.

#### Scenario: A long reef uses both arms
- **GIVEN** island 6 of `reef_traps` for a 1-player run, offline, for each of run seeds 1–10
- **WHEN** the walk between its two farthest zone centres is measured
- **THEN** it is at least 44 s

#### Scenario: Bunched zones are rerolled
- **GIVEN** a copy of island 6's chain asking 500 s
- **WHEN** an accepted island is validated against it, and attempts are made with it
- **THEN** validation fails naming the zone spread, and an attempt that placed its zones fails the same way with no layout written

### Requirement: A fallback island per stage
When no attempt passes, the island used SHALL be the fallback of the chain as that stage generates it: the first valid attempt for the chain's fallback seed and index 0 with the stage's row, under the requested island's id. Each `reef_traps` stage's fallback SHALL be found within the attempt cap and pass its stage's checks. With exactly 1 player, offline, the same holds.

#### Scenario: The cap on the last reef
- **GIVEN** island 6 of `reef_traps` generated with a test check that rejects every attempt
- **WHEN** generation ends
- **THEN** the island is `reef_traps_6`, marked as the fallback, 128×128, and its map is the stage 4 fallback's in the shape family the run was dealt

#### Scenario: Four fallbacks
- **GIVEN** the four `reef_traps` rows
- **WHEN** each stage's fallback island is searched for
- **THEN** each is found within the cap, has its stage's grid, passes its stage's checks, and no two are the same island

### Requirement: The same grown reef on every peer
A generated island's growth SHALL depend only on the chain's template, the growth table, the journey, the run seed and the index, so every peer that has the same files builds the same island and hash, and a peer whose table differs builds another and is sent the host's text (island-generator "Generated islands between peers"). Every `reef_traps` island's canonical text SHALL fit the session's limit (64 KiB) and the parser's (128×128 cells). With exactly 1 player, offline, the island is the one the run seed names.

#### Scenario: Another copy of the template
- **GIVEN** a second copy of the `reef_traps` template, as a client holds
- **WHEN** islands 3 to 6 are generated from each copy for run seed 1
- **THEN** each pair has the same text and hash, each hash is accepted as a travel, each text is under 65,536 bytes and parses back to the same hash, and island 6 has the recorded hash

#### Scenario: Another growth table
- **GIVEN** a peer whose growth table is empty
- **WHEN** it resolves island 6 of `reef_traps` for run seed 1
- **THEN** its island is the template's size and its hash differs from the host's

### Requirement: Buried caches
After an island is built, its keeper SHALL roll buried caches from `game/resources/buried_caches.tres` without changing the island's layout or hash: with the table's chance (0.6) the island gets up to the table's count (1) of caches, each on a beach cell reachable on foot from the first landing cell, at least 8 tiles of walking from it and more than 2 tiles from every spawn, palm, pick-up, tide pool, drinking spot, sign, hut cell, the workbench, the raft's site, the chest and the decor. A cache rolled on the arrow post's cell (journey "The arrow post") SHALL lie on the free dry cell beside it instead, and no other cache moves. The roll's seed is the layout's rows and the island's place in the journey, so every peer places the same caches with nothing sent. An off-graph layout (the secret cay) gets none. A cache shows as a patch of turned sand with two crossed sticks and takes interact: with nothing that digs in hand the hold is 6 s and costs the digger 5 energy; with a digging tool in hand it follows the tool's row (player-movement "The tool in hand"). The first completed hold opens it, on the host: two different rows of the table, picked by weight from a roll that depends only on the island and the cache, are laid beside the hole as ordinary pick-ups; the cache shows as an open hole, takes no more holds, and every client and every later joiner sees it open. A cache under water (the king tide) SHALL neither show nor take a hold until its cell is dry again. A client never opens a cache by itself. Solo: one offline player finds and opens a cache alone, with or without a tool.

#### Scenario: Solo, bare hands
- **GIVEN** one offline player with 80 energy and nothing that digs, beside a buried cache
- **WHEN** they hold interact for 5.5 s, and then for 6 s
- **THEN** nothing happens the first time; the second time the cache is open, two different things from the table lie beside it and their energy is 75

#### Scenario: Solo, the shovel-oar
- **GIVEN** the same player with a shovel-oar selected
- **WHEN** they hold interact for 1.5 s
- **THEN** the cache is open, two things lie beside it, their energy is still 80 and the shovel-oar has one use fewer

#### Scenario: A cache opens once
- **GIVEN** an open cache
- **WHEN** the player holds interact on it again
- **THEN** nothing more is laid and nothing is paid

#### Scenario: The same sand for everyone
- **GIVEN** a host and a client on the same island, and a player who joins later
- **WHEN** the host digs a cache up for the client's player
- **THEN** the cache is on the same cell on both, it shows open on the client, its things lie on the client's sand too, and the joiner finds it open

#### Scenario: Free sand only
- **GIVEN** the sandbar and the coast cay with a table that always buries
- **WHEN** caches are rolled for 25 seeds each
- **THEN** every cache is on a beach cell at least 8 walking tiles from the landing and more than 2 tiles from everything that stands on the island

#### Scenario: The secret cay
- **GIVEN** the secret cay
- **WHEN** it is furnished
- **THEN** it has no buried cache

#### Scenario: The king tide over a cache
- **GIVEN** one offline player on a king-tide run whose cache lies on sand the tide floods
- **WHEN** the tide comes in, and then goes out at dusk
- **THEN** the cache is neither seen nor offered while it is in, and both once it is out

### Requirement: Places with an aura
An on-graph island SHALL stand at most one set piece that names an Ánimo aura. The piece is picked on every peer from the layout alone (its rows and the island's number in the run): by weight among the island set pieces whose `min_island` is at most the island's number, after which the piece's own `chance` decides whether it stands. It stands on a free sand cell that is at least `place_min_walk_tiles` of walking from the first landing cell and `place_clear_tiles` clear of everything else standing on the island and of its buried caches. A piece that names a standing POI (the wrecked raft: `balsa_vacia`) is that POI on an island that has it under its own look: its aura and its rite are there, nothing more is drawn, and it reads the POI's description. Nothing is sent for it. The piece is a flavour sign: looking at it opens its text on the reader's HUD and changes nothing. The sandbar (island 1) and an off-graph layout get none. A one-player island gets the same piece on the same cell.

#### Scenario: Every peer stands the same place
- **GIVEN** the coast cay as island 2 worked out twice
- **WHEN** each working-out furnishes the island
- **THEN** both stand the same set piece on the same sand cell, and no message was sent

#### Scenario: Not every island has one
- **GIVEN** 200 different seeds for island 3
- **WHEN** the piece is picked for each
- **THEN** some islands get the Virgencita, some the wrecked raft and some nothing

#### Scenario: The sandbar and the secret cay have none
- **GIVEN** one offline player on the sandbar, and later on the secret cay
- **WHEN** each island is furnished
- **THEN** neither has a set piece with an aura

#### Scenario: One raft with nobody
- **GIVEN** one offline player on a reef that draws the wrecked raft
- **WHEN** the island is furnished
- **THEN** its rite is held at the empty raft and no other raft lies on the sand; where the empty raft is marked as rescued, the wreck stands on its own sand

### Requirement: The domino lock
On each island the box table names, the host SHALL stand one locked box on a free dry cell a player can walk to, at least the table's distance from the landing, and one clue on a free cell within the table's range of the box, both picked from the run seed. The lock's code is the table's number of domino faces (blank to six), rolled on the host from the run seed and the island's number; the code SHALL never be sent to a client. The clue is a note read in the sign-note window that names the code's faces in order, as words, in Spanish and English. Every peer, and a peer that joins later, sees the box, the clue and whether the box is open. The same seed gives the same box, clue and code.

#### Scenario: Solo finds the box and its clue
- **GIVEN** one offline player on island 4 of a seeded run
- **WHEN** the island has loaded
- **THEN** a closed box stands at least 6 tiles from the landing and a note stands 3 to 8 tiles from the box whose text names three faces

#### Scenario: No box elsewhere
- **GIVEN** an island the table does not name
- **WHEN** it loads
- **THEN** it has no box and no clue

### Requirement: Trying the lock
A tap on a closed box SHALL open the dial panel for the player who tapped, its dials drawn as faces of dominoes with their pips, the one in hand in the ring. Setting the dials is an intent: the host checks that the player is alive, standing and within the table's reach, that the guess has the lock's shape and that the player's last try was at least the table's gap ago, then scores it and answers that player alone with how many faces are in place and how many are in the code but out of place. A guess equal to the code SHALL open the box on every peer and make no noise. One offline player opens it alone, with the clue or from the scores.

#### Scenario: Solo dials what the note says
- **GIVEN** one offline player who read the clue
- **WHEN** they set the three faces it names
- **THEN** the box is open, its contents lie at it and no noise was made

#### Scenario: A wrong try is scored
- **GIVEN** a code of the one, the two and the three
- **WHEN** a player tries the one, the three and the six
- **THEN** they are told 1 in place and 1 out of place, and the box stays shut

#### Scenario: A client's try
- **GIVEN** a host and a client by the box
- **WHEN** the client sets the right code
- **THEN** the host opens the box and both peers see it open

#### Scenario: From out of reach
- **GIVEN** a player 6 tiles from the box
- **WHEN** their peer sends a try
- **THEN** the host ignores it

### Requirement: Forcing the lock
A player holding a tool the tool-verb table lets force the lock (pliers, 8 s; a machete, 10 s) SHALL be offered that hold on a closed box instead of the tap, worded as loud. While the hold runs the host SHALL make a noise at the box of the table's radius, times how much noise the one who forces it makes (the Ex-militar's half; the loudest of two), every `force_noise_every_s` seconds, which patrols hear by the existing noise trigger (it heeds no noise under 8 tiles, so none comes for an Ex-militar's). Letting go opens nothing; the noises already made stand. The finished hold opens the box, spends the tool's wear and drops the same contents the code would have. A lone player forces it by the same rule.

#### Scenario: Solo forces it with pliers
- **GIVEN** one offline player holding pliers at the closed box
- **WHEN** they hold interact for 8 s
- **THEN** the box is shut at 7.9 s and open at 8 s, at least 3 noises of 10 tiles were made at it, and the pliers have one use less

#### Scenario: Letting go
- **GIVEN** the same player 4 s into the hold
- **WHEN** they let go
- **THEN** the box is shut and the noises made so far were made

#### Scenario: Solo, the Ex-militar forces it
- **GIVEN** one offline Ex-militar holding pliers at the closed box
- **WHEN** they hold interact for 1 s
- **THEN** the noise made at the box reaches 5 tiles, not 10

### Requirement: What the box holds
The contents of a box SHALL come from the box table: the table's number of picks, each drawn by weight from its entries (an item id and a count) with a generator seeded from the run seed and the island's number, skipping ids the game does not have. The host drops them as pick-ups at the box when it opens, once per run, however it was opened. Changing the contents SHALL need no code change.

#### Scenario: The same seed, the same contents
- **GIVEN** two runs of the same seed
- **WHEN** island 4's box is opened in each
- **THEN** the same 3 picks lie at the box

#### Scenario: Opened once
- **GIVEN** an open box
- **WHEN** a player interacts with it or the island is loaded again
- **THEN** nothing more is dropped

### Requirement: Tracks in the sand
An island on the journey's graph SHALL have, with the chance in `trail_tuning.tres`, one trail: 3 to 5 track marks along a walked way on dry ground to an end, from a start at least `min_walk_tiles` from the landing (wherever it falls for a trail that ends at the cache, which is laid backwards from it), and one of three ends (a catch, an ambush, the island's buried cache where it has one). The trail SHALL be worked out after the island is built, from the layout's rows and the island's place in the journey alone, so every peer has the same trail with nothing sent; the layout and its hash are unchanged. By day (`phases`) the first mark shows, and a living player within `reveal_tiles` of the newest mark finds the next; with every mark found, a living player within `reveal_tiles` of the end ends the trail. At night no mark shows and nothing is found. A mark under water (the king tide) does not show, and nothing is found while the newest mark is, nor the last mark while the trail's end is; once dry they are as they were. The weather `washed_weather_id` removes the trail for good. The host alone decides what is found and tells each client; a joiner gets the state after its island has loaded. Solo: one offline player follows it alone, and nothing is sent.

#### Scenario: The same trail on every peer
- **GIVEN** any island of the game at journey places 1 to 8
- **WHEN** its trail is planned twice
- **THEN** both plans agree on whether there is one, on every mark and on the end; every mark and the end are on dry ground; a cache trail ends on the island's buried cache; over all of them trails are common, not universal, and both catches and ambushes occur

#### Scenario: Solo follows the marks
- **GIVEN** one offline player on an island with a 3-mark catch trail, by day
- **WHEN** they stand where the third mark will be, then walk to the first mark, the second, and to within 2 tiles of the end
- **THEN** nothing is found out of order; the second and third marks are found in turn; a hutía stands at the end from the moment the third is found; the trail is finished and no message was sent

#### Scenario: Night and squall
- **GIVEN** the same trail with one mark found
- **WHEN** the player stands on it at night, then by day, then a squall comes
- **THEN** nothing is found and nothing shows at night; the next mark is found by day; after the squall no mark shows and nothing more is ever found

#### Scenario: An ambush
- **GIVEN** one offline player at the end of an ambush trail
- **WHEN** the trail ends
- **THEN** two raid crabs are out beside the end, released and going for that player; once their time is up they go home and are removed

#### Scenario: A client
- **GIVEN** a client's copy of a 3-mark trail
- **WHEN** the host's state (3 found, not ended) arrives, then (ended, washed)
- **THEN** it shows 3 marks by day, then none, and it never brings a creature out itself

#### Scenario: The king tide over a track
- **GIVEN** one offline player on a king-tide run whose first mark lies on sand the tide floods
- **WHEN** they stand on it with the tide in, and again by day with the tide out
- **THEN** no mark shows and nothing is found under the water, and the next mark is found on the dry sand

### Requirement: Heavy finds
After a reef is built, its heavy finds SHALL be rolled by their keeper from the layout alone (its rows and its place in the journey), the same on every peer with nothing sent, without changing the island generator or the island's hash. A reef has heavy finds with the table's chance (0.7), at most the table's count (1), each a row of `heavy_loads.tres` picked by weight, on a free cell of the table's ground (beach, shingle or reef flat) that is reachable on foot from the first landing cell, at least 8 tiles of walking from it, and more than 2 tiles from everything that stands on the island and from its buried cache. Islands of other families and off-graph layouts get none. The same for 1 to 4 players: one offline player finds and moves it alone.

#### Scenario: Solo reefs
- **GIVEN** the 1-player generated reefs for run seeds 1 to 20, with the chance set to 1
- **WHEN** their finds are worked out twice
- **THEN** both times give the same cell and item; each lies on its ground, 8 or more tiles of walking from the landing, clear of the cache; and at least 18 of the 20 reefs have room for one

#### Scenario: Not everywhere
- **GIVEN** the reefs for run seeds 1 to 40 with the shipped chance, and the sandbar
- **WHEN** their finds are worked out
- **THEN** more than 15 and fewer than 40 reefs have one, and the sandbar has none

### Requirement: Salt crusts and the old net
After an island is furnished the host SHALL lay, as ordinary pick-ups, up to the tuning's 2 salt crusts (2 salt each, taken with a 3 s hold from the tuning's island 3 on and with a plain press on the first two islands, where nothing takes a hold) on cells a player can walk to that hold no other pick-up, at least 4 steps from the landing and 4 tiles apart: on rock or shingle, or on beach cells beside water on an island with neither. By the tuning's odds (0.35) it SHALL also lay one cast net on a beach cell beside water that holds no crust and no other pick-up. They are rolled from the island's rows and its place in the journey with dice of their own, so the generator's rolls and the island hash do not change. An off-graph island (the secret cay) gets neither. Solo: one offline player finds and takes them alone.

#### Scenario: A reef has salt
- **GIVEN** one offline player landing on a generated reef
- **WHEN** the island is furnished
- **THEN** 1 or 2 salt crusts lie on it, each taken with a 3 s hold for 2 salt

### Requirement: The bottle's wreck
When the party is owed a wreck (crossing "Bottle with a note"), the host SHALL lay it on the next island that loads and has room: on a free sand cell reachable on foot, at least the buried caches' minimum walk from the first landing cell and clear of everything that stands on the island and of its buried caches, picked from the run's seed and the island's index. The wreck is the tuning's heavy find and pick-ups laid beside that cell after the island is furnished (never while it is built), so every peer and every late joiner gets them through their own keepers. The host tells every peer in the run the wreck's island (journey index and layout) and cell, and a joiner once its island has loaded; a peer applies only an index of 1 or more and a cell inside the map. On the wreck's island every peer draws a pole with a rag at the cell, and each peer's libreta writes once, a few seconds after landing, which way the pole lies from the landing (north, south, east or west). An island that loads again gets its wreck again on the same cell; another layout under the same index, such as the secret cay reached from it, gets none. An island with no such cell gets none and the wreck stays owed; so does the secret cay, whatever cells it has (secret-cay: nobody died there). Solo: one offline player finds the pole, the heavy find and the pick-ups, and nothing is sent.

#### Scenario: Solo lands on the wreck's island
- **GIVEN** a solo run offline that fished a bottle out
- **WHEN** the party reaches the next island
- **THEN** a pole stands on a sand cell at least 8 tiles of walking from the landing, the heavy find and the pick-ups lie within a tile and a half of it, the libreta says which way it is, and no message was sent

#### Scenario: A malformed message
- **GIVEN** a client's keeper
- **WHEN** it is told of a wreck on island 0 or at a cell off the map
- **THEN** it keeps no wreck

#### Scenario: On to the secret cay
- **GIVEN** a solo run offline on the wreck's island
- **WHEN** the party leaves it for the secret cay
- **THEN** the cay has no pole, no heavy find and no pick-ups of the wreck

#### Scenario: Solo, owed as they reach the cay
- **GIVEN** a solo run offline that is still owed the wreck, since the island before had no room for it, and that heads for the secret cay
- **WHEN** the party reaches the cay, and then the island after it
- **THEN** nothing of the wreck is on the cay, and the island after it has it

### Requirement: Coconuts in the wind
From the moment a squall is warned until it ends, the host SHALL now and then shake one coconut loose from a palm that still holds one, has dry walkable ground beside it and stands within the tuning's distance of a living player, at most the tuning's number per squall on an island and never two at once from one palm. Every peer SHALL see a shadow on the landing cell for the tuning's warning time before it lands. For the last `fall_s` of it every peer SHALL see the coconut fall, faster and faster, from the crown it hung in, which draws one fewer from then on, to that cell. When it lands the host takes one coconut from the palm and lays one coconut pick-up there through the session's pick-up spawner; nothing is ever laid when the island is furnished, and a client lays and takes nothing. A palm stripped while the coconut fell lands nothing. In still air, with bare palms or with nobody near, nothing falls. Every number is in `coco_drops.tres`. It works the same with exactly 1 player, offline, where nothing is sent.

#### Scenario: A shadow, then a coconut
- **GIVEN** one offline player near a palm that holds coconuts, in a squall's gusts
- **WHEN** the palm is shaken
- **THEN** a shadow shows on a dry cell beside it, the palm still holds its coconuts, and after the warning time the palm holds one less and a coconut pick-up lies on that cell

#### Scenario: Still air
- **GIVEN** one offline player near a palm in calm weather
- **WHEN** two minutes pass
- **THEN** nothing falls

#### Scenario: The squall's share
- **GIVEN** a palm full of coconuts and a player beside it
- **WHEN** the gusts last ten minutes
- **THEN** no more than the tuning's number have fallen, and the next squall counts again

#### Scenario: A client only watches
- **GIVEN** a host and one client on an island with one palm
- **WHEN** the host shakes it
- **THEN** the client sees the shadow where the host said, lays no pick-up and takes no coconut from its own palm, and gets the pick-up from the host's spawner

#### Scenario: It falls from its crown
- **GIVEN** one offline player near a palm drawn with two coconuts, shaken in a squall
- **WHEN** its shadow has shown for the warning time less `fall_s`, and then when it lands
- **THEN** the crown is drawn with one while the palm still holds two, the coconut is drawn going from the crown to the shadow, and once it lands the crown draws what the palm holds

### Requirement: The knock
From the tuning's island number on (the third, counting the run's first as 1), a player standing within the tuning's radius of the landing cell when the coconut lands SHALL lose the tuning's Salud, never below the tuning's floor, so a coconut never downs or kills. Before that island nobody is knocked. A player who steps out from under the shadow loses nothing. Solo: the same.

#### Scenario: No knock on the first islands
- **GIVEN** one offline player on island 1 standing on the landing cell
- **WHEN** the coconut lands
- **THEN** their Salud is unchanged

#### Scenario: A small knock later
- **GIVEN** one offline player on island 3 at Salud 50 standing on the landing cell
- **WHEN** the coconut lands
- **THEN** their Salud is 44 and they are on their feet

#### Scenario: The floor
- **GIVEN** the same player at Salud 10
- **WHEN** a coconut lands on them
- **THEN** their Salud is still 10

### Requirement: The soaked manual
On one island of each run, picked from the run seed among the islands `island_min` to `island_max` (2 to 5) and never an off-graph layout, the island SHALL hold a soaked manual: a stand on a dry land cell 4 to 14 steps of walking from the first landing cell, and `pages` (3) loose pages on dry land cells at least 10 steps from the landing and 8 tiles from the page or stand picked before, every cell reachable on foot and clear of everything that stands on the island. The cells are picked after the island is built, from its rows and its place in the journey, so every peer lays them the same and the generator is untouched; an island with room for fewer than `pages_min` (2) pages holds none. On the host, a completed hold on a page (1 s) finds it for the whole party; while pages are missing the stand's prompt counts them ("Mirar el manual (1/3)") and a press tells the player who made it, and nobody else, what the thing is and how many pages it lacks; every page found is said on every player's own screen with how many are left, and the last one says where the covers are; with every page found, a completed hold on the stand (3 s, "Armar el manual (3/3)") puts it together once and applies the data's reward, TEACH_RECIPE to the solver's party through the taught-recipe path. Every client sees pages found and the manual done, and a joiner finds them as they stand. With exactly 1 player offline that player finds every page and learns the recipe alone, and nothing is sent.

#### Scenario: One island a run
- **GIVEN** run seed 7
- **WHEN** the manual is furnished for islands 1 to 6 of the coast cay's layout, and for the secret cay
- **THEN** exactly one island gets it, the one `island_for` names, and the secret cay never does

#### Scenario: Where it lies
- **GIVEN** the coast cay and a seed
- **WHEN** the spots are picked twice
- **THEN** both picks are the same 4 cells of dry land, the stand 4 to 14 steps from the landing, each page 10 steps or more from it and 8 tiles from the one before, none on a pick-up

#### Scenario: Solved alone
- **GIVEN** 1 player, offline, on the manual's island
- **WHEN** they hold on the stand, then on each page, then on the stand again
- **THEN** the first press says that three pages are missing and the prompt reads "el manual (0/3)"; each page is found; the last hold puts it together, the player knows `raft_amarre` for the run, the stand cannot be used again and nothing was sent

#### Scenario: Solved by a party
- **GIVEN** a host, a client and a later joiner
- **WHEN** the client's player finds one page and the host's the rest, and the client's player puts it together
- **THEN** every player knows the recipe on the host, the client's own list has it, and every peer shows the manual done

#### Scenario: A client cannot say it found a page
- **GIVEN** a host and a client
- **WHEN** the client's copy of a page reports a hold
- **THEN** the page is found on neither peer

### Requirement: Painted slogans
An island the slogan table names SHALL carry `per_island` of the table's slogans, each a sign drawn as a painted slogan on a free dry cell a player can walk to, and one found note. Which slogans, where, and the order the note gives SHALL be picked by the host from the run seed and the island's number after the island is built, without changing the generated island, and told to every peer and to each joiner, so every peer stands the same signs with the same words. Slogans keep the table's distances from the landing and from each other where the island allows. Every slogan is invented, in formal Spanish with an English translation, and shows a small mark under it; the note names the marks in order in the spoken voice. The first slogan a player reads in a run SHALL say how its mark was painted, "Abajo, chiquito y a brocha gorda, alguien pintó <mark>.", and says it whenever they read it again; every other one SHALL say it short, "Abajo, de la misma brocha: <mark>." Reading a slogan or the note is the sign note and changes nothing by itself. A returning party finds them where they were.

#### Scenario: Solo lands on the island of the slogans
- **GIVEN** one offline player arriving on island 5
- **WHEN** the island has loaded
- **THEN** five slogans and one note stand on free cells, none on a person, and the note names the five marks in one order

#### Scenario: The same run, the same walls
- **GIVEN** the same island and seed
- **WHEN** the places are picked twice
- **THEN** the cells, the slogans and the order are the same

#### Scenario: Another island
- **GIVEN** the party is on island 4
- **THEN** no slogan and no note of this table stands there

#### Scenario: Solo, one slogan after another
- **GIVEN** one offline player on island 5 who has read one slogan this run
- **WHEN** they read a second one, and then the first again
- **THEN** the second names its mark with the short words, and the first says what it said

### Requirement: The order and the cache
When a player reads a slogan, their peer SHALL tell the host, which counts the reading only if that player is alive, standing and within `reach_tiles` of that slogan, at most one per `read_gap_s`. The host SHALL follow the party's readings: the next slogan of the note's order moves the order on, any other reading starts it over (at one if it is the order's first slogan). A reading out of order SHALL change nothing else: no meter, no item, no patrol. When the order has been read whole the host SHALL tell every peer, and a buried cache SHALL show within `cache_tiles` of the order's last slogan. It is dug as any buried cache is (the same hold, the same cost by hand, the same tool verb), once, by the host, which lays the table's contents round the hole and tells every peer. One offline player can read the note, the order and dig; in co-op any player's reading counts.

#### Scenario: Solo reads the note's order
- **GIVEN** one offline player who reads the five slogans in the note's order, standing at each
- **WHEN** the last is read
- **THEN** a cache shows within 3 tiles of that slogan

#### Scenario: Out of order is harmless
- **GIVEN** one offline player who reads the slogans backwards and then two at random
- **THEN** no cache shows, nothing is given or taken, and their health is unchanged

#### Scenario: From afar
- **GIVEN** a peer that sends a reading while its player stands 5 tiles from the slogan
- **THEN** the host counts nothing

#### Scenario: Dug once
- **GIVEN** the cache shows
- **WHEN** a player completes the dig by hand
- **THEN** 2 chavitos, 2 tins, 1 rum and 1 flare lie round the hole, the digger spent the hand cost in energy, and a second dig gives nothing

### Requirement: The libreta keeps the slogans
The libreta of the player who read a slogan SHALL keep it: one entry per slogan a run, with its mark and its words in both languages, written when the sign note is put away. When the order is read whole every peer's libreta SHALL note it once. A dead player's libreta writes nothing, as for any note.

#### Scenario: Solo reads one slogan
- **GIVEN** one offline player who opens the sign note on a slogan and closes it
- **THEN** their libreta has one new entry with that slogan's words, on that island

#### Scenario: Read twice
- **GIVEN** the same slogan read again
- **THEN** the libreta has no second entry

### Requirement: The tide band
After an island is built (handmade or generated), its tide band SHALL be worked out from its terrain alone, the same on every peer: every shallows cell within `band_tiles` (1) steps of a beach cell, except a cell that holds a pick-up, a drinking spot or a tide pool. The island generator and the built layout are not changed by the tide; players, the session and the island's `terrain` read a live copy of the ground on which the band is beach at low tide and shallows at high tide. A player standing on the band when it floods is in shallows and loses nothing.

#### Scenario: The sandbar's band
- **GIVEN** the sandbar
- **WHEN** its band is worked out twice
- **THEN** both lists are the same, every cell is shallows touching a beach cell, and none holds a pick-up, a drinking spot or a tide pool

#### Scenario: Caught on the band, solo
- **GIVEN** 1 player, offline, standing on a band cell at low tide
- **WHEN** the tide turns high
- **THEN** the cell reads as shallows, and the player's energy and morale are what they were

### Requirement: The low-tide chamber
An island whose own layout has shaded cells on rock (the cave of the reef and of El Loco's key, the coast cay's guard post, the houses of its fishing village, the lighthouse keeper's house) SHALL get an inner chamber where there is room: up to `chamber_cells` (3) joined rock cells, each 2 to 4 tiles from that shade, outside the shade, reachable on foot from the first landing cell and clear of everything that stands on the island, picked from the layout's rows and the island's place in the journey so every peer picks the same cells. At low tide the chamber is dry rock and its cache, a crevice on its first cell, can be searched with a `cache_hold_s` (4 s) hold, once: the host lays `cache_rolls` (2) different rows of `cache_loot` beside it, the same whoever searches, and every client and any later joiner sees it searched. At high tide the chamber is deep water and the cache cannot be searched. When the chamber floods, the host charges each living player standing in it: `caught_meters` (energy -12, morale -8) at once and, with chance `sweep_chance` (0.5), `sweep_units` (1) of what is in their hand, which is left as a pick-up in the chamber with the uses and the freshness it had. What is worn is on the body, not in the hand, and stays; a sealed bundle stays in the hand, since no pick-up carries what is inside. A tide mark stands on a rock cell beside the chamber and shows the waterline and the warning steps. An island with no such shade (the sandbar, a reef that drew no cave, the blue hole), and one with a ship aground ("A ship's shade is no cave"), has no chamber. All of it works for exactly 1 player offline: one player searches alone and, caught, swims out alone.

#### Scenario: Reef chambers
- **GIVEN** generated reefs at island 4 for run seeds 1 to 12
- **WHEN** each chamber is worked out
- **THEN** every reef with a cave has a chamber of 1 to 3 rock cells 2 to 4 tiles from the shade, reachable on foot, holding no pick-up, with a mark cell beside it, and a reef without a cave has none

#### Scenario: Searched only at low tide, solo
- **GIVEN** 1 player, offline, beside the crevice at high tide
- **WHEN** they hold interact for 4.5 s, then the tide turns low and they hold again
- **THEN** nothing is laid at high tide; at low tide the two rolled rows lie beside the crevice, it cannot be searched again, and nothing was sent

#### Scenario: Staying past the turn, solo
- **GIVEN** 1 player, offline, standing in the chamber at low tide with 2 rope in hand, energy and morale 80, and a sweep roll of 0
- **WHEN** the tide turns high
- **THEN** energy is 68 and morale 72, the player carries 1 rope, 1 rope lies in the chamber, and the cell under the player is deep water

#### Scenario: A client's player is caught on the host
- **GIVEN** a host and a client, the client's player in the chamber and the host's on the shore
- **WHEN** the tide turns high
- **THEN** only the client's player pays, on the host; the client's own keeper charges no one

#### Scenario: A joiner finds the cache searched
- **GIVEN** a host whose cache was searched
- **WHEN** a player joins
- **THEN** the cache is searched on the joiner's peer

#### Scenario: What was in hand floats as it was, solo
- **GIVEN** 1 player, offline, in the chamber with a machete of 2 uses or a rotten raw crab in hand, and a sweep roll of 0
- **WHEN** the tide turns high
- **THEN** the pick-up in the chamber has 2 uses, or is rotten

#### Scenario: A jaba and worn gear stay, solo
- **GIVEN** 1 player, offline, in the chamber with a tied jaba, or the worn military belt, in the selected slot, and a sweep roll of 0
- **WHEN** the tide turns high
- **THEN** they still have it, the jaba with what is inside, and nothing is left floating

### Requirement: Consumables per extra player
An island's consumables (coconuts and food pick-ups) SHALL be laid at ×(1 + 1.0 per extra living, connected player): ×2 for two, ×3 for three, ×4 for four, a full share a head (`party_tuning.tres` `consumable_per_extra_player`; it was 0.8 from tuning-pass-2 until `la-sequia`, 2026-12-12, whose thinner reefs left four careful players dead of hunger in half their runs at 0.8, and 0.6 before tuning-pass-2). This replaces the 0.6 in la-travesia "Per head"; the seep's cups, the raft's extra inputs, the rounding, the floor and the thinning by stage are unchanged. One player gets the base numbers. (Changes docs/GAME_DESIGN.md §10 "Co-op rules".)

#### Scenario: A grove of 5
- **GIVEN** a layout whose palms hold 5 coconuts
- **WHEN** it is laid for 1, 2, 3 and 4 players at stage 0
- **THEN** the palms hold 5, 10, 15 and 20

#### Scenario: Solo is untouched
- **GIVEN** a 1-player run, offline
- **WHEN** any island is laid
- **THEN** it holds what it held before this change

### Requirement: Shape families
A generated chain MAY have shape families, rows of `res://resources/island_shapes.tres`, each with a name, a turn pattern (one arc, a hook at one end, an S), a bend, the ramp stages it is dealt at, and optionally a spine of its own. The run seed SHALL shuffle a chain's families once per run. The run's islands of that chain SHALL take a family in journey order: of the families that hold at the island's stage, one the run has not had yet (the one that holds for the fewest later stages at which the journey may have the chain first, then the shuffled order); when every such family has been had, one that is not the family of the island before, while another holds. An island SHALL be generated at its stage's grid, land and zones whatever its family. A family with a spine of its own SHALL fit that spine to the stage's grid and widen the land to hold the stage's land, and its `walk_scale` SHALL lower the least walks the island is checked against. A chain with no family SHALL be generated from its stage alone. The reef cay SHALL have five families (`herradura`, `anzuelo`, `ese`, `barra`, `caracol`) such that the reefs of every run, islands 3 to 5, are of three different families, and each family is dealt to some run. The generator's report SHALL name the family. With exactly 1 player, offline, the islands are the same as for any party.

#### Scenario: Solo, the four reefs of a run
- **GIVEN** one offline player and run seed 1
- **WHEN** islands 3, 4 and 5 are generated as reefs
- **THEN** each is valid without the fallback, and the three reports name three different families

#### Scenario: Another seed, another order
- **GIVEN** run seeds 1 to 40
- **WHEN** the family of island 3 is read for each
- **THEN** it is not the same family for every seed

#### Scenario: A family holds at its stages only
- **GIVEN** a family dealt at stages 1 and 2
- **WHEN** an island at stage 4 takes its card
- **THEN** it does not take that family

#### Scenario: Every family is a valid island
- **GIVEN** each reef family at each stage it is dealt at, in each facing
- **WHEN** the island is generated
- **THEN** it passes every island check within its attempts, without the fallback

### Requirement: Facing
Each island of a chain with shape families SHALL be dealt a facing from four (as painted, mirrored east to west, turned a quarter, mirrored and turned), shuffled once per run by the run seed and dealt in turn, so two islands in a row never face the same way. A quarter turn SHALL be kept only on a grid whose short side is at least 85% of its long side and for a family that takes it. The facing SHALL NOT draw from the island's own land seed. The lee coast rule is unchanged.

#### Scenario: Two reefs in a row
- **GIVEN** any run seed
- **WHEN** the facings of islands 5 and 6 are read
- **THEN** they differ

#### Scenario: A long grid is not turned
- **GIVEN** a reef on a 128 by 96 grid dealt a quarter turn
- **WHEN** it is painted
- **THEN** it is painted along the long side

### Requirement: The same shaped reef on every peer
The family and the facing of an island SHALL be read from shipped data and the run seed alone (SHA-256 seeds, integer shuffles), never from the party, the clock or a peer's state, so the host and every client generate the same island for the same run seed and index.

#### Scenario: Twice the same
- **GIVEN** run seed 1 and island 4
- **WHEN** the island is generated twice
- **THEN** both have the same hash

### Requirement: Bigger handmade first islands
The handmade sandbar SHALL have 1,650–1,800 land cells (tide pools included) and the coast cay 1,750–1,900 (brackish lagoon included), so island 1 is smaller than island 2 and both are smaller than the first generated reef. The new land SHALL be beach, dune and brush joined to the old land, with brush patches of 8–15 cells for breaking sight, and every land cell SHALL be reachable on foot or wading. One player needs no teammate for any of it.

#### Scenario: A lone player on the bigger sandbar
- **GIVEN** a run with exactly 1 player, offline, standing on the sandbar's solo spawn
- **WHEN** paths over land and shallows are measured from that cell
- **THEN** the sandbar has more than 1,650 land cells, about 1.7 times the 998 it had, and every one of them is reachable

#### Scenario: The order of sizes
- **GIVEN** the built sandbar, the built coast cay and the first reef of a run
- **WHEN** their land cells are counted
- **THEN** the sandbar has fewer than the coast cay, and the coast cay fewer than the reef

#### Scenario: Cover on the new land
- **GIVEN** either built island
- **WHEN** its new land is read
- **THEN** it holds at least four brush patches of 8 to 15 cells each

### Requirement: Handmade islands grow without moving a feature
A handmade layout that grows SHALL add columns only at the end of its rows and rows only at the bottom, so every glyph keeps its cell: no palm, pick-up, sign, spawn, workbench, raft site, decor or point of interest moves, and the item counts stay the same. Only shallows and deep water cells beside the old shore may become land.

#### Scenario: Pinned cells stay put
- **GIVEN** the sandbar and coast cay layouts before and after they grew
- **WHEN** every cell of the old grid is compared
- **THEN** every cell that held land or a feature holds the same glyph, and the pick-up, palm and sign counts are unchanged

### Requirement: Far arms of the late reefs
Islands 5 and 6 SHALL lay extra hicaco and dry grass on their far half, each cell at least half the walk from the first landing cell to the island's farthest land. These extras SHALL come after the chain's own ambient pick-ups and SHALL never include driftwood, so a reef's raft and mend wood stays as it was. A far entry that cannot lay every unit SHALL lay those that fit rather than fail the island.

#### Scenario: A lone player walks out to the far arm
- **GIVEN** a run with exactly 1 player, offline, landing on island 6
- **WHEN** the island's pick-ups are read
- **THEN** it holds 1 to 6 hicaco, each at least 80% of the walk from the first landing cell to the farthest land ("The last reef's tour")

#### Scenario: The first reef is unchanged
- **GIVEN** island 3 of any run
- **WHEN** its pick-ups are read
- **THEN** it holds no hicaco and the same ambient pick-ups as the reef template

### Requirement: A rolled route's carrier chance
When an island's route roll picks a non-guaranteed row of its chain whose `chance` is under 1, the generator SHALL roll that chance with dice of its own, seeded by the island's route seed and the route id, so the picks themselves never move; when it fails the route SHALL NOT be offered and the roll SHALL go on among the rows left until the island's rolled count. A row with a chance of 1 is always offered when picked. Solo alternative: none needed; the raft row stays guaranteed.

#### Scenario: The ghost net is there 70% of the time
- **GIVEN** a chain of the raft (guaranteed), the turtle (chance 0.7) and the swim, rolling two routes, with the turtle picked first
- **WHEN** 400 islands are rolled
- **THEN** about 70% offer the raft and the turtle, and every other one offers the raft and the swim

### Requirement: The nailon at the landing
Every journey island from island 3 on (the reefs) SHALL lay a nailon on walkable land within 6 tiles of the landing and never within a tile of the raft's site: 1 for one player and 1 more per extra player, as a party grows. It is picked up at once, with no hold. It is laid after everything else with its own dice from the island's seed, so nothing else on the island moves, and it never comes back. The sandbar, the coast cay and the secret cay lay none.

#### Scenario: Solo finds one nailon on each reef
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** island 3 is built for seeds 1 to 5, and islands 4 to 6 for seeds 1 and 2
- **THEN** each holds exactly 1 nailon, on land a player can walk to within 6 tiles of the landing, and islands 1 and 2 hold none

#### Scenario: A party of four finds four
- **GIVEN** a reef built for four players
- **THEN** it holds 4 nailons near the landing, on 4 different cells

#### Scenario: Nothing else moves
- **WHEN** a reef is built with and without the nailon step for the same seed
- **THEN** every other pick-up, palm and terrain cell is the same

### Requirement: Unknown plants on the islands
The host SHALL lay 3 to 4 unknown plants on every journey island once it is built, and none on an off-graph island: ordinary pick-ups on dune and scrub cells a player can walk to from the landing, at least 6 steps from it and 3 tiles apart, never on a cell the layout lays a pick-up on (beach cells when there are too few). On half the islands one of them is the manchineel; the rest are drawn by spawn weight among the other unknown plants. They are rolled from the island's seed with dice of their own, on cells nothing else is laid on, so nothing else on the island moves and its hash is unchanged; what the party left on the island before SHALL count for nothing, so the same run seed grows the same plants on the same cells; they are not scaled by party size and never laid again on the same island. The numbers live in the identification data table.

#### Scenario: Solo, the sandbar has plants
- **GIVEN** one offline player arriving on the sandbar
- **WHEN** its pick-ups are laid
- **THEN** 3 or 4 unknown plants lie on its dune and scrub, each reachable on foot

#### Scenario: Nothing else moves
- **GIVEN** an island built from the same seed with and without the plants
- **WHEN** their other pick-ups are compared
- **THEN** every other pick-up lies on the same cell with the same count

#### Scenario: Not on the secret cay
- **WHEN** the party reaches the secret cay
- **THEN** no unknown plant is laid there

#### Scenario: Solo, whatever was left behind
- **GIVEN** one offline player who leaves the sandbar littered in one run and bare in another of the same seed
- **WHEN** they land on the coast cay
- **THEN** the same unknown plants stand on the same cells in both

### Requirement: Standing POIs
A POI whose data says it stands (`PoiData.stands`) SHALL keep its anchor in the island text: one `poi <id> <x> <y>` line per placed standing POI, sorted by id, after the route starts. An island with no standing POI writes no such line, so its text and hash are what they were. The parser reads the lines back and refuses a text with a malformed line or the same POI twice. The island reads them into `poi_cells` (POI id to cell) and stands each as scenery under its POI id: its look is drawn there when the art data has one, and every keeper that keeps off scenery keeps off it. A cell off the map is a problem. A standing POI's art rises some rows behind its base (its shade block, else its anchor); no pick-up SHALL lie on those cells, as wide as the base and at least 3 wide. With exactly 1 player nothing differs.

#### Scenario: A reef keeps its hash
- **GIVEN** a 1-player run with run seed 1, offline
- **WHEN** island 3 of `reef_traps` is generated
- **THEN** its text has no `poi` line and its hash is the one it had before standing POIs

#### Scenario: The lighthouse's POIs stand where they were placed
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 50 run seeds
- **WHEN** its text is written and read back
- **THEN** it has a `poi` line for each of `keepers_house`, `lighthouse_tower`, `lighthouse_well`, `lighthouse_dock` and `old_garden` at that POI's anchor, the read layout's `poi_cells` match them, each is a decor cell under its id, and the read layout's hash equals the generated one

### Requirement: POI fittings
When an island is furnished, every peer SHALL stand, in the order of the POI ids and at the same path, the service its standing POIs' data names: a well for a POI with a water item, no capacity (unlimited) and seconds per cup, named `Well_<poi id>`; a lookout for a POI with a vantage, named `Lookout_<poi id>`. A POI that names neither stands only as scenery. Adding a well or a lookout to another chain is a data change.

#### Scenario: The lighthouse's fittings
- **GIVEN** a 1-player run, offline, landed on island 4 `lighthouse_caridad`
- **WHEN** the island is furnished
- **THEN** the session holds `Well_lighthouse_well` on the well's cell and `Lookout_lighthouse_tower` on the tower's cell, and nothing for the house, the dock or the garden

### Requirement: Lighthouse key contents
Island `lighthouse_caridad` SHALL be a compact generated island (88×68 cells, 1,250–1,600 land cells, a rock shore with beach on the west lee, scrub with about a fifth of rock inside, the far end 8–24 s from the landing) holding five standing POIs: the keeper's house (the signature and the island's only shade, a 3×3 porch drawn as a house, with a coil of rope), the lighthouse tower on the rock shore, the well, the dock on the shore beside the shallows (2 driftwood, 2 rope and 2 inner tubes, and the rowboat with no oars drawn there) and the old garden (a mango tree whose 2 mangoes grow back each dawn, 2 sea grapes and an aloe). Driftwood lies on the beach (4) and on the rock shore (2), dry grass in the scrub (2). It always offers the raft and the rowboat, and rolls one or two among the Gulf Stream, the fishing boat, the dolphins and the sail. It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds.

#### Scenario: A solo lighthouse holds a raft
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pick-ups are counted
- **THEN** every island was accepted within its attempts and holds at least 6 driftwood, 2 inner tubes and 3 rope, 2 mangoes, 2 sea grapes and an aloe, and its only shaded cells are the keeper's house's 9

#### Scenario: A lone arrival reaches every place
- **GIVEN** the same islands
- **WHEN** paths over land and shallows are checked from the first landing cell
- **THEN** every POI cell, pick-up and shaded cell can be reached, and every POI's centre is inside its walk band

### Requirement: The lighthouse well
A well SHALL hold one cup while its bucket is up. Holding interact for 1 s puts that cup (the POI's water item: a well cup, 30 thirst) in the player's hands; a player with no room for it drinks it there if they are thirsty (crafting-inventory "A full bag says so"), and otherwise takes nothing and the cup stays. The bucket is up again the POI's seconds per cup (20) after the last cup was drawn. It never runs dry, the island's stage never thins it, and a party of any size draws at the same pace. The host keeps the bucket; every client hears it go up or down on each change and with the join state, and the prompt shows the seconds left while it is down; a press then does nothing. With exactly 1 player, offline, the lone player draws every cup.

#### Scenario: Solo draws at the bucket's pace
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad` with room in the player's hands
- **WHEN** the player draws from the well, draws again at once, waits 20 s and draws again
- **THEN** the first draw gives 1 well cup, the second gives none and the prompt shows the wait, and the third gives a second well cup

#### Scenario: A client sees the bucket
- **GIVEN** a host and a client on island 4 `lighthouse_caridad`, the bucket up
- **WHEN** the client draws a cup
- **THEN** the host puts the cup in the client's player's hands and both peers show the bucket down until 20 s later

### Requirement: The lighthouse lookout
Holding interact for 3 s at a lookout SHALL climb it: the climber pays the POI's harvest effects (5 energy at the lighthouse), the host finds every escape route of the island not yet found, and every peer is told who climbed. Each peer writes what is seen from the top in its own language from the journey and the run seed: with a vantage over all chain islands, every stop left on the journey with every island it may offer; with a vantage over the next island, the next stop alone; on the last island, only water. The line shows on the notice row of every player on the island. A lookout may be climbed again; a route is found once.

#### Scenario: Solo climbs the lighthouse
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad` of the shipped journey
- **WHEN** the player climbs the tower
- **THEN** the player's energy drops by 5, every route the island offers is found, and the notice row names islands 5 and 6

### Requirement: Lighthouse key threats
The lighthouse key SHALL have few threats of its own: land crabs on its beach at night (6 per beach, as on the sandbar) and a boa in the old garden (creatures-ai "The boa"); no coast guard patrol but the launch that passes at dawn (guardacostas-stealth "The six o'clock launch"), no sharks and no boss. With exactly 1 player the same rules hold.

#### Scenario: No patrol lands on the lighthouse
- **GIVEN** the content catalog
- **WHEN** the creatures whose island spawn rules match family lighthouse are listed
- **THEN** the land crab is among them and the patrol boat, the sharks and El Tigre are not

### Requirement: Mangrove ground
Mangrove and hardwood hammock SHALL be walkable ground: every keeper that walks an island (reachability, spawns, places, POI placement) walks them, and the island text has a glyph for each, written only on an island that has the terrain, so every reef keeps its text and hash. The generator's walk times count a mangrove cell at half speed (a step onto it costs twice its half-tiles) and every other walkable cell at full speed. No structure stands on mangrove unless its recipe names mangrove (none does); the small fire, the still and the rain catcher may stand on the hammock. People stand on dry ground only (sand, rock, scrub, the hammock), never in the roots, unless a spawn rule names the roots: El Chino hides there (npcs-dialogue "El Chino hides in the mangrove's roots"). With exactly 1 player nothing differs.

#### Scenario: A reef keeps its hash
- **GIVEN** a 1-player run with run seed 1, offline
- **WHEN** island 3 of `reef_traps` is generated
- **THEN** its text and hash are the ones it had before mangrove ground was walkable

#### Scenario: The roots are slow to the walk
- **GIVEN** a strip of 10 mangrove cells and a strip of 10 beach cells
- **WHEN** the generator's walk is measured along each
- **THEN** the mangrove strip takes twice the half-tiles of the beach strip

#### Scenario: No fire in the roots
- **GIVEN** a 1-player run, offline, a player on a mangrove cell holding a fire's materials
- **WHEN** they place the fire there
- **THEN** no site stands on the mangrove cell, and on the hammock and on the beach the same fire's site stands

### Requirement: The mangrove painter
The `MANGROVE_MAZE` layout rule SHALL be painted from seeded integer steps: the reef's land steps with the chain's numbers, a sand spit 3 cells wide from the lee coast cell farthest toward the lee (west on this chain), running 8–12 cells out to sea and stopping short of the edge margin, beach on the lee shore and mangrove on all other land, channels of shallow water from 2 or 3 mouths on the mangrove coast winding inland to ponds of shallow water where the ground lies lowest, and one 4-connected hardwood hammock of 30–45 cells where it lies highest, at least 3 cells from water. The island's land count after the channels and ponds are carved is its target, as a reef's is. No mangrove cell touches deep water. Every POI, pick-up and dry cell is reachable from the first landing cell on foot or wading.

#### Scenario: Mangrove only touches shallow water
- **GIVEN** island 3 of `mangrove_maze` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its terrain is read
- **THEN** every island was accepted within its attempts with no failure, no mangrove cell has a deep-water neighbour, it has wading channels, ponds of at least 12 cells, one hammock of 30–45 cells at least 3 cells from water and a beach spit on the west

#### Scenario: A lone arrival reaches every place
- **GIVEN** the same islands
- **WHEN** paths over land and shallows are checked from the first landing cell
- **THEN** every pick-up, palm and the raft site can be reached, every POI's centre (the hammock's on the hammock) is inside its walk band counted at mangrove speed, and the far end is 18–40 s away

### Requirement: Channel POIs
A POI placed `CHANNEL` SHALL anchor on a land cell beside shallow water more than 3 cells from the outer sea (a channel or a pond), and a POI placed `MANGROVE_EDGE` on a mangrove cell beside shallow water. A route's starter POI placed `CHANNEL` puts its carrier on that channel's water. With exactly 1 player nothing differs.

#### Scenario: The skiff lies in a channel
- **GIVEN** island 3 of `mangrove_maze` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** the starter POI `esquife_varado` is placed
- **THEN** its anchor is a mangrove cell beside shallow water more than 3 cells from the outer sea, and the skiff's carrier stands on shallow water beside the anchor

### Requirement: Mangrove maze contents
Island `mangrove_maze` SHALL be a generated island (104×84 cells, 1,900–2,400 land cells, the far end 18–40 s from the landing at mangrove speed) with six POIs: the sunk eco-tour boat on the roots at the water's edge (the signature: 2 tarps, 2 life vests, a rum, 2 inner tubes, 2 rope), the hardwood hammock on the hammock (2 hardwood, 2 dry grass, a rope), the crab mounds on the roots (2 raw crabs, back each night), the oyster roots (4 oysters on the mangrove's edge), the spit's palm grove and the hideout in the roots (a can of carne rusa and a plastic jug; "The mangrove's hideout"). Driftwood lies on the beach (4) and in the roots beside the water (3). It always offers the raft and the skiff, and rolls among the dolphins, the fishing boat and the board (with the rental shack). It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds. Land crabs come to its beach at night; no shark, moray, barracuda or jellyfish rule names it but the bull sharks' at the river mouth, on the keys that have it.

#### Scenario: A solo mangrove holds a raft and the skiff's parts
- **GIVEN** island 3 of `mangrove_maze` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its pick-ups are counted
- **THEN** it holds at least 6 driftwood, 2 inner tubes and 3 rope, at least 3 palms with coconuts, 4 oysters and 2 hardwood

#### Scenario: The skiff's parts are laid for a lone player
- **GIVEN** a 1-player run, offline, landed on the mangrove key
- **WHEN** the lone player gathers what the island laid for the skiff
- **THEN** they hold 6 nails, 2 resin and a fuel drum

### Requirement: Cliff ground
Cliff SHALL be walkable ground at full speed, in no shade: every keeper that walks an island (reachability, spawns, places, POI placement) walks it, and the island text has a glyph for it, written only on an island that has cliff, so every reef keeps its text and hash. People may stand on it. With exactly 1 player nothing differs.

#### Scenario: A reef keeps its hash
- **GIVEN** a 1-player run with run seed 1, offline
- **WHEN** island 3 of `reef_traps` is generated
- **THEN** its text and hash are the ones it had before cliff was walkable

### Requirement: The rock colony painter
The `BIRD_CLIFFS` layout rule SHALL be painted from seeded integer steps: the reef's land steps with the chain's numbers; cliff on the shore within 2 cells of the coast that faces away from the lee; beach within the shore width of the lee coast (beach where both apply); rock on all other land; shallows round the land except where the nearest land is cliff, which stays deep water. Cliff counts as land in every check.

#### Scenario: Cliffs drop into deep water
- **GIVEN** island 4 of `rock_colony` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its terrain is read
- **THEN** every island was accepted within its attempts with no failure, it holds only deep water, shallows, beach, rock and cliff, most of its land is rock, its cliffs lie east of its beach and within 2 tiles of the water, water that touches only cliff is deep, and water that touches only beach is shallows

### Requirement: Rocky key contents
Island `rock_colony` SHALL be a generated island (72×96 cells, its spine running north and south, 1,300–1,700 land cells, the far end 8–24 s from the landing) with five POIs: the bird colony on a cliff top (the signature: 6 bird eggs within 4 tiles, laid again each dawn), the radio cave on rock (a 3×3 shade, the island's only shade; a rope and a cloth), the cairn on a cliff top (the binoculars one cell from it; climbed for 5 energy, it finds the island's routes and names the next cay), the rain pools on rock (three stacks of 3 rain cups, laid again after a squall) and the reef's flotsam on the beach. Driftwood lies on the beach (6, back after a squall) and on rock beside the beach (2). No palm, no fresh-water source other than the pools, and no plant but the unknown ones every island of the journey has ("Unknown plants on the islands"). It always offers the raft and the binoculars-and-swim route and may roll the fishing boat. It has no growth row and no shape deal. Exactly 1 player can build a raft from what it holds. Its beach is drawn as shingle.

#### Scenario: A solo rocky key holds a raft, water and the binoculars
- **GIVEN** island 4 of `rock_colony` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its pick-ups are counted
- **THEN** it holds at least 6 driftwood, 2 inner tubes and 3 rope, 9 rain cups in three stacks, 6 bird eggs, one binoculars beside the cairn, and no palm

#### Scenario: The only shade is the cave
- **GIVEN** the same islands
- **WHEN** their shaded cells are read
- **THEN** they are the 9 cells within 1 tile of the radio cave's cell

### Requirement: The final bar painter
The `TIDAL_SANDBAR` layout rule SHALL be painted by `FinalBarPainter`: the reef's landmass steps (`ReefRingPainter.land_of`) with the chain's numbers make the land; every land cell is the chain's shore terrain (beach); water within the chain's shallows width of the land (rolled from `shallows_width_tiles` by the bands dice, Chebyshev) is shallows and the rest deep. It paints no interior, no rock, no plants and no lee. Integer maths only. An attempt whose spine is cut too short paints nothing and is rerolled, as for every painter.

#### Scenario: A bar of sand in shallow flats
- **GIVEN** `final_sandbar` and seeds 1 to 200
- **WHEN** each island is generated
- **THEN** every island generates within the attempts, its terrain holds only deep water, shallows and beach, every water cell within 6 tiles of the sand is shallows, and its land count is within the chain's `land_cells`

### Requirement: Final approach contents
The `final_sandbar` chain (family final, band final, the run's last slot) SHALL hold: the flotsam on the sand `resaca_del_banco` (always: six pieces of driftwood, nothing else at Experiencia level 0, never refilled; at a level the party's rope lies beside it, endings-progression "Experiencia levels"); the piling `el_pilote` (chance 0.5, an offshore POI carrying a sign); the raft as its only way off (the raft, the raft under sail and the raft on the Gulf Stream, all guaranteed); no palms, no drinking water, no shade, and of plants and creatures only those that come to any island so far out (the unknown plants, a crab nest, a pelican, the posts creatures-ai rolls per island). Its land is submerged at high tide and its time limit is 360 s (weather-daynight "The last tide"). Its build site holds two inner tubes, six ropes and six pieces of driftwood, each up to what the party's raft needs, when the party lands with no raft ("A kit for a landing with no raft").

#### Scenario: What the bar holds
- **GIVEN** `final_sandbar` and seeds 1 to 40
- **WHEN** each island is generated
- **THEN** each has exactly six driftwood pick-ups on beach cells and no other pick-up, no palm, no shaded cell, no drinking spot, the raft, the sail and the Gulf Stream as its only routes, and about half carry the piling (between 10 and 30 of 40)

### Requirement: Offshore POIs
A POI with the `OFFSHORE` placement SHALL anchor on a shallows cell whose Chebyshev distance to the nearest land cell is the POI's `offshore_tiles` (6 by default), reachable by the generator's walk (which crosses shallows and never deep water).

#### Scenario: The piling stands six tiles off
- **GIVEN** a final bar that carries the piling
- **WHEN** its POIs are placed
- **THEN** the piling's anchor is a shallows cell exactly 6 tiles (Chebyshev) from the nearest sand

### Requirement: A POI's sign
A POI whose data has a sign (`sign_es`, with `sign_en` and `sign_look`) SHALL put an island sign on its anchor: the layout gives the anchor cell a glyph of its own, standing for the anchor's ground, and an `IslandSignData` with the POI's lines, look and id (`poi_id`); the island's text writes it in a `sign` line, the POI's id its fifth word, and reads it back, refusing a POI id the catalog does not have. A sign that is no POI's (a layout's own, a dressing's) has no id and its line has four words, as before. An island with no such POI writes no sign line from a POI, so its text and hash are unchanged. The island's sign node carries the POI's id.

#### Scenario: The piling's board is read
- **GIVEN** a final bar with the piling
- **WHEN** the layout is built and written to text and read back
- **THEN** it has one sign on the piling's anchor with the board's lines, the look `pilote` and the POI id `el_pilote`, and the text round-trips with the same hash

#### Scenario: Other chains keep their hash
- **GIVEN** the reef, the lighthouse, the mangrove and the rocky key at their test seeds
- **WHEN** they are generated
- **THEN** none writes a sign line from a POI

#### Scenario: A dressing's sign names no POI
- **GIVEN** an island text whose `sign` line has four words, and one whose fifth word names no POI
- **WHEN** each is read back
- **THEN** the first reads a sign with no POI id and the second is refused

### Requirement: A kit for a landing with no raft
A chain SHALL be able to name a kit (`ChainData.raftless_kit`) that its island's build site holds when the party lands there with no raft standing: after a swim, a carrier's ride, a release or a raft broken at sea, and on top of the salvage when the landing took the raft apart (each item up to the larger of the two). The host puts it in the site as deposits, never past what the site asks. Every chain's kit is empty but the final bar's.

#### Scenario: Solo swims to the bar and still builds a raft
- **GIVEN** a solo player, offline, landing on a final bar with no raft
- **WHEN** the player reaches the site, whose inputs the kit has put in, and does its work
- **THEN** the site is finished and a raft stands on it

#### Scenario: Solo, the landing takes the raft apart on the bar
- **GIVEN** a solo player, offline, whose raft ends its crossing to the final bar at 20 and is worn to 0 by the landing
- **WHEN** the player reaches the site
- **THEN** the raft's inputs are all in, no work is done, and the player can finish it alone though the bar holds no rope

### Requirement: The dune key painter
The `DUNE_KEY` layout rule SHALL be painted from seeded integer steps: the reef's land steps with the chain's numbers make a long, low key with its spine running north and south; the shore within the windward width (3–4 cells) of the coast that faces away from the lee is beach; behind that beach, within the dune width (2–3 cells), the land is dune; the land within the lee width (1–2 cells) of the water anywhere else round the coast is beach; every other land cell is scrub; shallows ring the land (2–3 wide), then deep water. The windward beach is at least 3 cells deep wherever the dune stands behind it, so the dune lies beyond the surge's three rings. Dune and scrub count as land in every check. With exactly 1 player nothing differs.

#### Scenario: A beach, then the dune, then the scrub
- **GIVEN** island 5 of `storm_family` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its terrain is read
- **THEN** every island was accepted within its attempts with no failure; it holds only deep water, shallows, beach, dune and scrub; its dune lies east of its scrub and at least 4 tiles from the water; and every land cell within 3 tiles of the water is beach or scrub, never dune

### Requirement: Storm key contents
Island `storm_family` SHALL be a generated island (a long key: 64×104 cells, its spine running north and south, 1,500–1,900 land cells, the far end 10–28 s from the landing, the landing on the lee shore, out of the wind's way) with these POIs: the family's house on the lee side at least 4 tiles from the water (the signature: a 3×3 roofed room drawn as a house, Rosita standing at its door, 2 rain cups and 2 coconuts the family shares, laid again each dawn); the casuarina grove on scrub (2 hardwood and 3 dry grass, laid again after a squall); the wreck field on the windward beach (3 driftwood, 1 rope and 1 inner tube, laid again after the hurricane at three times their count); the reef's flotsam line on the beach; and, rolled at half, the sea grape thicket. The found pages a reef lays beside its empty raft (the caulking recipe, the son's photo, the uncle's watch) are laid at the wreck field instead, by the same rules, so no page is laid twice in a run. Driftwood lies on the windward beach (6, back after a squall). No palm grove, no fresh-water source other than the house's cups and the rain. It always offers the raft, the raft under sail and the family's boat (the boat only on the standard key: el-bote-amarrado), and rolls the wreck route at half. It has no growth row and no shape deal: the same island at any index. Exactly 1 player can build a raft from what it holds after the hurricane.

#### Scenario: A solo storm key holds the family and a raft's parts
- **GIVEN** island 5 of `storm_family` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its POIs and pick-ups are read
- **THEN** each holds the family's house (its 9 cells roofed, every one at least 4 tiles from the water), the casuarina grove, the wreck field and the flotsam line; at least 6 driftwood, 2 inner tubes and 3 rope; and the wreck field's pick-ups refill after the hurricane

#### Scenario: The empty raft's pages on a path with no reef
- **GIVEN** a solo run that takes the mangrove at island 3, the lighthouse at island 4 and the storm key at island 5, with Yunior travelling
- **WHEN** the storm key loads
- **THEN** the caulking recipe, the son's photo and the uncle's watch lie beside the wreck field, each once

#### Scenario: Two hundred keys
- **GIVEN** run seeds 1 to 200 at island 5
- **WHEN** each storm key is generated
- **THEN** none falls back to the fallback island (measured by hand and recorded in the change's design)

#### Scenario: Solo, across the dune
- **GIVEN** exactly 1 player, offline, on the storm key
- **WHEN** they look for the wreck field and the key's own six pieces of driftwood
- **THEN** all of them lie on the beach that the hurricane blows onto, and none on the side of the landing

### Requirement: Chain variants
A chain MAY list variants. When a run generates a chain's island, its variant SHALL be drawn from the run seed, the island's index and the chain id, weighing the chain's own weight (the standard) against each variant's weight; a weight of 0 is never drawn. Run seed 0 always gives the standard. The draw has its own dice: the island's ground, places, pick-ups and landings are the same whichever variant comes. A variant marked once a run stands as the standard on an island whose earlier stop offered the chain and drew it. With exactly 1 player, offline, the same draw holds.

#### Scenario: The same variant every time
- **GIVEN** the shipped `lighthouse_caridad` chain, island index 4 and a run seed
- **WHEN** its island is generated twice, and once more after the island cache is cleared
- **THEN** all three islands have the same variant

#### Scenario: Seed 0 is the standard
- **GIVEN** the shipped `lighthouse_caridad` chain
- **WHEN** its island is generated for run seed 0 at island index 4
- **THEN** the island has no variant: it is the standard lighthouse key

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `lighthouse_caridad` chain (standard 1.0, the dark lighthouse 0.35)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the dark lighthouse comes on 20% to 32% of them and the standard on the rest

#### Scenario: The ground does not change with the variant
- **GIVEN** a run seed whose lighthouse key draws the dark lighthouse
- **WHEN** that island is compared with the same seed's island generated with the variant left out
- **THEN** every row, pick-up, landing, standing POI and route is the same

#### Scenario: Once a run
- **GIVEN** a run whose draws give the blue hole at islands 3 and 5, with the reef offered at both
- **WHEN** the variant of island 5 is asked
- **THEN** it is the standard, and island 3 keeps the hole

### Requirement: Every peer reads the same variant
A variant island's canonical text SHALL name its variant in one `variant <id>` line, and parsing that text SHALL give back the same variant; a standard island's text, and so its island hash, stays exactly as it was before variants. A text naming a variant its chain does not list does not read. A client and a joiner build the variant from the run seed like the host, and when the host sends the island's text they read the variant from it.

#### Scenario: The text round trip
- **GIVEN** a generated dark lighthouse island
- **WHEN** its text is written and parsed back
- **THEN** the parsed island has the variant `apagado`, the same name and description, and the same island hash

#### Scenario: A standard island keeps its hash
- **GIVEN** run seeds whose lighthouse key draws the standard
- **WHEN** their islands are generated
- **THEN** their texts have no `variant` line and their hashes are the ones the island had without variants

#### Scenario: A made-up variant is refused
- **GIVEN** a dark lighthouse island's text with its variant line changed to `variant inventado`
- **WHEN** a peer parses it
- **THEN** the text does not read

### Requirement: What a chain variant changes
A chain variant SHALL change only what it lists: the island's name and description, the NPCs who do not stand on it, the standing fittings that start broken, and a line each player says on landing; and what other data names it for: a point of interest's generator that stands only on it, and found pages laid only on it. Everything else the chain gives (its POIs, routes, creatures, weather, boss and pick-ups) is the same as on the standard island. With exactly 1 player the same holds.

#### Scenario: The dark lighthouse keeps the chain's places
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island is built
- **THEN** the keeper's house, the tower, the well, the dock and the old garden stand, the house's rope lies within 3 tiles of it, the island offers its chain's routes, and the map page names the island "El faro a oscuras"

### Requirement: The dark lighthouse
The lighthouse key `lighthouse_caridad` SHALL list the variant `apagado`, the dark lighthouse, at weight 0.35 against the standard's 1.0: about one lighthouse in four (docs/ISLANDS.md "Chain variants", the lighthouse's Variant B, which gave no weight). On it Caridad does not stand in the keeper's house, which is still the island's shelter with its rope, and the well starts broken: its bucket rope has rotted and the bucket lies at the bottom. With exactly 1 player the same holds.

#### Scenario: Solo lands on the dark lighthouse
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded
- **THEN** Caridad stands nowhere on the island, the keeper's house shelters the player, and the well gives no cup when used

### Requirement: Fixing the broken well
A broken well SHALL give no water. A player with a rope in their inventory holds interact at it for 6 s to fix it: the rope is spent and the well works as the lighthouse well from then on (one cup up every 20 s, never dry). The hold SHALL go at the player's own pace (escape-routes "A repair goes at the mender's pace"): their oficio, their level of Construcción, the pliers in hand, and a companion who mends faster standing within their skill range of the well (Papo, ×2) each divide or lengthen it. A player with no rope gets nothing and keeps nothing spent. The host keeps the well broken or fixed; every client in the run hears the fix, and a joiner reads it with the join state. This changes docs/ISLANDS.md "Chain variants" ("pump broken; Papo fixes it"): any player fixes it, and Papo only shortens the hold. With exactly 1 player, offline, the lone player fixes it the same way.

#### Scenario: Solo fixes the well with the house's rope
- **GIVEN** a 1-player run, offline, on the dark lighthouse, the player carrying the rope from the keeper's house
- **WHEN** the player holds interact at the well for 6 s, then draws
- **THEN** the rope is gone from the inventory, the well is fixed, and the draw gives 1 well cup

#### Scenario: No rope, no fix
- **GIVEN** a player on the dark lighthouse with no rope
- **WHEN** the player holds interact at the broken well for 6 s
- **THEN** the well stays broken and the player's inventory is unchanged

#### Scenario: Papo shortens the hold
- **GIVEN** a player with a rope at the broken well and Papo, a companion with REPAIR_SPEED ×2, standing within his skill range of it
- **WHEN** the player holds interact
- **THEN** the hold takes 3 s

#### Scenario: A client fixes the well
- **GIVEN** a host and a client on the dark lighthouse, the client carrying a rope
- **WHEN** the client fixes the well
- **THEN** the host spends the client's rope and both peers show the well fixed with its bucket up

#### Scenario: A joiner finds it fixed
- **GIVEN** a host who fixed the well on the dark lighthouse
- **WHEN** a client joins the run on that island
- **THEN** the joiner's well is fixed and shows the host's bucket

#### Scenario: Solo, a Mecánico and a Médico
- **GIVEN** one offline player with a rope at the broken well, with no level of Construcción and nothing in hand
- **WHEN** they are a Mecánico, and then a Médico
- **THEN** the hold takes 3 s for the one and 8 s for the other

### Requirement: A starter the island already stands
When a route's starter POI is one the island has already placed (a guaranteed standing POI such as the lighthouse's dock), the generator SHALL start the route at that POI's cell and place no second copy: no cells are taken and nothing is laid again. The island text SHALL name the start, and the island SHALL draw the POI once and list it once for the creatures' posts. With exactly 1 player nothing differs.

#### Scenario: The dock is the rowboat's start
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 200 run seeds
- **WHEN** the island is generated
- **THEN** every island was accepted within its attempts, the rowboat's start is the dock's cell, the island holds one dock with its 2 driftwood, 2 rope and 2 inner tubes, and its decor draws the dock once

#### Scenario: The text round trip keeps one dock
- **GIVEN** a generated lighthouse island
- **WHEN** its text is written and read back
- **THEN** the start and the standing POI both name the dock's cell, and the read island draws one dock there

#### Scenario: A starter the island has not placed is placed as before
- **GIVEN** island 3 of `mangrove_maze` for the same seeds
- **WHEN** the island is generated
- **THEN** the skiff's starter `esquife_varado` is placed by the usual rules, as it was before this change

### Requirement: A chain variant's own generation
A chain variant MAY name its own signature POI and walk bands for its own POIs. On an island that draws such a variant, the generator SHALL place the variant's signature POI in place of the chain's (first, and required, as the chain's would be) and check it against the variant's walk band; every other POI, the ground rule, the island's size at its ramp stage, its shape, the landing, the routes and the creatures' spawn rules stay the chain's, and the island keeps its chain id. The variant applies after the ramp stage, so a chain's growth rows cannot drop it, and before the shape, so the shape family scales its walk band as it scales the chain's. The draw is the one the chain variants already make (its own dice), so which variant an island gets does not change. A standard island is generated exactly as before: its rows, places, text and island hash do not change. A variant that names no signature POI changes nothing about the generation. With exactly 1 player, offline, the same island is generated.

#### Scenario: The quarry stands where the colony would
- **GIVEN** the shipped `rock_colony` chain and a run seed whose island 4 draws the quarry
- **WHEN** the island is generated
- **THEN** it has the POI `cantera` and no `colonia_de_aves`, and its radio cave, cairn, rock pools and flotsam line stand as on a standard rocky key

#### Scenario: A standard rocky key is unchanged
- **GIVEN** run seeds whose island 4 draws the standard rocky key
- **WHEN** their islands are generated
- **THEN** each has the bird colony, no `variant` line, and the same text and island hash as before variants could change the generation

#### Scenario: The quarry generates without the fallback
- **GIVEN** the shipped `rock_colony` chain with the quarry pinned
- **WHEN** island 4 is generated for 200 run seeds
- **THEN** none uses the chain's fallback island and every one passes its checks, the quarry inside its walk band from the landing

### Requirement: The quarry
The rocky key (`rock_colony`) SHALL list the variant `cantera` (the quarry) with weight 0.5 against the standard's 1.0, about one rocky key in three. It is named "La cantera" ("The quarry"), and each player says so on landing (ui-shell "The way to the place"). Its signature POI is the old quarry with its flooded pit in the bird colony's place: no gulls roost on the rock and no eggs are laid. Four to six scorpions stand among the loose stones within 5 tiles of it. The same with exactly 1 player, offline.

#### Scenario: Solo, landing on the quarry
- **GIVEN** exactly one offline player whose run's rocky key draws the quarry
- **WHEN** they land on it
- **THEN** the map page names it "La cantera", their player says the quarry's line once, the quarry stands with its pit, and no gull colony roosts on the rock

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `rock_colony` chain (standard 1.0, the quarry 0.5)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the quarry comes on 25% to 42% of them and the standard on the rest

### Requirement: The quarry's flooded pit
The quarry's pit SHALL hold 20 cups of fresh water (rain cups), drawn at the pit itself, not lying as a pick-up. A player who holds interact at the pit for 1 s takes one cup into their inventory (one with no room drinks it on the spot when thirsty, crafting-inventory "A full bag says so", and otherwise takes nothing and the cup stays), and can draw the next at once. After the 20th cup the pit is dry for the rest of the stay: it looks dry, its prompt says no water is left, and a press takes nothing; no squall fills it again. The 20 cups are the party's, shared, whatever its size, and the island's ramp stage does not thin them. The host keeps the cups left; every client in the run sees each draw and the dry pit, and a joiner reads the cups left with the join state. A lone player draws the same 20 cups.

#### Scenario: Solo, twenty cups and dry
- **GIVEN** exactly one offline player at the quarry's pit with room for every cup
- **WHEN** they draw 21 times
- **THEN** they hold 20 rain cups, the 21st press takes nothing, the pit looks dry and its prompt says no water is left

#### Scenario: A client sees the pit go dry
- **GIVEN** a host and a client on the quarry, the pit with 1 cup left
- **WHEN** the client's player draws it
- **THEN** the host and the client both see the pit dry and the client's player holds the cup

#### Scenario: A joiner reads a dry pit
- **GIVEN** a quarry whose pit the party has drawn dry
- **WHEN** a player joins the run on that island
- **THEN** the joiner's pit is dry and a press there takes nothing

### Requirement: A chain variant's own POIs and routes
A chain variant MAY list POIs and route rows of its own and the number of routes its islands offer, and MAY name route rows of the chain its islands leave out (`absent_route_ids`: the family's boat on the hotel, whose family is not there). On an island that draws it, the generator SHALL place the variant's POIs as well as the chain's, each required and checked against its walk band as a guaranteed POI is; the rows it names are taken out of the chain's table, its own route rows join that table and its route count replaces the chain's. Everything else is the chain's, and the variant draw is unchanged. A standard island is generated exactly as before. Solo: the same island.

#### Scenario: The resort's own POIs and routes are generated
- **GIVEN** the shipped `storm_family` chain and a run seed whose island 5 draws the hotel
- **WHEN** the island is generated
- **THEN** it holds the pool and the generator shed besides the chain's guaranteed POIs, and its route table holds the almendrón and the board besides the raft, the tarp sail and the wreck route, and not the family's boat

#### Scenario: A standard storm key is unchanged
- **GIVEN** run seeds whose island 5 draws the standard storm key
- **WHEN** their islands are generated
- **THEN** each has the family's house, no `variant` line, and the same text and island hash as the island generated with no variant at all

### Requirement: The half-built hotel
The storm key (`storm_family`) SHALL list the variant `hotel` with weight 0.5 against the standard's 1.0, so about one storm key in three is the half-built hotel, "El hotel a medio hacer" ("The half-built hotel"). Its signature POI is the hotel's concrete shell in place of the family's house: a 3×3 roofed floor on the lee side at least 4 tiles from the water that shelters from the hurricane, the wind and lightning as the house does, with no bed, cups or coconuts. Solo: the same.

#### Scenario: Solo, the hurricane under the hotel's roof
- **GIVEN** exactly one offline player standing under the hotel's roof when the hurricane comes in
- **WHEN** it blows
- **THEN** the wind neither pushes nor hurts them, and no lightning strikes them

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `storm_family` chain (standard 1.0, the hotel 0.5)
- **WHEN** the variant is drawn at island index 5 for run seeds 1 to 400
- **THEN** the hotel comes on 25% to 42% of them and the standard on the rest

### Requirement: What the hotel holds instead of the family
On the hotel Rosita and her family SHALL NOT stand, so the weather window's countdown and each player's own warning line tell the storm. Its own POIs are the old swimming pool and the generator shed (2 to 4 55-gallon drums, 1 or 2 fuel jugs and, half the time, a botija: la-botija, as `docs/ISLANDS.md` §7's escape routes give it). It offers 3 to 4 routes: the raft and the tarp sail always, Papo's launch at half as on the standard, and the almendrón (weight 0.8) and the board (1.0) rolled. The family's boat is not offered: the family is not there. The rest is the standard's. Exactly 1 player can still build a raft.

#### Scenario: Solo, landing at the hotel
- **GIVEN** exactly one offline player whose run's storm key draws the hotel
- **WHEN** they land on it
- **THEN** the map page names it "El hotel a medio hacer", their player says the hotel's line once, the hotel's shell, the pool and the generator shed stand, and Rosita is not on the island

#### Scenario: The hotel generates without the fallback
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 40
- **THEN** none uses the chain's fallback island, every one holds the shell, the pool and the generator shed inside their walk bands, and each offers 3 or 4 routes with the raft and the tarp sail among them (2, only when a rolled route's starter finds no place) and never the family's boat

#### Scenario: The shed's botija comes half the time
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 80
- **THEN** the generator shed holds a botija on 30% to 70% of them, and never more than one

### Requirement: The resort's pool
The hotel's swimming pool SHALL be a fresh-water source drawn at the pool itself, not lying as a pick-up. A player who holds interact at the pool for 1 s takes one cup of pool water into their inventory (a player with no room takes nothing), and can draw the next at once. It never runs dry, the island's ramp stage does not thin it, and a party draws at the same pace as a lone player. Every client in the run sees each draw. A lone player draws from it as a party does.

#### Scenario: Solo, scooping the pool
- **GIVEN** exactly one offline player at the pool with room in their bag for 3 cups
- **WHEN** they hold interact for 1 s four times in a row
- **THEN** they hold 3 cups of pool water, the fourth press took nothing, and the pool is as it was

#### Scenario: A client scoops the pool
- **GIVEN** a host and a client at the hotel
- **WHEN** the client's player draws from the pool
- **THEN** the cup of pool water is in the client's player's bag on the host and the client

### Requirement: A handmade island's variants
A handmade island MAY list variants as a chain does, each with a weight against the island's own (the standard's) weight, and a variant MAY be drawn whole: a second hand-drawn layout that stands in the island's place. The variant SHALL be drawn per visit by the same raffle as a chain's variants, on dice of its own seeded by the run seed, the island's index and the island's id, so every peer draws the same one; run seed 0 always gives the standard, and a test may pin an island's variant as it pins a chain's. The drawn layout keeps the island's id, so everything that reads the island by id (the journey, spawn rules, parajes, route starts, the history) reads it as the same island, and it is then dressed with the island's parajes as the standard is. A dressed island's text SHALL name its variant, so a client whose own island differs builds the host's island, variant included, from the text alone. A standard island, drawn or dressed, keeps exactly the text and island hash it had before any variant could be listed. An island's variant names it, keeps NPCs away and gives the landing line as a chain variant does. With exactly 1 player, offline, the same island is drawn.

#### Scenario: The village is drawn on a run seed
- **GIVEN** the shipped coast cay and a run seed whose island 2 draws the village
- **WHEN** island 2 is resolved
- **THEN** its layout is the village's under the id `coast_cay`, its variant is `caserio`, and its dressed text names the variant

#### Scenario: A standard coast cay is unchanged
- **GIVEN** run seeds 1 to 40 whose island 2 draws the standard coast cay
- **WHEN** each is resolved with the shipped coast cay and with a copy that lists no variant
- **THEN** both give the same text and the same island hash

#### Scenario: A client builds the host's village from its text
- **GIVEN** the dressed text of a village drawn for a run seed
- **WHEN** a client builds the island from that text
- **THEN** its layout's rows, pick-ups, signs and variant are the host's, and its hash is the host's

#### Scenario: Run seed 0 is the standard
- **GIVEN** the shipped coast cay and no pin
- **WHEN** island 2 is resolved for run seed 0
- **THEN** it is the coast cay as drawn, with no variant

### Requirement: A building over each roof
When the island's shelter art stands a building over its roofed cells, the island scene SHALL stand one building over each separate block of those cells (cells joined side to side or corner to corner), each centred on its own block with its origin on the block's back edge, so an island with several roofs shows several buildings. An island with one block shows one building, as before. Drawing only: what shelters a player does not change. With exactly 1 player nothing differs.

#### Scenario: Three houses in the village
- **GIVEN** the village's layout
- **WHEN** the island scene is built
- **THEN** it stands three fishermen's houses, one over each house's roof

#### Scenario: One post on the bunker
- **GIVEN** the standard coast cay's layout
- **WHEN** the island scene is built
- **THEN** it stands one watch post over the post's block, where it stood before

### Requirement: The fishing village
The coast cay SHALL list the variant `caserio` with weight 0.5 against the standard's 1.0, so about one coast cay in three is the fishing village (`docs/ISLANDS.md` "Chain variants", coast cay Variant B). It is drawn whole: the coast cay's own coast, lagoon, dunes, landing, workbench, raft site, palms, aloe, rope cache, flotsam line, driftwood and dry grass, with the observation post gone from the rocky point and the village standing there instead. The village is three fishermen's houses down the point, each a 3×3 roof (the island's only shade, its shelter and its hiding places), each with a wall slogan that has a reply written under it and a grapefruit that comes back each dawn; between them they hold 2 bicycle tubes, 2 55-gallon drums, the signal mirror and, in the third house with the drums, a botija (la-botija: always, since a drawn island lays what it draws; `docs/ISLANDS.md` §2's fishermen's houses gave it 30%, and the village itself comes on about one coast cay in three), and in the middle house the VHF handset (el-canal-68). The rusted well among the houses is a drinking spot with the lagoon's brackish water. The dock on the bay holds a fuel jug. Behind the houses, on the point's east shore, lie the almendrón's parts (pliers, the propeller, 6 nails, 2 drums and 2 rope). Its routes are the raft (guaranteed), Ramón's cove (rolled at 0.4, as on the standard) and the almendrón (rolled at 0.6; offered, its car waits on the water beside its parts). The island is named "El caserío" ("The fishing village") with its own description, and each player says one line on landing. Tania, whose story is the post, does not stand on it. Counts are fixed, not scaled by party size, and exactly 1 player can build the raft from what it holds.

#### Scenario: Solo, landing in the village
- **GIVEN** exactly one offline player whose run's coast cay draws the village
- **WHEN** they land on it
- **THEN** the map page names it "El caserío", their player says the village's line once, three houses stand on the rocky point, no observation post stands, and Tania is not on the island

#### Scenario: The village loads
- **GIVEN** the village's layout
- **WHEN** the island is built
- **THEN** it has 5 palms holding 10 coconuts, its pick-ups are 3 grapefruit, 2 bicycle tubes, 2 drums, 1 mirror, 1 botija and 1 VHF handset in the houses, 1 fuel jug on the dock, the pliers, the propeller, 6 nails, 2 drums and 2 rope behind the houses, 4 aloe, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood and 2 dry grass by the workbench; it has 4 signs (three slogans in the houses and the crossed sticks), two drinking spots (the lagoon and the well), one raft build site, and the houses' cells are its only shaded cells

#### Scenario: Solo, drinking at the well
- **GIVEN** one offline player at the village's well at thirst 50 with thirst drain stopped
- **WHEN** they hold interact there for 2 s
- **THEN** their thirst is 60 at once and 55 thirty seconds later, as at the lagoon

#### Scenario: Solo, the grapefruit comes back
- **GIVEN** one offline player who took the grapefruit from a house in the village
- **WHEN** the next dawn comes
- **THEN** a grapefruit lies in that house again

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped coast cay (standard 1.0, the village 0.5)
- **WHEN** the variant is drawn at island index 2 for run seeds 1 to 400
- **THEN** the village comes on 25% to 42% of them and the standard on the rest

#### Scenario: The almendrón rolls in the village
- **GIVEN** the village drawn for run seeds 1 to 200
- **WHEN** each island's routes are rolled
- **THEN** every one offers the raft, and the almendrón is offered on 45% to 75% of them

### Requirement: The twin bars
The sandbar SHALL list the variant `gemelos` with weight 0.5 against the standard's 1.0, so about one run in three starts on the twin bars (`docs/ISLANDS.md` "Chain variants", sandbar Variant B). It is drawn whole, as a handmade island's variant is ("A handmade island's variants"): two bars of beach, dune and brush with 1,650–1,800 land cells between them (tide pools included), at least four brush patches of 8–15 cells, and a channel of shallows 4 to 6 cells wide between them, open to deep water at both ends.
- **The north bar** holds the ruined hut with its shade, workbench and loot (1 tarp, 2 driftwood, 1 knife, 2 rope), the hut note just south of it, 3 palms and the solo spawn point within 4 tiles of the hut.
- **The south bar** holds the flotsam line on its beach facing the channel (2 inner tubes, 3 plastic jugs, 1 rope, refreshed after a squall), the raft build site on that beach, the 3 tide pools and 3 palms.
- **Both bars** hold 6 driftwood on the beaches (refreshed after a squall) and 3 dry grass on the dunes. The 6 palms hold 7 coconuts for one player, scaled for a party by the per-head rule.
- **The ford.** At one place the channel narrows to exactly 2 cells of shallows between beaches, so the low tide's band uncovers both and the bars join by dry ground while the tide is out. Elsewhere, and at the ford at high tide, crossing is a swim. A sign on the ford's north bank tells it.
- **Stingrays.** Four stingrays (`raya`) stand on the layout's own cells in the channel's shallows, each at least 2 cells from any land cell and at least 4 cells from either ford cell, with the stingray's own sting and counters.
- **Starts.** The co-op spawn points 1 and 3 are on the north bar and 2 and 4 on the south bar, each on sand, each 20–30 tiles from the next in join order, so a party of two starts one on each bar.
- **Routes and dressing** are the crescent's: the raft and the binoculars swim, Ramón's boat rolled at 0.3, and the crescent's parajes rules.

The island is named "Los bancos gemelos" ("The twin sandbars") with its own description, and each player says one line when the run starts there. Counts are fixed, not scaled by party size, apart from the coconuts. Every pick-up, palm, tide pool, the workbench and the raft build site can be reached on foot or wading from every spawn point, so exactly 1 player, offline, can build the raft alone.

#### Scenario: Solo, starting on the twin bars
- **GIVEN** exactly one offline player whose run's island 1 draws the twin bars
- **WHEN** the run starts
- **THEN** the map page names it "Los bancos gemelos", their player says the twin bars' line once, they stand within 4 tiles of the hut on the north bar, and the inner tubes and the raft build site are on the south bar

#### Scenario: The twin bars load
- **GIVEN** the twin bars' layout
- **WHEN** the island is built
- **THEN** it has 1,650–1,800 land cells, 6 palms holding 7 coconuts, one workbench, the hut's cells are the only shaded cells, its pick-ups are 1 tarp, 2 driftwood, 1 knife and 2 rope in the hut, 2 inner tubes, 3 plastic jugs and 1 rope on the flotsam line, 6 driftwood on the beaches and 3 dry grass on the dunes, it has 2 signs, 3 tide pools, one raft build site and 4 stingray posts, and every land cell, palm, pick-up, tide pool, the workbench and the raft build site is reachable over land and shallows from every spawn point

#### Scenario: The ford dries at low tide
- **GIVEN** the built twin bars
- **WHEN** the tide's band is worked out
- **THEN** both ford cells are in the band, so at low tide a walk from the solo spawn point to the raft build site over land alone exists, and with the band under water it does not

#### Scenario: The stingrays keep their cells
- **GIVEN** the built twin bars
- **WHEN** the stingray posts are read
- **THEN** there are 4, each on shallows, at least 2 cells from any land cell and at least 4 cells from either ford cell, so no low tide uncovers one

#### Scenario: Solo, a stingray in the channel
- **GIVEN** one offline player on the twin bars at high tide, not crouching and without sandals, at 100 health
- **WHEN** they swim onto a stingray's cell
- **THEN** the stingray stings them and their health drops, and a player who crosses the same cell crouching is not stung

#### Scenario: A duo starts on different bars
- **GIVEN** a host and a client whose run's island 1 draws the twin bars
- **WHEN** the run starts
- **THEN** one stands on the north bar and the other on the south bar, 20–30 tiles apart, and both see the same island

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped sandbar (standard 1.0, the twin bars 0.5)
- **WHEN** the variant is drawn at island index 0 for run seeds 1 to 400
- **THEN** the twin bars come on 25% to 42% of them and the standard on the rest

#### Scenario: A standard sandbar is unchanged
- **GIVEN** run seeds 1 to 40 whose island 1 draws the standard sandbar
- **WHEN** each is resolved with the shipped sandbar and with a copy that lists no variant
- **THEN** both give the same text and the same island hash

#### Scenario: A copy of the sandbar draws as the sandbar
- **GIVEN** a copy of the shipped sandbar made under another id
- **WHEN** its variant is drawn for run seeds 1 to 40, and again with the sandbar pinned to the crescent
- **THEN** it draws what the sandbar draws on every seed, and the crescent under the pin

### Requirement: A chain variant's generation overrides
A chain variant MAY set fields of the generator's copy of its chain by name (`generation_overrides`), after its own signature POI, POIs and routes are applied. Any field may be set: its layout rule (so another painter draws the island), its size, its land, its landing and its walk bands. The island keeps the chain's id, family, routes table (with the variant's rows), run fields and everything the variant does not list. A key that names no field of `ChainData`, or a value whose type differs from the field's, SHALL be reported by the content check. A standard island, and a variant with no overrides, are generated exactly as before: same text, same island hash. With exactly 1 player, offline, the same island is generated.

#### Scenario: An override reaches the generator
- **GIVEN** a chain variant whose overrides set `layout_rule` to `BUOY` and `land_cells` to (29, 45)
- **WHEN** the generator's copy of the chain is made for an island that drew it
- **THEN** the copy's layout rule is `BUOY`, its land cells are (29, 45), and its id is the chain's

#### Scenario: A wrong override is reported
- **GIVEN** a chain variant whose overrides name a key `land_cels`, or give `land_cells` a float
- **WHEN** the content is checked
- **THEN** each is reported as a problem of the chain

#### Scenario: A standard final bar is unchanged
- **GIVEN** run seeds whose island 6 draws the standard final bar
- **WHEN** their islands are generated
- **THEN** each has no `variant` line and the same text and island hash as before a variant could set overrides

### Requirement: The landing terrain
A chain SHALL name the terrain its party lands on and its raft site stands on (`landing_terrain`, beach unless a chain says otherwise). The generator places the landing on cells of that terrain beside shallows on the lee coast, and the raft site on a cell of it in the raft's walk band (beside the shallows when the chain says so, `raft_site_beside_water`). The island's text gives the landing and raft site that terrain. The validator checks the landing against it. Every shipped chain keeps beach and its raft site's rule, so its islands are generated exactly as before.

#### Scenario: Every shipped chain still lands on beach
- **GIVEN** every shipped chain
- **WHEN** its `landing_terrain` is read
- **THEN** it is beach, and the islands of run seeds 1 to 40 keep their text and island hash

### Requirement: The steel deck
`STEEL_DECK` SHALL be a terrain kind appended to the terrain list, so every saved terrain number stays the same. It is dry, walkable land and not water: a body walks on it and never swims there, a POI may stand on it, an NPC may stand on it, and a fire may be lit on it. Nothing grows on it and nothing is dug there. In an island's text it has a glyph of its own.

#### Scenario: Solo, walking the deck
- **GIVEN** exactly one offline player on a cell of steel deck
- **WHEN** they walk across the deck
- **THEN** they walk, never swim, and their meters run as on any dry land

### Requirement: The buoy painter
The layout rule `BUOY` SHALL be painted by a painter of its own: a disc of steel deck whose cell count lies in the chain's `land_cells`, centred within 3 tiles of the grid's middle, a skirt of shallows `shallows_width_tiles` wide round it, and deep water everywhere else. The coast facing the chain's lee is where the party lands. It uses integer maths only, from the island's own dice, so every peer paints the same buoy.

#### Scenario: A buoy is a disc in deep water
- **GIVEN** the buoy's overrides and run seeds 1 to 200
- **WHEN** the BUOY painter paints island 6
- **THEN** each island has between 29 and 45 deck cells in one body, every other cell within 1 tile of the deck is shallows, and every cell farther out is deep water

### Requirement: The buoy
The final approach (`final_sandbar`) SHALL list the variant `boya` with weight 0.5 against the standard's 1.0, so about one final island in three is the buoy (`docs/ISLANDS.md` "Chain variants", final approach Variant B). The island is named "La boya" ("The buoy") with its own description, and each player says one line on landing. It is painted by the BUOY painter: a deck of 29 to 45 cells in open water, with the landing on the deck's lee edge and the raft site on the deck's rim, a few steps from the landing, so the raft's work point is never the mast's cell. Its signature POI is the buoy's mast in the middle of the deck (at least 3 tiles from the water): a sign that shows the fisherman's VHF channel painted on it. Its own POI is the buoy's wrack: 6 driftwood caught on the deck, never refilled. No piling stands there. Its routes (the raft, the tarp sail and the Gulf Stream), its kit for a party with no raft, its time limit and its last tide are the chain's. It is the same at any index. Exactly 1 player can still leave it on the raft they brought, or on the kit's raft finished with the wrack's sticks.

#### Scenario: Solo, landing on the buoy
- **GIVEN** exactly one offline player whose run's final island draws the buoy
- **WHEN** they land on it
- **THEN** the map page names it "La boya", their player says the buoy's line once, they stand on the deck, the mast stands in the middle of the deck and reads the painted channel, and six driftwood lie on the deck

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `final_sandbar` chain (standard 1.0, the buoy 0.5)
- **WHEN** the variant is drawn at the final island's index for run seeds 1 to 400
- **THEN** the buoy comes on 25% to 42% of them and the standard on the rest

#### Scenario: The buoy generates without the fallback
- **GIVEN** the shipped `final_sandbar` chain with the buoy pinned
- **WHEN** the final island is generated for run seeds 1 to 200
- **THEN** none uses the chain's fallback island, every one has the mast and the wrack inside their walk bands, no piling, and the raft, the tarp sail and the Gulf Stream as its routes

#### Scenario: Ramón waits on the deck
- **GIVEN** a run in which Ramón waits on the journey's last island and the final island draws the buoy
- **WHEN** the island is built
- **THEN** Ramón stands on a cell of the deck

### Requirement: The river painter
The `RIVER_MOUTH` layout rule SHALL be painted from seeded integer steps: the mangrove painter's land, spit, lee beach, mangrove and hardwood hammock; then one river of brackish water 2 to 4 cells wide (4 at its mouth), from a mouth on the far half of the mangrove coast down the ground to within 6 cells of the hammock; then shallow ponds with what is left, as on the maze. No mangrove cell touches deep water. Brackish water is swum, so every POI, pick-up and dry cell SHALL be reachable from the landing over land and shallows. Every peer paints the same island.

#### Scenario: A river from the sea to the hammock
- **GIVEN** the mangrove chain with its river mouth's overrides, for a 1-player run, for each of run seeds 1 to 200
- **WHEN** island 3 is generated
- **THEN** none uses the chain's fallback island, each has one body of brackish water that meets the sea at its mouth and comes within 6 cells of the hammock, no brackish cell lies within 2 cells of the hammock, the land count is inside the chain's land cells, no mangrove cell has a deep-water neighbour, and the spit lies on the west

#### Scenario: A lone arrival never has to swim the river
- **GIVEN** the same islands
- **WHEN** paths over land and shallows only are checked from the first landing cell
- **THEN** every pick-up, palm, POI anchor and the raft site can be reached, and every POI's centre is inside its walk band counted at mangrove speed

### Requirement: Brackish water's edge
A POI placed `LAGOON_EDGE` SHALL anchor on a land cell orthogonally beside brackish water. A POI placed `CHANNEL` anchors on a land cell beside shallow or brackish water more than 3 cells from the outer sea, and a route's starter POI placed there puts its carrier on that water. A POI placed `MANGROVE_EDGE` keeps to mangrove beside shallow water. An island with no brackish water places these POIs exactly as before, so the maze and every other island keep their text and hash. With exactly 1 player nothing differs.

#### Scenario: The skiff lies by the river
- **GIVEN** island 3 of the mangrove chain with the river mouth pinned, generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** the starter POI `esquife_varado` is placed
- **THEN** its anchor is a land cell beside shallow or brackish water more than 3 cells from the outer sea, and the skiff's carrier stands on that water beside the anchor

#### Scenario: A maze keeps its hash
- **GIVEN** run seeds 1 to 40 whose island 3 is the mangrove maze
- **WHEN** their islands are generated
- **THEN** each has the same text and island hash as before brackish water could take a POI

### Requirement: The river mouth
The mangrove chain (`mangrove_maze`) SHALL list the variant `rio` with weight 0.5 against the standard's 1.0, so about one mangrove key in three is the river mouth (`docs/ISLANDS.md` "Chain variants", mangrove Variant B). The island is named "La desembocadura" ("The river mouth") with its own description, and each player says one line on landing. Its overrides set the layout rule to `RIVER_MOUTH`; its size, land, spit, beach, routes, guaranteed POIs, pick-ups and creature rules are the chain's. Its signature POI is the passenger launch, run aground on the river's bank (`LAGOON_EDGE`, 10–45 s from the landing at mangrove speed) in place of the eco-tour boat, holding 3 life vests, 2 inner tubes, 2 rope, a tarp and 2 driftwood. Two bull sharks lie in the river's brackish water within 12 tiles of the launch; their posts roll after every other post rule, so no other island's creatures move, and the maze (which has no launch) has none. Exactly 1 player can build a raft from what it holds and reach every POI without swimming.

#### Scenario: Solo, landing at the river mouth
- **GIVEN** exactly one offline player whose next island is the mangrove key and draws the river mouth
- **WHEN** they land on it
- **THEN** the map page names it "La desembocadura", their player says the river's line once, the launch stands on the river's bank with its 3 life vests, 2 inner tubes, 2 rope, a tarp and 2 driftwood, and two bull sharks lie in the river

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `mangrove_maze` chain (standard 1.0, the river mouth 0.5)
- **WHEN** the variant is drawn at island 3's index for run seeds 1 to 400
- **THEN** the river mouth comes on 25% to 42% of them and the maze on the rest

#### Scenario: A solo river mouth holds a raft and the skiff's parts
- **GIVEN** island 3 of `mangrove_maze` with the river mouth pinned, generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its pick-ups are counted
- **THEN** it holds at least 6 driftwood, 2 inner tubes and 3 rope, at least 3 palms with coconuts, 4 oysters and 2 hardwood, and the raft and the skiff are among its routes

### Requirement: A carrier waits by its starter
The almendrón's beached car SHALL be laid by the island generator's starter stage as the route's start, and its carrier SHALL wait on the shore water cell nearest that start (the beached car's anchor, with its parts under it), placed before the other sightings; any other SIGHTING carrier with no start stays by the raft site (the solo spawn without one). When the car fits nowhere the island SHALL NOT offer the almendrón (its row's starter is required). The same layout gives the same cell on every peer.

#### Scenario: Solo finds the car by its parts
- **GIVEN** a 1-player run on a reef that rolled the almendrón
- **WHEN** the island is furnished
- **THEN** the layout's start for the almendrón is the beached car, and the car waits on the water within 8 tiles of it, by the pliers, the propeller and the nails under its chassis

### Requirement: The hole painter
The `BLUE_HOLE` layout rule SHALL be painted from seeded integer steps: the reef painter's land, rock shore, lee beach and interior (`docs/ISLANDS.md` reef chain), with the rank cut taking the hole's cells more; then one round hole cut where the land is widest: a land cell at least 7 cells (Chebyshev) from the sea is its middle, every cell within 3 of the middle (squared distance at most 12) is deep water, every other cell beside one of those (8 ways) is brackish water, and every land cell beside the brackish ring is limestone rock. The hole joins no other water, and nothing from the sea is put in it (see creatures-ai "Water shut in by land is no one's sea"). An attempt with no land cell 7 cells from the sea paints nothing and is drawn again. Every POI, pick-up and dry cell SHALL be reachable from the landing over land and shallows. Every peer paints the same island.

#### Scenario: A hole in the middle of the cay
- **GIVEN** the reef chain with its blue hole's overrides, for a 1-player run, for each of run seeds 1 to 200
- **WHEN** island 4 is generated
- **THEN** none uses the chain's fallback island, each has exactly one body of water that does not reach the grid's edge, made of a deep disc of 37 cells ringed by brackish water one cell wide, with no deep cell beside a land cell, every land cell beside the ring is rock, and the land count is inside the chain's land cells

#### Scenario: Nothing has to be swum
- **GIVEN** the same islands
- **WHEN** paths over land and shallows only are checked from the first landing cell
- **THEN** every pick-up, palm, POI anchor and the raft site can be reached, and every POI's centre is inside its walk band

### Requirement: The blue hole
The reef chain (`reef_traps`) SHALL list the variant `hoyo` with the standard's weight and once a run, so a run meets it on one reef at most (`docs/ISLANDS.md` "Chain variants", reef Variant B). The island is named "El hoyo azul" ("The blue hole") with its own description, and each player says one line on landing. Its signature POI is the hole (`hoyo_azul`), placed first, and its overrides set the layout rule to `BLUE_HOLE`, the guaranteed POIs to the lobster traps (with the NPCs who stand there), the flotsam line, the palm grove and the empty raft, the rolled zones to the sea grape alone and the POI count to 5–6: on no stage of the reef's growth is the limestone cave built, so the island has no cave shade, no seep and no low-tide chamber. Its size and growth, routes, pick-ups and creature rules are the chain's. The hole's POI anchors on its rim (`LAGOON_EDGE`, within 60 s of the landing) and stands a sign there: «CUIDAO: HOYO AZUL. EL FONDO NO SE VE.», and under it «Ahí abajo 'tá el motor de Chicho. El que lo saque, que lo use... si los peces león lo dejan». Five to seven lionfish hang on the hole's brackish ring, at least 2 cells apart; their posts roll after every other post rule, so no other island's creatures move, and the standard reef (which has no brackish water) has none. A standard reef's text and hash are unchanged. Exactly 1 player can build a raft from what the island holds and reach every POI without swimming.

#### Scenario: Solo, landing at the blue hole
- **GIVEN** exactly one offline player whose next island is a reef cay that draws the blue hole
- **WHEN** they land on it
- **THEN** the map page names it "El hoyo azul", their player says the hole's line once, the hole's sign stands on its rim, the lobster traps are placed and no cave is, and five to seven lionfish hang on the brackish ring

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `reef_traps` chain (standard 1.0, the blue hole 1.0)
- **WHEN** the variant is drawn at island 3's index for run seeds 1 to 400
- **THEN** the blue hole comes on 40% to 60% of them, and no run has it on two of its reefs

#### Scenario: A standard reef keeps its hash
- **GIVEN** run seeds 1 to 40 whose reef cays draw the standard
- **WHEN** their islands are generated
- **THEN** each has the same text and island hash as before the blue hole existed

### Requirement: Diving for the outboard
On an island whose hole POI asks for dives (`PoiData.dive_count`, 3 for the hole), the host SHALL count a dive when a player diving in the hole's deep water spends 3 s of one dive within 1.5 tiles of the hole's middle; a dive counts once however long it lasts, and a dive that ends sooner counts nothing. Every counted dive is told to every player with the count so far ("Un tirón más al motor de Chicho (1/3)."). When the count reaches the POI's dives, its outboard (`wreck_motor`, a heavy find) comes up onto the rim cell nearest the hole's middle, every player is told, and no further dive counts. The count is the party's: any players' dives add up, and a client's dive is counted by the host from that player's simulated movement. One offline player makes all three dives. The count is kept for the island's stay and starts again on another island.

#### Scenario: Solo, three dives raise the outboard
- **GIVEN** exactly one offline player swimming at the hole's middle with 100 energy
- **WHEN** they dive three times, staying 3.5 s within 1.5 tiles of the middle each time
- **THEN** each dive is told with its count, and after the third the outboard lies as a heavy find on the rim and the player is told

#### Scenario: A short dive counts nothing
- **GIVEN** the same player
- **WHEN** they dive and come up after 2 s at the middle
- **THEN** the count stays at 0

#### Scenario: Diving at the edge counts nothing
- **GIVEN** the same player diving 2.5 tiles from the hole's middle for 5 s
- **WHEN** the dive ends
- **THEN** the count stays at 0

#### Scenario: Two divers share the count
- **GIVEN** a host and a client at the hole's middle
- **WHEN** the host makes one counted dive and the client two
- **THEN** the outboard comes up after the client's second dive, on both peers

### Requirement: Set pieces on a drawn island
A hand-drawn layout MAY name the cell of each set piece it may hold (`set_piece_cells`). Every peer SHALL place a set piece's site on its cell when the piece's roll holds: never at run seed 0, never on an island before the piece's `min_island`, else one draw against its `chance` from a generator seeded by the run seed, the island's number in the journey and the piece's id, so every peer places the same pieces with no message and no other roll of the island changes. When a choice of the piece was taken earlier in the run, the site SHALL stand as that choice left it, closed. One player offline: the same.

#### Scenario: The same piece on every peer
- **GIVEN** a host and a client on the village for a run seed whose roll places the living-room raft
- **WHEN** the island loads on both
- **THEN** both have its site on cell (61, 30), and no message about it was sent

#### Scenario: Run seed 0 keeps the island as drawn
- **GIVEN** a solo run at run seed 0 on the village
- **WHEN** the island loads
- **THEN** it has no set-piece site

#### Scenario: The roll moves nothing else
- **GIVEN** the coast cay for run seeds 1 to 40
- **WHEN** the living-room raft is rolled for each seed
- **THEN** each seed draws the same coast cay as before the roll, and the site is placed only after the island is built

#### Scenario: Taken once a run
- **GIVEN** a solo run that took the raft apart on the village and is sent back there after a capture
- **WHEN** the village loads again
- **THEN** its site stands closed, the house is drawn as after the choice, and the panel does not open

### Requirement: The living-room raft
The fishing village SHALL name the living-room raft (`balsa_en_la_sala`, chance 0.6, from island 2) at its middle house's door, so about 60% of runs that draw the village have it. It is a finished raft with the rubber padding, jammed in the house. Its three choices: *Desarmarla*, which lays 3 inner tubes, 2 rope and 2 driftwood at the door; *Tumbar la pared*, which lays the raft whole (escape-routes "A vessel laid whole by a set piece"), makes a noise of 20 tiles at the house and, 40% of the time, reports the party (guardacostas-stealth "A set piece that reports the party"); and *Por la ventana, de canto*, which lays the raft whole and gives +5 morale to each living player within 5 tiles of the one who chose it, and needs a Mecánico among the players within 5 tiles of them who could lend a hand (alive, standing, not captive), or two such players there. One player offline can take it apart, knock the wall down, or, as a Mecánico, take it out the window.

#### Scenario: About 60% of villages
- **GIVEN** run seeds 1 to 400 at island 2
- **WHEN** the living-room raft is rolled for each
- **THEN** it stands on 200 to 280 of them

#### Scenario: Solo takes it apart
- **GIVEN** one offline player at the house's door with the piece open
- **WHEN** they pick *Desarmarla*
- **THEN** 3 inner tubes, 2 rope and 2 driftwood lie by the door, no noise was made, and the piece is closed

#### Scenario: Solo knocks the wall down
- **GIVEN** one offline player who arrived without a raft, the dice set so the report does not fire
- **WHEN** they pick *Tumbar la pared*
- **THEN** a raft at 115 of 115 with the padding lies at the raft site, a noise of 20 tiles was made at the house, no boat was hurried, and the house is drawn with its wall down

#### Scenario: Alone at the window
- **GIVEN** one offline player who is no Mecánico, at the door
- **WHEN** they pick *Por la ventana, de canto*
- **THEN** nothing happens but its refusal line, and the piece stays open

#### Scenario: Two at the window
- **GIVEN** a host and a client 3 tiles apart at the house, neither a Mecánico, who arrived without a raft
- **WHEN** the client picks *Por la ventana, de canto*
- **THEN** the raft lies at the site, no noise was made, and both players gained 5 morale

### Requirement: The resort's generator
A POI that names a generator SHALL stand one on its cell on every peer: the resort's generator shed does. A player carrying the generator's fuel item (a fuel jug) holds interact 6 s to pour the whole jug in and start it, 75 s of running for each use left in the jug (the jug in hand first); with fuel left the same hold starts it with no jug, and while it runs a short hold (half a second) stops it, its fuel kept. With no fuel and no jug the prompt says it needs fuel and a press does nothing. It burns fuel while it runs, day or night, and stops when the fuel is gone. While it runs in a lit phase, a light stands on the floor of the POI the generator lights (the hotel), or on the generator when that POI is not on the island. One player offline: the same.

#### Scenario: Solo starts the generator at nightfall
- **GIVEN** one offline player on the resort at night, carrying a full fuel jug (4 uses), at the generator shed
- **WHEN** they hold interact 6 s
- **THEN** the jug is gone, the generator runs with 300 s of fuel, and a light stands in the middle of the hotel's floor

#### Scenario: No jug, no start
- **GIVEN** one offline player with no fuel jug at the generator, which has no fuel
- **WHEN** they press interact
- **THEN** the prompt says it needs fuel, and nothing starts

#### Scenario: Stopped and started again
- **GIVEN** a generator running with 200 s of fuel
- **WHEN** a player holds interact half a second, then holds it 6 s
- **THEN** it stops with 200 s of fuel, then runs again with no jug spent

#### Scenario: The fuel runs out
- **GIVEN** a generator running with 10 s of fuel at night
- **WHEN** 11 s pass
- **THEN** it has stopped, the hotel's light is gone, and every player on the island read that the fuel ran out

#### Scenario: No light by day
- **GIVEN** a generator running by day
- **WHEN** the island is drawn
- **THEN** no light stands on the hotel, and the fuel still burns

### Requirement: El apagón
The apagón (`el_apagon`) SHALL be a set piece anchored at the generator's POI that stands on a stay at the resort when its roll holds (its `chance` 0.5 on dice of its own from the run seed, the island's number and its id; never at run seed 0). On such a stay, the first moment the generator runs at night and either a creature of the island's pack hunts a player or the piece's trigger holds (the night from midnight), the host applies its start effect `LIGHTS_OUT`: the generator is cut, its light goes out on every peer, and every player on the island reads that the power went. A cut generator burns no fuel and starts with nothing but a fix: a player holds interact 10 s at it (at the pace that player mends the raft, escape-routes "A repair goes at the mender's pace", and divided by the best repair speed of a companion near it), and it runs again on the fuel it had. Once a stay. One player offline: the same.

#### Scenario: The pack sets out and the light goes
- **GIVEN** one offline player on the resort at night with the apagón standing, the generator running, the player 20 tiles from the hotel
- **WHEN** a feral dog sets out after the player
- **THEN** the generator is cut, the hotel's light is gone, and the player read "¡Se fue la luz!"

#### Scenario: Midnight with no hunt
- **GIVEN** the same with no dog hunting
- **WHEN** the clock reaches midnight
- **THEN** the generator is cut

#### Scenario: Fixed in the dark
- **GIVEN** a cut generator with 150 s of fuel
- **WHEN** a player with no oficio that mends and nothing in hand holds interact 10 s at it
- **THEN** it runs with 150 s of fuel, the hotel's light is back, and it is not cut again that stay

#### Scenario: A stay without it
- **GIVEN** a stay whose roll leaves the apagón out, or run seed 0
- **WHEN** the generator runs through the night with dogs hunting
- **THEN** it is never cut

#### Scenario: Solo, a Mecánico in the dark
- **GIVEN** a cut generator and one offline Mecánico with no level of Construcción and nothing in hand
- **WHEN** they hold interact 5 s at it
- **THEN** it runs again

### Requirement: The buoy's lamp
On the buoy (the final approach's variant `boya`), the mast SHALL stand as a fitting whose lamp burns fuel, as the resort's generator does ("The resort's generator"), with these differences:
- a start with a dry lamp is offered only to a player holding a fuel jug in hand: holding interact 6 s pours the whole jug in (75 s of burning for each use it had left: a full jug burns a whole night) and lights it; a player without a jug in hand reads the mast's sign as before;
- once lit it burns until its fuel is gone and cannot be put out; while it burns the mast offers nothing but its sign, and when its fuel is gone everyone on the island reads so and it is dry again;
- at night it is a fixed light on the mast's cell (4.5 tiles), drawn as a flame at the mast's top;
- nothing cuts it (no apagón).

The first moment it burns at night, the host SHALL set the run flag `pescador_farol` (the fisherman, out in the Strait, sees it), and every player reads that a boat far off flashed its lights three times (coop-networking "A flag's line on every peer"). The mast's description says its lamp still has its wick. Nothing the buoy draws or lays changes: its island text gains the mast's standing line. Solo: the same with one player.

#### Scenario: Solo, the lamp at night
- **GIVEN** one offline player on the buoy at night holding a full fuel jug
- **WHEN** they hold interact at the mast for 6 s
- **THEN** the jug is gone, the lamp burns with 300 s of fuel, a fixed light stands on the mast, `pescador_farol` is set and the player reads the boat's line

#### Scenario: Lit by day
- **GIVEN** the lamp lit by day with 300 s of fuel
- **WHEN** 60 s pass, still by day
- **THEN** no light stands and the flag is not set; it is set the first step it burns at night

#### Scenario: No jug in hand, the sign
- **GIVEN** one offline player at the mast carrying a fuel jug in their bag but holding nothing
- **WHEN** they press interact
- **THEN** the mast's sign opens and the lamp stays dry

#### Scenario: Burnt out
- **GIVEN** the lamp burning with 10 s of fuel left
- **WHEN** 11 s pass
- **THEN** it is dry, its light is gone and everyone on the island reads that the lamp went out

### Requirement: The radio in the village
The coast cay's fishing village (`el-caserio`) SHALL lay the VHF handset in its middle house, under the roof with the house's other finds, on every visit to that island as drawn; it is laid once and never grows back. No other island holds one. Solo: the same with one player.

#### Scenario: The handset in the middle house
- **GIVEN** the coast cay drawn as the village
- **WHEN** the island is built
- **THEN** one VHF handset lies on a roofed cell of the middle house

### Requirement: The next island is ready before the travel
The game SHALL start generating the island the party will sail to next as soon as the party is on the island before it, away from the frame the players are in, and the island it makes SHALL be the same island, hash for hash, as one generated at the travel. Making it ahead SHALL read and fill its own copy of the content catalog, never the game's.

#### Scenario: A late reef
- **WHEN** the party lands on island 4 of a run
- **THEN** island 5 starts generating at once, and the travel to it later does not freeze the game for its generation

#### Scenario: Same island
- **WHEN** an island is made ahead of time and the same island is generated at the travel with the same run seed and index
- **THEN** both have the same hash and layout text

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the next island is made ahead of time the same way

#### Scenario: The game's catalog is left alone
- **GIVEN** one player offline
- **WHEN** an island with standing POIs is made ahead of time
- **THEN** the game's catalog holds no entry it did not hold before

### Requirement: The last reef's tour
The far arms of a reef made as island 6 (no run of the shipped journey has one: its island 6 is the final approach) SHALL lay 6 hicaco and 12 dry grass (each as many as fit, at least one) at least 80% of the walk from the first landing cell to the island's farthest land, 12 and 11 tiles apart, as "monte" pieces: a hicaco there takes a 1 s hold and a dry grass a 1.5 s hold (`crafting_tuning.tres`), as island 5's far arms do. Over run seeds 1 to 10 the median collect-everything tour of island 6, walking plus holds, SHALL be 220 to 280 s. Islands 1 to 4 are unchanged. With exactly 1 player the same holds: the tour is a lone arrival's.

#### Scenario: A lone player tours the last reef
- **GIVEN** island 6 of run seeds 1 to 10, each with exactly 1 player, offline
- **WHEN** the collect-everything tour is measured from the first landing cell, with every harvest hold
- **THEN** the median is between 220 and 280 s

#### Scenario: Pulling grass on the far arm
- **GIVEN** a lone player beside a dry grass on island 6's far arm
- **WHEN** they hold interact
- **THEN** it comes up after 1.5 s, and a press alone does not take it

### Requirement: Handmade islands dressed from the run seed
A handmade layout with `parajes` rules (the sandbar and the coast cay) SHALL be dressed for each run from (run seed, island index, layout id): 3 or 4 parajes are laid on its emptiest ground, so every run starts on a different sandbar and reaches a different coast cay, and every peer dresses the same island. A zone's spot SHALL be land reached on foot from the solo spawn, at least `empty_tiles` (10) steps from anything standing, at least `apart_tiles` (12) tiles from the parajes already laid and 3 from the grid edge; the paraje for it is drawn by weight among those whose site, ground and distance to water suit. Every draw SHALL be an integer draw from SHA-256 seeded streams (`IslandSeeds`), never `hash()` or `randf`. The dressed layout is a new layout; the drawn one is never changed. With exactly 1 player, offline, dressing needs no teammate and no network.

#### Scenario: Two runs, two sandbars
- **GIVEN** two solo runs, offline, with run seeds 21 and 22
- **WHEN** each run's first island is built
- **THEN** both are the sandbar, their rows differ, and each holds 3 or 4 parajes

#### Scenario: The same seed dresses the same island
- **GIVEN** run seed 5
- **WHEN** the sandbar is dressed twice offline, and once more on a worker thread
- **THEN** the three have the same rows, the same legend and the same island hash

#### Scenario: The empty ground is filled
- **GIVEN** the sandbar and the coast cay dressed for 20 run seeds
- **WHEN** the share of land reached on foot farther than 10 steps from anything standing is measured
- **THEN** it is under 25% on every island and under 55% of the share on the island as drawn

### Requirement: Parajes as data
A paraje SHALL be a `ParajeData` file in `game/resources/parajes/`: the layouts it may dress, its weight, how far from the shore its site lies and on what ground, an optional coast change (a point grown into the sea or a cove bitten into the shore), a ground patch, a landmark look, marks, a trail to the water, a roof's shade, tide pools, a sign in Spanish first with its English, its loot (each with a chance, a count and how near the site) and its creatures. Adding a paraje SHALL need only a data file. Six dress the handmade islands (the reef's own are in "Reef parajes"): the raft for sale, the stranded boat, the camp of the ones who left, the dogtooth rock, the thicket and the rookery (coast cay only).

#### Scenario: Each paraje lays what it names
- **GIVEN** the sandbar and the coast cay dressed over 60 run seeds
- **WHEN** the parajes laid are read
- **THEN** each of the six is laid at least once, and each laid paraje stands its landmark look at its site

#### Scenario: The thicket's hutía
- **GIVEN** a dressed island holding the thicket with its hutía
- **WHEN** the island is built
- **THEN** the hutía's creature post is on scrub ground

### Requirement: The island's own places stay as drawn
Dressing SHALL keep every glyph of the drawn layout that is not bare ground on its cell, and SHALL never repaint, carve or build on the ground within `keep_tiles` (5) of one. Every piece a paraje lays, and every place drawn that was reached on foot, SHALL stay reachable on foot from the solo spawn; a paraje that would cut one off is put back whole and the next is tried. New land SHALL have a ring of shallows. A roof's shade is never laid on rock.

#### Scenario: A lone player's sandbar keeps its places
- **GIVEN** the sandbar dressed for a 1-player run, offline
- **WHEN** it is compared with the sandbar as drawn
- **THEN** every palm, pick-up, sign, spawn, tide pool, shaded hut cell, raft site and decor of the drawn sandbar is on the same cell, and everything on the dressed sandbar is reached on foot from the solo spawn

### Requirement: Seed 0 keeps the island as drawn
A run seed of 0 SHALL give the handmade island as drawn, with no island hash, for tests and the dev scenes. The shell SHALL never roll 0.

#### Scenario: A solo run with seed 0
- **GIVEN** a shell whose seed source returns 0
- **WHEN** the one player starts a solo run
- **THEN** the island is the sandbar as drawn and its island hash is empty

### Requirement: The run's first island is dressed before it is built
The shell SHALL roll the run seed before it builds the first island, and the host (or solo) builds island 1 dressed from it; island 2 is dressed on a worker thread while the party is on island 1, as the reefs are prepared. "Otra vez" rolls a new seed, so it starts on another sandbar.

#### Scenario: Otra vez starts on another sandbar
- **GIVEN** a solo run on run seed 21 that ends
- **WHEN** the player picks "Otra vez" and the new run rolls seed 22
- **THEN** the new run's sandbar has other rows than the first run's

### Requirement: Creatures stood by a layout
A layout MAY name glyphs that stand a creature at their cell (`creature_glyphs`); the host SHALL spawn them with the island's other creature posts, and rolled creatures and raids SHALL keep clear of their cells.

#### Scenario: A solo player meets the thicket's hutía
- **GIVEN** a 1-player run, offline, on a sandbar dressed with the thicket and its hutía
- **WHEN** the island's creatures are placed
- **THEN** a hutía stands on its post cell

### Requirement: The shelter art stays on the hut
A layout MAY name the shade glyphs its shelter art stands over (`IslandLayout.shelter_cells`); a dressed layout names its base's, so a paraje's roof never moves the hut's or the post's shelter art. A paraje's roof shade is still a roof to rest under.

#### Scenario: The hut stays on the sandbar's hut
- **GIVEN** a solo run on a sandbar dressed with the camp of the ones who left
- **WHEN** the island is built
- **THEN** its shelter cells are the drawn hut's 12 shaded cells and the lean-to stands on their back edge

### Requirement: Dressed islands between peers
A dressed island's hash SHALL be the SHA-256 of its canonical text (`ParajeText`), carried by the host's travel message and the world state as a reef's is. A client builds its first island before the world state names the run seed, so it builds the island as drawn and then rebuilds the host's dressed island as soon as the host's hash differs from its own island's; the host's pick-ups and creatures are untouched by the rebuild. A client whose own dressing differs from the host's asks the host once and builds the host's text, which SHALL fit the session's limit (64 KiB). The parser SHALL refuse a text whose base is not a dressable layout, whose rows are over 128 cells or uneven, that uses a space, quote or backslash as a glyph, that holds an unknown line, or whose island reads with problems. One player needs none of this: offline, the dressed island is built at once.

#### Scenario: Host and client start on the same dressed sandbar
- **GIVEN** a host with run seed 7 and a client in the lobby
- **WHEN** the host begins the run, and later travels to the coast cay
- **THEN** both peers end on the sandbar dressed for run seed 7 with the host's island hash, and then on the coast cay dressed for run seed 7 with the host's island hash

#### Scenario: The dressed text travels
- **GIVEN** the sandbar and the coast cay dressed for 20 run seeds
- **WHEN** each is written as text and read back
- **THEN** each text is under 65,536 bytes and reads back to an island with the same hash

#### Scenario: A bad text is refused
- **GIVEN** a dressed text whose base names the reef or a layout with no parajes rules, or whose rows are uneven, or that holds an unknown line
- **WHEN** a client reads it
- **THEN** no island is built from it

### Requirement: Starter POIs
After every other step but the POIs placed last and the loot rows laid last, on its own random stream, each route an island offers whose chain row names a starter POI (`ChainRouteEntryData.starter_poi_id`) SHALL get that POI, placed by the rules every POI follows (anchor terrain and placement, the walk band in the chain's `poi_walk_s` measured to its centre, its pieces) and at least its minimum distance from every POI anchor placed before it. The step SHALL NOT move anything placed before it, add a route or remove one. Solo alternative: none needed.

#### Scenario: A rolled turtle brings her ghost net
- **GIVEN** a 1-player run, offline, and island 3 to 6 of `reef_traps` generated with the turtle among its offered routes
- **WHEN** the island is generated
- **THEN** its layout holds the turtle's start: the ghost net's anchor on shoreline rock beside the shallows, at least 12 tiles from every POI anchor, its walk from the first landing cell inside the net's band, and the net is not in the island's POI list

#### Scenario: The starter moves nothing else
- **GIVEN** two copies of `reef_traps` that both always offer the turtle, one naming the ghost net as her starter POI and one naming none
- **WHEN** the same island of the same run seed is generated from each
- **THEN** their island texts are the same line for line except the first's `start turtle red_fantasma <x> <y>` line

### Requirement: A starter POI is an extra
A starter POI SHALL NOT count as one of the island's POIs: the POI count, spacing, walk-band and zone-spread checks never see it, so it never costs an attempt (but for a guaranteed route's, "A required starter"). A starter POI that fits nowhere SHALL be skipped, and its route stays offered. Solo alternative: none needed; the raft stays guaranteed.

#### Scenario: A starter that fits nowhere is skipped
- **GIVEN** a reef copy whose ghost net walk band no cell can meet, offering the turtle
- **WHEN** an island is generated
- **THEN** it is generated as without the net, still offers the turtle, and its layout has no start

#### Scenario: No start without its route
- **GIVEN** a reef island whose routes do not include the turtle
- **WHEN** its layout is written
- **THEN** it has no `start` line and its text is what it was before starter POIs existed

### Requirement: Starts in the island text
A route's starter POI SHALL be written into the island's canonical text as one `start <route id> <POI id> <x> <y>` line after the routes line, sorted by route id; an island with no starter POI writes none. Parsing SHALL refuse a start line without four parts and integer cells, a second start for one route, a POI id the content does not have, a start for a route the island does not offer, and a cell off the map. Solo alternative: none needed.

#### Scenario: A mismatched client gets the net
- **GIVEN** a reef island whose layout holds the turtle's ghost net
- **WHEN** its canonical text is parsed
- **THEN** the parsed layout has the same start, writes the same text and has the same island hash

#### Scenario: A bad start is refused
- **GIVEN** the canonical text of a reef island with the turtle's start
- **WHEN** its start line is given three parts, a cell that is not a number, a second line for the turtle, a POI that does not exist, a route the island does not offer, or a cell off the map
- **THEN** parsing refuses the text

### Requirement: A start stands as scenery
A parsed start SHALL stand on the island as scenery under its POI id: drawn from that POI's look on every peer, and kept clear by everything laid after the island is built (buried caches, heavy finds, the tide band, the manual, nests, hidden pieces). Drawing only. Solo alternative: none needed.

#### Scenario: The net is drawn and kept clear
- **GIVEN** a 1-player reef island whose layout holds the turtle's ghost net
- **WHEN** the island is built
- **THEN** its decor holds the net's cell under `red_fantasma`, the island draws the net's look there, and the cells the buried caches keep clear of include it

### Requirement: Generated reefs dressed from the run seed
Each island a chain generates SHALL be dressed, once it is generated, from (run seed, island index, layout id) with the chain's `parajes` rules: parajes that name the chain (`chain_ids`) are laid on its emptiest ground as on a handmade island, so every peer dresses the same reef. Every cell the generator stood (landings, raft site, palms, pick-ups, shade), every POI anchor and centre, and the ground within `keep_tiles` (5) of each SHALL stay as generated; every piece laid and every kept cell reached on foot from the first landing cell SHALL stay reached. The reef's routes are unchanged. Seed 0 SHALL keep the reef as generated, and the generator's own island (`IslandGenerator.generate`) is never dressed. Every draw is an integer draw from SHA-256 seeded streams. With exactly 1 player, offline, the dressing needs no teammate and no network.

#### Scenario: A solo run lands on a dressed reef
- **GIVEN** a solo run, offline, with run seed 1
- **WHEN** the crossing from the coast cay lands on island 3
- **THEN** the island is the reef dressed for run seed 1: its hash is that dressed reef's, and the landmarks of the parajes laid stand on it

#### Scenario: The same seed dresses the same reef
- **GIVEN** run seed 5
- **WHEN** island 3 of the reef is generated and dressed twice, and once more on a worker thread
- **THEN** the three have the same rows and the same island hash

#### Scenario: Seed 0 keeps the reef as generated
- **GIVEN** run seed 0
- **WHEN** island 3 of the reef is resolved for a run
- **THEN** it is the generator's island, with its hash, and no paraje

#### Scenario: What the generator stood stays
- **GIVEN** islands 3 and 4 dressed for three run seeds
- **WHEN** each is compared with the reef as generated
- **THEN** the landings, the raft site, the palms, every pick-up the generator laid, the routes and the ground round every kept cell are the same

### Requirement: A bigger reef gets more parajes
When `land_per_zone` is above 0, the count of parajes an island gets SHALL be its land reached on foot over `land_per_zone`, or one more (drawn), kept within `zones`. The reef's rules lay 2 to 5 (900 cells a zone). With `land_per_zone` 0 the count is drawn within `zones` alone, as before.

#### Scenario: Island 6 gets more than island 3
- **GIVEN** islands 3 and 6 dressed for the same three run seeds
- **WHEN** the parajes laid are counted
- **THEN** each count is within 2 to 5 and island 6's mean is above island 3's

#### Scenario: The empty ground is filled
- **GIVEN** islands 3 and 6 dressed for three run seeds
- **WHEN** the share of land reached on foot farther than 10 steps from anything standing is measured
- **THEN** the mean is under 30%, and under 70% of the mean as generated

### Requirement: Reef parajes
Eleven parajes SHALL be able to stand on a reef. Two are ground and may stand on any: the dogtooth rock and the thicket (also on the handmade islands). Nine are scenes, reef-only and once a run: the dead light, the pole of names, the bus stop, the billboard, the tray antenna, the straw militiaman, the sea bicycle, the refrigerator and the hut of the bad weather. The raft for sale, the stranded boat, the rookery and the camp of the ones who left SHALL NOT stand on a reef. No reef paraje SHALL lay driftwood or an inner tube.

#### Scenario: Each reef paraje is laid with its landmark
- **GIVEN** islands 3, 4 and 5 dressed for a set of run seeds
- **WHEN** the parajes laid are read
- **THEN** each of the eleven is laid at least once, with its landmark look on its site, and none of the four kept off reefs is

#### Scenario: No raft wood is laid on a reef
- **GIVEN** a dressed reef
- **WHEN** its driftwood and inner tubes are counted
- **THEN** they are as many as on the reef as generated

### Requirement: A dressed reef's text
A dressed reef's canonical text SHALL be the generated island's (`IslandLayoutWriter`) with what the dressing stood written after it: its tide pool glyph, each decor, sign and creature glyph, and the shelter's shade. An island as generated SHALL write none of these lines, so its text and hash are unchanged. The text SHALL read back to the same island and hash; a dressing line with a malformed glyph, a glyph given twice, or an unknown creature SHALL be refused. A dressed reef's hash (the text's SHA-256) is its art key and the hash its peers compare; a client whose reef differs builds the host's from this text.

#### Scenario: The text carries the dressing
- **GIVEN** island 3 dressed for run seed 1
- **WHEN** its text is written and read back
- **THEN** the text names its decor and signs, the island read has the same rows, decor and hash, and the reef as generated writes no dressing line

#### Scenario: A host and a client on the same dressed reef
- **GIVEN** a host and a client, over ENet on localhost, with run seed 20
- **WHEN** the host takes the party to island 3
- **THEN** both build the reef dressed for run seed 20, with the same rows and hash

### Requirement: A POI's workbench
On a generated island the first starter POI placed (by the starter stage, in the order the routes are offered) whose features include WORKBENCH SHALL put the island's workbench on its anchor, which is also its route's start, and none of its loot on that cell. The layout writes it as the glyph `=` and a `bench` line, only when the island has one, so an island without a bench keeps its canonical text and hash; the text parses back to the same hash. The island scene places the workbench as on a handmade layout. The same holds with exactly 1 player.

#### Scenario: The shack's bench round-trips
- **GIVEN** a reef whose routes include the board
- **WHEN** its layout is written and parsed back
- **THEN** the text holds `bench =` and `start tabla caseta_alquiler <x> <y>`, the parsed layout names the same bench glyph, its bench stands on the board's start, and the hash is the same

### Requirement: A required starter
A chain route row MAY mark its starter POI as required (`starter_required`). When the starter stage finds no place for a required starter, the island SHALL NOT offer that route (an exception to "A starter POI is an extra"); nothing else moves and the attempt stands. A row that is guaranteed too (the mangrove's skiff) fails the attempt instead, so every island of its chain offers the route. The reef's board and almendrón rows are required; the turtle's is not. Solo alternative: none needed.

#### Scenario: A board with no shack is not offered
- **GIVEN** a 1-player run, offline, and a reef copy whose rental shack walk band no cell can meet, always offering the board
- **WHEN** an island is generated
- **THEN** its routes do not include the board, it has no `bench` line and no start for the board, and the raft is still offered first

### Requirement: The drone over the far islands
On an on-graph island whose chain fits the drone's set piece (`the_drone`: the far and final bands, so the storm key, the shipwreck, the last bar and the buoy; content-data "A set piece's place filters"), the drone SHALL come when the piece's roll holds for that island: `chance` 0.1 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island`, so every peer knows it with no message and no other roll of the island moves. It comes once in the stay, at a moment on dice of its own between 40 and 100 s (data) after the island is furnished; while no player is on the island (every one put to sea, gone by a route or dead) the moment waits, and it waits too while the weather keeps the patrol boats in port (a squall, the hurricane) or blinds a lookout (fog). The host starts its pass then: with those dice it picks the player it comes for among the players out on the island (on their feet, nobody's captive, not taken, not at sea), or the middle of the island when nobody is out, a heading and a turn. The drone flies in along the heading at 2.5 tiles a second (data) to a circle of 5 tiles round that point, circles it for 18 s and flies off along the heading, 28 tiles in and out; every player on the island reads that a US Coast Guard drone has come and the question: wave or hide.

While it flies, a player out in the open (out on the island, on a cell that no roof or dry pit shelters, not swimming or diving) whose place is within 9 tiles (data) of the point under the drone MAY hold interact 1.5 s to wave at it; the prompt offers it only when nothing else is in reach. The first wave held to its end while that holds SHALL be seen: the drone, which has blinked with one lamp till then, keeps two lit and dips, the host sets the run flag `pescador_dron` (its line: content-data "Flag lines"; what it brings: crossing "The Miami fisherman on the Strait"), and no later wave on that pass does anything. A player who hides or does not wave changes nothing. The drone calls no patrol, lays nothing and moves nothing of the island's. When it has flown off with no wave seen, every player on the island reads that it went north; a player off the island reads neither line. Solo: the one offline player is the one it comes for and waves alone.

#### Scenario: Solo, the wave
- **GIVEN** one offline player on the storm key (island 5), the drone's roll holding there
- **WHEN** its pass starts and the player, standing in the open under it, holds interact 1.5 s
- **THEN** the run flag `pescador_dron` is set and its line shows once

#### Scenario: Under a roof
- **GIVEN** the same player standing on a roofed cell while the drone circles over them
- **WHEN** the prompt is read
- **THEN** no wave is offered, and when the drone has flown off the flag is not set and the line that it went north shows

#### Scenario: The party gone first
- **GIVEN** one offline player on a far island the drone's roll holds for, who leaves the island (to sea, or by a route) before its moment
- **WHEN** its moment comes
- **THEN** it does not come and the player reads nothing of it

#### Scenario: Only the far islands
- **GIVEN** the drone's set piece pinned to stand
- **WHEN** a reef (mid band) and the last bar (final band) are furnished as island 5 and island 6
- **THEN** the reef has no drone and the last bar has one

#### Scenario: One stay in ten
- **GIVEN** 2,000 run seeds and island 5
- **WHEN** the drone's roll is read for each
- **THEN** it holds for 8 to 12% of them, and never at run seed 0

#### Scenario: Its flight
- **GIVEN** a pass started over a point with a heading
- **WHEN** the point under the drone is read through its flight
- **THEN** it starts and ends at least 28 tiles from the point, stays 5 tiles from it for the 18 s circle, and the pass is over after its last second

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the drone pinned to stand and pinned not to stand on island 5
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups and creatures are the same

#### Scenario: Solo, a sky it can see through
- **GIVEN** one offline player on the storm key, the drone's roll holding there and its moment come in fog, in a squall or in the hurricane
- **WHEN** the weather clears
- **THEN** it did not come before, nothing was read of it, and it comes now

#### Scenario: Seen, whatever the eyes
- **GIVEN** a solo player, offline, who cannot tell red from green, under the drone
- **WHEN** their wave is held to its end
- **THEN** the one lamp that blinked is two that stay lit

### Requirement: The radio contest at El Loco's cave
On an on-graph island whose chain fits the radio contest's set piece (`radio_contest`: the rocky key by its chain id, in both its looks, the colony and the quarry; content-data "A set piece's place filters") and that holds the piece's POI (the radio cave), the contest SHALL stand when the piece's roll holds for that island: `chance` 0.5 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island`, so every peer knows it with no message and no other roll of the island moves. A run in which the contest was won (its choice's run flag) never stands it again.

The show SHALL air once in the stay, at the first moment its clock trigger holds (data: at night, from 30 s into the night to 150 s into it, 21:00 to 01:00) while a player is on the island (not every one put to sea, gone by a route or dead), and stay on the air for 150 s (data). A stay that lands too late in the night waits for the next night's window; a party that put to sea first never hears it. As it starts, every player on the island reads that El Loco's radio, batteries or none, has picked up a Miami station giving a prize to the first balsero who calls, and that whoever has a VHF radio should run to the cave.

While it is on the air, a player who can act (alive, on their feet, nobody's captive, on the island) and carries the VHF (`docs/ITEMS.md`, anywhere in the inventory) MAY hold interact 3 s (data) at the radio in the cave mouth (the cave's anchor, within interact reach) to call the station; the call comes before El Loco's talk beside it. The first call held to its end while that holds SHALL win: the VHF leaves the caller's inventory (its one call), every living player within 6 tiles of the caller gains 15 Ánimo, the host sets the run flag `pescador_concurso` (its line: content-data "Flag lines"; what it brings: crossing "The Miami fisherman on the Strait") and the contest's choice flag, and the show is over. When the show runs out with no call, every player on the island reads that a lady from Hialeah won it and the signal went the way it came; nothing else changes. A player off the island reads neither the opening line nor the closing one. The contest lays nothing, calls no patrol and moves nothing of the island's. Solo: the one offline player hears it, calls and gains the Ánimo alone.

#### Scenario: Solo, the call
- **GIVEN** one offline player on the rocky key (island 4) carrying the VHF, the contest's roll holding there
- **WHEN** the show is on the air and the player, at the radio, holds interact 3 s
- **THEN** the VHF is gone, the player's Ánimo is 15 higher, `pescador_concurso` is set and its line shows once, and the show is over

#### Scenario: No radio, no call
- **GIVEN** the same player carrying no VHF, at the radio while the show is on the air
- **WHEN** the prompt is read
- **THEN** no call is offered, and when the show runs out the flag is not set and the closing line shows

#### Scenario: Only at night
- **GIVEN** the contest's roll holding on the rocky key and one player on it
- **WHEN** the clock runs from the landing at noon to 20:59, and then to 21:00
- **THEN** the show is not on the air before 21:00, it is from 21:00, and it goes off the air 150 s later

#### Scenario: Too late in the night
- **GIVEN** the contest's roll holding and the party landing at 02:00
- **WHEN** the rest of that night passes
- **THEN** the show does not air that night, and airs at the next 21:00 if a player is still on the island

#### Scenario: Once a stay
- **GIVEN** a show that ran out with no call
- **WHEN** the next night's 21:00 comes on the same stay
- **THEN** it does not air again

#### Scenario: The party gone first
- **GIVEN** one offline player on the rocky key the contest's roll holds for, who puts to sea before 21:00
- **WHEN** the night's window comes
- **THEN** the show does not air and the player reads nothing of it

#### Scenario: Only the rocky key
- **GIVEN** the contest's set piece pinned to stand
- **WHEN** a reef and a rocky key are furnished as island 4
- **THEN** the rocky key has the contest and the reef has none

#### Scenario: One stay in two
- **GIVEN** 2,000 run seeds and island 4
- **WHEN** the contest's roll is read for each
- **THEN** it holds for 45 to 55% of them, and never at run seed 0

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the contest pinned to stand and pinned not to stand on the rocky key
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups, creatures and NPCs are the same

### Requirement: A bed in a house
When an island is furnished, every peer SHALL stand a bed on the cell of each standing POI whose data names one, after that POI's other fittings, named `Bed_<poi id>`. The family's house names one, so on every storm key with the family a bed stands on the house's middle cell, under its roof. It is drawn as a cot under a mosquito net, with the net down while any player sleeps in it on that peer's copy. The resort's hotel has no house and stands no bed, and no other POI names one. Its prompt reads "[E] Acostarse en la cama de la familia" ("[E] Lie down in the family's bed"), hidden while its player cannot lie down at all (dead, downed, captive, away, or already in it). Adding a bed to another POI is a data change. Solo and co-op stand the same bed.

#### Scenario: The family's bed
- **GIVEN** a 1-player run, offline, landed on island 5 `storm_family` with the family
- **WHEN** the island is furnished
- **THEN** the session holds `Bed_casa_de_la_familia` on the house's middle cell, which is under the island's roof

#### Scenario: No bed at the hotel
- **GIVEN** a 1-player run, offline, landed on a storm key that drew the resort
- **WHEN** the island is furnished
- **THEN** the session holds no bed

### Requirement: The radio cave's battery
A standing POI whose data names a radio with a battery (the radio cave: the truck battery `wreck_battery`, `docs/ITEMS.md` "Car battery") SHALL have that battery laid as a heavy find when the island is furnished: by the island's heavy-finds keeper, after its rolled finds and before the raft's cargo, the same on every peer with nothing sent, and without changing the island generator, its rolls or the island's hash. It lies on the cell nearest the POI's cell at the radio's battery distance (2 tiles, counted as the larger of the two axes; when no cell at that distance qualifies, the next distance out, up to 3 more): a land cell reachable on foot from the first landing cell that holds nothing else that stands on the island; ties go to the cell nearest in a straight line, then to the first in reading order. An island with no such cell gets no battery. It is a heavy find in every way (heavy-finds "Heavy loads" and "Delivering a heavy find"): one player drags it at the find's slow pace, two walk it, and one left beside the raft rides to the next island. This adds to the rolled heavy finds, which still go to reefs only. Solo: the one offline player finds it and drags it alone.

#### Scenario: Solo, the battery in the cave
- **GIVEN** a 1-player run, offline, landed on island 4 `rock_colony` (either look)
- **WHEN** the island is furnished
- **THEN** one truck battery lies 2 tiles from the radio cave's cell on a cell the player can walk to, and no message was sent

#### Scenario: The same battery everywhere
- **GIVEN** the same rocky key furnished twice from the same layout
- **WHEN** the battery's cell is worked out
- **THEN** both times give the same cell, and an island without the radio cave gets no battery

### Requirement: El Loco's radio
On every rocky key, in both its looks, El Loco's radio SHALL stand at the radio cave's cell (the cave mouth) as a fitting. It is powered while a battery (the radio's battery item, `wreck_battery`) lies within 1.5 tiles of it, set down or carried there; carried away, it goes dead again. A player who can act (alive, on their feet, nobody's captive, on the island) MAY hold interact 3 s at the radio to tune it, except while the Miami contest is on the air (island-generation "The radio contest at El Loco's cave"), when tuning is not offered. On the hold's end the host SHALL decide, in this order:

- not powered: the tuner reads that the radio has no power and that the battery is right there in the cave; nothing else changes;
- it caught a broadcast less than an hour of clock ago (30 s): the tuner reads that it is only static and catches something every hour or so;
- every broadcast was heard this stay: the tuner reads that it catches nothing more;
- otherwise it catches the next broadcast: the first not yet heard this stay, counting on from the broadcast the run seed starts at (the run seed modulo the number of broadcasts; run seed 0 starts at the first). Every player on the island within 8 tiles of the radio reads it on their note label (its station, then its words) and hears the tuning sound; a player who hears the radio for the first time in the stay gains 10 Ánimo (npcs-dialogue "Found texts"). The next broadcast waits an hour of clock.

The first moment in a stay that a battery powers the radio, every player within 8 tiles reads El Loco's quip that he was never crazy, only out of battery; it is said once a stay. The radio lays nothing, moves nothing of the island's and calls no patrol. Solo: the one offline player drags the battery, tunes the radio, hears every broadcast and gains the Ánimo alone.

#### Scenario: Solo, no power
- **GIVEN** one offline player at the radio on a rocky key, the battery where it lies
- **WHEN** they hold interact 3 s
- **THEN** they read that the radio has no power and the battery is in the cave, and no broadcast plays

#### Scenario: Solo, the battery brought
- **GIVEN** the same player with Ánimo 50 who dragged the battery beside the radio, on run seed 2
- **WHEN** the battery is set down and they hold interact 3 s
- **THEN** they read El Loco's quip once, then the third broadcast (the fishing report), and their Ánimo is 60

#### Scenario: Only static for an hour
- **GIVEN** the same player right after that broadcast
- **WHEN** they tune again at once, and again 30 s later
- **THEN** the first tune reads that it is only static and plays nothing; the second plays the fourth broadcast, and their Ánimo stays 60

#### Scenario: Nothing left
- **GIVEN** a radio that played all four broadcasts this stay
- **WHEN** a player tunes it an hour later
- **THEN** they read that it catches nothing more

#### Scenario: Too far to hear
- **GIVEN** a party of two, one at the radio and one 12 tiles away
- **WHEN** the one at the radio tunes in a broadcast
- **THEN** only the one at the radio reads it and gains the Ánimo

#### Scenario: The contest's hours
- **GIVEN** the radio powered while the Miami contest is on the air
- **WHEN** a player stands at the radio
- **THEN** tuning is not offered, and it is again once the show is over

### Requirement: The bird colony's feathers
The rocky key's bird colony (`colonia_de_aves`) SHALL lay 4 gull feathers among its nests (`docs/ISLANDS.md` §5 "Bird colony | Eggs ×40, feathers, gull swarms"):
- one unit to a pick-up;
- on cliff-top or rock cells within 4 tiles of the colony, each pick-up a cell of its own;
- in a group of their own (`plumas`);
- laid again each dawn, as the eggs are.

The feathers SHALL be laid after every other pick-up of the island and with the pick-ups' own dice (content-data "A loot row laid last"). So a rocky key keeps, on every run seed, the POIs, eggs, driftwood, rain cups, flotsam, binoculars and routes it held before the feathers came. Only the feathers' pick-ups and the island's text, which lists them, change.

The creature posts are rolled on the island as built and keep clear of every pick-up, the feathers included. So on a given seed the gull colonies round the colony, and the posts rolled after them (the iguanas), may stand on other cells than before. Their numbers and rules do not change.

Where fewer than 4 cells are free, the colony SHALL lay as many feathers as fit, and the island is never rejected for them.

The quarry (`cantera`) has no colony and SHALL lay no feathers. Nothing else on any island changes.

The count is the same for any party size: feathers are neither food nor water, so they do not scale with the party or thin by stage. With exactly 1 player, offline, the colony lays the same 4 feathers.

#### Scenario: Solo, the colony's feathers
- **GIVEN** island 4 of `rock_colony` generated as the bird colony for a 1-player run, for each of run seeds 1 to 40
- **WHEN** its pick-ups are read
- **THEN** it holds exactly 4 gull feathers, one to a pick-up, each on a cliff-top or rock cell within 4 tiles of the colony's anchor and on no other pick-up's cell, and each comes back each dawn

#### Scenario: Nothing else on the key moves
- **GIVEN** the rocky keys of run seeds 1 to 40, generated with the colony's feather row and without it
- **WHEN** their POIs, pick-ups other than the feathers, routes and attempt counts are compared
- **THEN** they are the same

#### Scenario: The quarry has no feathers
- **GIVEN** the shipped `rock_colony` chain with the quarry pinned
- **WHEN** island 4 is generated for run seeds 1 to 10
- **THEN** it holds no gull feather

#### Scenario: Solo, a fire on the bare rock
- **GIVEN** one offline player on a rocky key with no dry grass and no lighter, holding 2 driftwood
- **WHEN** they pick up a feather at the colony and hold the fogatica's ground craft on rock
- **THEN** a fogatica stands lit and the feather is spent

### Requirement: The mangrove's hideout
The mangrove key (`mangrove_maze`, both looks) SHALL hold a sixth POI, the hideout (`escondite`), guaranteed and placed last (content-data "A POI placed last"). Its anchor is a root cell inland, 10–40 s from the landing at root speed and at least 12 tiles from every other POI and starter. It stands a low blue tarp between the roots and lays a can of carne rusa and a plastic jug within a tile, once. With 1 player nothing differs.

#### Scenario: On every mangrove
- **GIVEN** island 3 of `mangrove_maze` generated for a 1-player run, for each of run seeds 1 to 10 and each look of the key
- **WHEN** its POIs and pick-ups are read
- **THEN** it holds six POIs, the hideout among them, anchored on a root cell inland with its centre inside its walk band and at least 12 tiles from every other POI and starter, and a can of carne rusa and a plastic jug lie within a tile of its anchor

#### Scenario: Nothing the key had moves
- **GIVEN** the same islands, and the same islands generated from the key without the hideout
- **WHEN** both are accepted on the same attempt
- **THEN** every other POI, every starter (the skiff's among them) and every other pick-up has the same cell in both, and the same routes are offered

#### Scenario: Nothing comes back
- **GIVEN** a 1-player run, offline, on the mangrove key, its stash taken
- **WHEN** a day and a night pass
- **THEN** no new can or jug lies at the hideout

### Requirement: The tour boat's cooler
On the mangrove key's standard look, the sunk tour boat (`lancha_turistica`) SHALL lay one empty cooler (`nevera`) within 3 cells of its anchor. This is the cooler that `docs/ISLANDS.md` §3's tourist boat wreck lists as sealed storage.

- The cooler's row is laid after the starters and after the rows laid last on the shared dice, on dice of its own (content-data "A loot row laid last on its own dice"). Every starter, every other point and every other pick-up of the island, the hideout's stash among them, stand where they would stand without it.
- The river mouth look's passenger launch lays no cooler.
- Like the boat's other finds, the cooler is there once and does not come back after it is taken.

Solo: the same island for one player.

#### Scenario: Every maze key has its cooler
- **GIVEN** island 3 of `mangrove_maze` in its standard look, generated for a 1-player run, for each of run seeds 1 to 40
- **WHEN** its pick-ups are read
- **THEN** exactly one empty cooler lies within 3 cells of the tour boat's anchor

#### Scenario: The cooler moves nothing
- **GIVEN** island 3 of `mangrove_maze` in its standard look, for each of run seeds 1 to 40
- **WHEN** it is generated with the cooler's row and again without it
- **THEN** the skiff's starter, every point and every other pick-up, the hideout's stash among them, stand in the same cells

#### Scenario: None at the river mouth
- **GIVEN** island 3 of `mangrove_maze` in its river mouth look, for each of run seeds 1 to 10
- **WHEN** its pick-ups are read
- **THEN** no cooler lies on it

### Requirement: The floating cooler
On a generated island whose chain is in the mid or far band (`docs/ISLANDS.md` "Set pieces", row 1, "Any", read as any generated island before the final approach: the drawn sandbar and coast cay have no chain, and the last bar floods), the floating cooler's set piece (`floating_cooler`) SHALL stand when its roll holds for that island: `chance` 0.2 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0, so every peer knows it with no message and no other roll of the island moves. Once a player has taken the cooler in a run (the run flag `set_piece:floating_cooler:agarrar`), it stands on no later island of that run. It never stands on an off-graph island.

Where it stands, a sealed cooler SHALL float on a deep-water cell exactly 6 tiles (Chebyshev) from the nearest land of the built island, chosen on the piece's own dice among every such cell; with no such cell, the cells at the first of 7, 5 and 8 tiles that has one; with none of those, the piece does not stand. The set piece's two reef sharks SHALL be in the water round it: spawned by the host in deep water within 3 tiles of it, keeping round it (creatures-ai "A home range given by a set piece"), and staying after the cooler is gone. They are not scaled by party size. The first time a player on the island comes within 10 tiles of the cooler while it floats, that player reads «Allá afuera flota una nevera cerrada... y hay aletas dándole la vuelta.» once in the stay.

A player who is swimming and can act (alive, on their feet, nobody's captive) MAY hold interact 1 s on the floating cooler ("Agarrar la nevera") from within interact reach (1 tile); the hold's end counts while they are still within 1.5 tiles of it, as a swimmer drifts. The first hold held to its end SHALL take it on the host: the player gets one closed cooler (`nevera_cerrada`, crafting-inventory "The cooler") in one strip slot, sealed with the set piece's contents (2 cans of carne rusa, 2 salted fish, 1 compota and 1 can of beer); the run flag `set_piece:floating_cooler:agarrar` is set; the cooler is gone from the water. With no free slot, or with the cooler and what it holds over the player's carry limit, nothing is taken: the player reads «No tienes dónde cargar la nevera.» and it keeps floating. A player who is not swimming (standing on land or on a reef flat, or floating spent with no energy left) is not offered it. Nothing of the island's rows, POIs, pick-ups or other creatures moves because the piece stands. Solo: the one offline player meets it, swims out and takes it alone, with the same two sharks and the same contents.

#### Scenario: Solo, the grab
- **GIVEN** one offline player on island 3, the floating cooler's roll holding there, with free strip slots
- **WHEN** the player swims to within 1 tile of the cooler and holds interact 1 s
- **THEN** a closed cooler holding 2 cans of carne rusa, 2 salted fish, 1 compota and 1 can of beer is in their strip, the run flag `set_piece:floating_cooler:agarrar` is set and the cooler no longer floats

#### Scenario: Not from the shore
- **GIVEN** the same player standing on dry ground (land or a reef flat) 1 tile from the cooler's cell
- **WHEN** the prompt is read
- **THEN** the grab is not offered

#### Scenario: No room
- **GIVEN** a swimming player beside the cooler with every strip slot full
- **WHEN** they hold interact 1 s on it
- **THEN** nothing is taken, they read «No tienes dónde cargar la nevera.» and the cooler still floats

#### Scenario: Its place
- **GIVEN** 30 run seeds of each mid and far chain (the reef, the mangrove, the rocky key, the lighthouse key, the storm key and the shipwreck reef)
- **WHEN** each island is built and the cooler's cell is read twice
- **THEN** a cell is found on every island, it is the same cell both times, it is deep water 5 to 8 tiles from land, and it is 6 tiles out on at least 95% of each chain's islands

#### Scenario: One stay in five
- **GIVEN** 2,000 run seeds and island 4
- **WHEN** the piece's roll is read for each
- **THEN** it holds for 18 to 22% of them, and never at run seed 0

#### Scenario: Only before the final approach
- **GIVEN** the piece pinned to stand
- **WHEN** island 2 (the coast cay), a reef at island 3 and the last bar at island 6 are furnished
- **THEN** only the reef has a floating cooler

#### Scenario: Once taken, gone for the run
- **GIVEN** a run in which a player took the cooler on island 3
- **WHEN** island 4 is furnished with the piece's roll holding there
- **THEN** no cooler floats on it

#### Scenario: The sharks round it
- **GIVEN** an island where the cooler floats, its creatures placed
- **WHEN** the island's creatures are read
- **THEN** two reef sharks more than the island's own are in deep water within 3 tiles of the cooler, each keeping within 4 tiles of it while it patrols

#### Scenario: The first sight
- **GIVEN** one offline player on an island where the cooler floats, more than 10 tiles from it
- **WHEN** they walk to within 10 tiles of it, away again and back
- **THEN** they read the line once

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the piece pinned to stand and pinned not to stand on island 3
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups and the creatures of its own spawn rules are the same

### Requirement: Someone else's signal fire
On an on-graph island whose own family (`IslandLayoutData.chain_family`: the drawn sandbar and coast cay have one too) fits the signal fire's set piece (`others_fire`: the sandbar, the coast cay, the mangrove, the reef and the rocky key, the families whose patrol lands squads; content-data "A set piece's place filters"), the signal fire SHALL stand when the piece's roll holds for that island: `chance` 0.2 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island` (2), so every peer knows it with no message and no other roll of the island moves. A run in which the fire has been lit (the run flag `set_piece:others_fire:lit`) never lights it again: on a later island whose roll holds, the keeper stands on every peer and the host lights nothing (the flag is read by the host at the moment, never at the furnish, so a joiner whose flags come before its island is built still has the keeper the host's messages are for).

The host SHALL light it once in the stay, at a moment on dice of its own between 30 and 90 s (data) after the island is furnished; while no player is on the island (every one put to sea, gone by a route or dead), and while the weather puts fires out (a squall, in which a fire lit would be out in seconds), the moment waits. It is an ordinary fire (the `fire` recipe's structure, spawned lit as a built one is) that burns 420 s (data): it keeps company, cooks, takes wood when low, goes out in a squall and is put out by anyone with the fire's own hold. It stands on the far point: among the cells where a fire may stand (land that is not the mangrove's roots, not sand the tide takes back, with no site or structure on it), under no roof and within 2 tiles (data) of the open sea, so that its smoke draws a boat in sight by day and by night, the cell whose distance to the nearest of the players on the island and the raft site is greatest; a tie goes to the first cell in reading order. With no such cell it is not lit and the run flag is not set. Lit, it sets the run flag, and every player on the island reads where the fire is by the compass point (north, south, east or west, the larger of the two offsets) from their own place, with a word that is not the smoke's, whose sign at the edge of the view points at people (ui-shell "Smoke inland"): «¡Candela pa'l norte! Alguien la prendió en la punta y eso trae a la guardia.»

When the fire still burns 45 s (data) after it was lit and no boat has docked for it, the host SHALL bring the patrol sooner by the informer's means (guardacostas-stealth "A set piece that reports the party"): the island's boats that are away come to their horizon now, and an island whose patrol roll left it no boat gets the boats its patrol rule names. From there the patrol's own smoke rule answers the fire. When the fire goes out (put out, rained out or burnt down) before any boat docked for it, every player on the island reads «La candela de la punta se apagó antes de que la vieran.» once. The fire calls no patrol of its own beyond that, lays nothing and moves nothing of the island's. Solo: the one offline player reads it, and puts it out or lets it burn alone.

#### Scenario: Solo, put out unseen
- **GIVEN** one offline player on the coast cay (island 2), the signal fire's roll holding there, every patrol boat away
- **WHEN** the fire is lit and the player puts it out with the fire's hold before 45 s have passed
- **THEN** no boat docks for it, no boat is brought sooner, and the player reads the line that it went out unseen

#### Scenario: The far point
- **GIVEN** the coast cay with one player standing at the raft site
- **WHEN** the fire is lit
- **THEN** it stands on a cell where a fire may stand, within 2 tiles of the open sea and under no roof, and no such cell lies farther from both the player and the raft site

#### Scenario: Where the fire is
- **GIVEN** the fire lit 30 tiles north of one player and 5 tiles east of them
- **WHEN** the player reads the line
- **THEN** it says the fire is to the north

#### Scenario: It draws the patrol
- **GIVEN** the fire lit on a reef whose patrol roll left it no boat
- **WHEN** 45 s pass with the fire burning
- **THEN** the island has the boats of its patrol rule at the start of their approach, and the first that comes in sight docks for the fire

#### Scenario: Its moment waits
- **GIVEN** one offline player on an island the fire's roll holds for, who puts to sea before its moment
- **WHEN** its moment comes
- **THEN** it is not lit and the run flag is not set

#### Scenario: Not in a squall
- **GIVEN** one offline player on an island the fire's roll holds for, a squall blowing when its moment comes
- **WHEN** the squall passes
- **THEN** it is lit then, and not before

#### Scenario: Only where the patrol lands squads
- **GIVEN** the signal fire's set piece pinned to stand
- **WHEN** the coast cay, a reef, the lighthouse and the storm key are furnished
- **THEN** the coast cay and the reef stand it, the lighthouse and the storm key do not

#### Scenario: One stay in five, once a run
- **GIVEN** 2,000 run seeds and island 3
- **WHEN** the fire's roll is read for each
- **THEN** it holds for 17 to 23% of them, never at run seed 0, and in a run whose flag says the fire was lit, the host lights none on a later island

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the signal fire pinned to stand and pinned not to stand on the coast cay
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups and creatures are the same

### Requirement: The patrol dinghy
On an on-graph island whose own family (`IslandLayoutData.chain_family`: the drawn sandbar and coast cay have one too) fits the patrol dinghy's set piece (`patrol_dinghy`: the sandbar, the coast cay, the mangrove, the reef and the rocky key, the families whose patrol lands squads; content-data "A set piece's place filters", read by the island's own family), the patrol dinghy SHALL stand when the piece's roll holds for that island: `chance` 0.5 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island` (2), so every peer knows it with no message and no other roll of the island moves. A run that stole a dinghy (the run flag `set_piece:patrol_dinghy:robada`) never meets it again: on a later island whose roll holds, the keeper stands on every peer and the host offers nothing (the flag is read by the host at the moment, never at the furnish).

On an island where it stands, the host SHALL watch for the dinghy left alone: the first time a patrol boat of the island has its squad ashore and searching (not heading back to the dinghy, the dinghy not stolen) with every soldier of that squad more than 10 tiles (data) from the dinghy's landing cell, while a player is on the island, the host offers the guard's dinghy as a route (escape-routes "Steal the guard's dinghy"), and every player on the island reads where it lies by the compass point (north, south, east or west, the larger of the two offsets) from their own place: «La guardia dejó su chalupa sola en la orilla, pa'l norte. Con los remos puestos.» When that squad heads back to its dinghy, rows out or is gone with its boat before anyone took it, the dinghy is no longer offered, and every player on the island reads «La guardia vuelve a su chalupa. Ya no hay quien se la lleve.» once. It is offered at most once a stay: a later squad of the same stay leaves nothing to take. It lays nothing and moves nothing of the island's. Solo: the one offline player reads it and takes it or leaves it alone.

#### Scenario: Solo, left alone
- **GIVEN** one offline player on the coast cay (island 2), the patrol dinghy's roll holding there, a boat's squad ashore searching
- **WHEN** its last soldier walks more than 10 tiles from the beached dinghy
- **THEN** the island offers the route `chalupa`, already found, its carrier on the shore water beside the dinghy, and the player reads that the guard left their dinghy alone, with the compass point from their place

#### Scenario: Not while they are near
- **GIVEN** a squad just landed on an island where the patrol dinghy stands, one soldier 6 tiles from the dinghy and the others farther
- **WHEN** the host checks it
- **THEN** nothing is offered and no line is read

#### Scenario: They come back for it
- **GIVEN** the dinghy offered and nobody taking it
- **WHEN** the squad heads back to its dinghy
- **THEN** its carrier is gone on every peer, the route cannot be started, and the player reads that the guard are going back to their dinghy

#### Scenario: Once a stay
- **GIVEN** a stay in which the dinghy was offered and the squad rowed back with it
- **WHEN** the boat docks again later and its new squad walks off
- **THEN** nothing is offered

#### Scenario: Once a run
- **GIVEN** a run that stole a dinghy on island 2, and island 3 whose roll holds
- **WHEN** a squad on island 3 walks away from its dinghy
- **THEN** nothing is offered

#### Scenario: Only where the patrol lands squads
- **GIVEN** a lighthouse key, a storm key, a shipwreck reef, the last bar and island 1
- **WHEN** they are furnished at any run seed
- **THEN** the patrol dinghy stands on none of them

#### Scenario: One stay in two
- **GIVEN** 400 run seeds and islands 2 and 3 of each
- **WHEN** the piece's roll is read on each
- **THEN** it holds on about half of them, and at run seed 0 on none

### Requirement: The dominoes night
On an on-graph island from the second (`min_island` 2) that is not the run's last island, the dominoes' set piece (`dominoes_night`, any family) SHALL stand when its roll holds for that island: `chance` 0.2 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0, so every peer knows it with no message and no other roll of the island moves. Standing, the host SHALL lay one box of dominoes (the item `dominoes`) as an ordinary pick-up on an open land cell 2 to 4 walking steps from the raft's build site (the solo spawn on an island with none): no palm, bench, chest, sign, tide pool, scenery or standing POI on it and no roof over it, so it lies in plain sight; the cell is chosen on dice of its own among those with no pick-up on them, after every other pick-up of the island is laid, and SHALL set the run flag `set_piece:dominoes_night:laid`. A run with that flag lays no box again: the flag is read by the host as it lays, so a later island whose roll holds lays nothing. With no such cell the box is not laid and the flag is not set. Every peer and every joiner sees the box through the pick-ups' own sync, and anyone picks it up and carries it as any item. It moves nothing of the island's. Solo: the one offline player finds it the same way.

#### Scenario: Solo, the box at camp
- **GIVEN** one offline player on island 2, the dominoes' set piece pinned to stand
- **WHEN** the island is furnished
- **THEN** one box of dominoes lies on a land cell 2 to 4 walking steps from the raft's build site, and the run has the flag `set_piece:dominoes_night:laid`

#### Scenario: Once a run
- **GIVEN** a run whose flags already hold `set_piece:dominoes_night:laid`
- **WHEN** a later island on which the piece stands is furnished
- **THEN** no box is laid

#### Scenario: Never on the first or the last island
- **GIVEN** the piece's roll read for islands 1 and 6 of 2,000 run seeds
- **WHEN** the islands are furnished
- **THEN** no box is laid on either

#### Scenario: One stay in five
- **GIVEN** 2,000 run seeds and island 3
- **WHEN** the piece's roll is read for each
- **THEN** it holds for 17 to 23% of them, and never at run seed 0

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the dominoes pinned to stand and pinned not to stand on the coast cay
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, creatures and every other pick-up are the same

### Requirement: The funeral
The funeral's set piece (`the_funeral`) SHALL stand once for every companion who dies, with no dice, on the island where the party has the body. For a companion lost at sea, the host SHALL lay its body on the first island the party lands on after the loss that has a shore cell for it: a beach cell with water on one of its four sides, not flooded by the tide, no roof, no palm, tide pool, workbench, chest, sign, scenery or standing POI on it, not a landing cell, from 6 to 14 tiles from the first landing cell, one of them by dice of its own (the run seed, the island's number and the companion's id); with none in that band, the shore cell nearest past it, and with none past it, the one farthest from the first landing cell. An island with no shore cell (the buoy) lays nothing and the body waits for the next; and so it waits on the secret cay, whatever shore it has, where nobody died. For a companion who dies ashore, its body lies where it fell and its grave SHALL be the nearest cell within 6 tiles of it whose ground takes a shovel (beach, dune, scrub, hammock or casuarina), not flooded by the tide, unroofed and uncluttered; with none, nothing stands. Either way the host SHALL set the run flag `set_piece:the_funeral:<companion id>` when the body's place is settled (or found to be none), and a companion with that flag never gets another. Solo: the one offline player meets the body the same way.

#### Scenario: Solo, the sea gives the body back
- **GIVEN** one offline player who crossed with Marisol on a raft that broke with no tube left over, the funeral pinned to stand
- **WHEN** the next island loads
- **THEN** Marisol's body lies on a beach cell beside the water, 6 to 14 tiles from the landing, with its grave on that cell, and the run has the flag `set_piece:the_funeral:marisol`

#### Scenario: Solo, a death ashore
- **GIVEN** one offline player and Alfredo, who dies on the sand of the coast cay with no pill left, the funeral pinned to stand
- **WHEN** the host steps on
- **THEN** his body still lies where he fell and his grave stands on the nearest sand cell within 6 tiles of it

#### Scenario: Once for each
- **GIVEN** a run with the flag `set_piece:the_funeral:marisol`
- **WHEN** a later island loads
- **THEN** no body of hers lies on it

#### Scenario: No shore, no body yet
- **GIVEN** a companion lost at sea and an island with no beach cell beside the water
- **WHEN** it loads
- **THEN** no body lies on it and the run has no funeral flag for that companion, and the next island with a shore cell gets the body

#### Scenario: Held off in the suites
- **GIVEN** the GUT hook holding the set pieces off and nothing pinned
- **WHEN** a companion dies
- **THEN** no grave stands

#### Scenario: Solo, the sea brings nobody to the cay
- **GIVEN** one offline player whose companion was lost on the crossing to the secret cay
- **WHEN** the cay loads, and then the island after it
- **THEN** no body lies on the cay, and it lies on the island after it

### Requirement: The patrol that stops
The set piece `patrol_stops` SHALL stand on an island whose own chain family is one whose patrol lands squads (sandbar, coast, mangrove, reef or rocky key), from island 2, never off the graph, on its own dice with chance 0.25, never at run seed 0. Where it stands, the host SHALL anchor the island's first boat with a squad the first time that boat is on its lap (not alerting, not in port, its dinghy not stolen), no squad is ashore on the island, a living player is on the island, the sun gets through the weather (`direct_sun`: not in fog, not in a squall, not in the hurricane; nor under a norte's closed sky, from its cloud level on) and the day clock is in the DAY phase before 14:00, unless the run already holds the flag `set_piece:patrol_stops:anclada`, which the host reads at that moment and then sets. Every player on the island SHALL read «¡La lancha de la guardia echó el ancla! La tripulación se tiró al agua y el capitán se acostó en la proa a coger sol.», which gives nobody's name: they may never have met him. The boat stays anchored where it stood until dusk (18:00) unless something wakes it (guardacostas-stealth "A boat at anchor"). Once a stay and once a run. Solo: the one offline player meets it the same way.

#### Scenario: Solo, the anchor
- **GIVEN** one offline player on the coast cay at 09:00, the piece standing and the boat coming onto its lap
- **WHEN** the boat is on its lap
- **THEN** it anchors where it stands, its crew swims round it and the player reads the anchor line

#### Scenario: Too late in the day
- **GIVEN** the piece standing and a boat first on its lap at 15:00
- **WHEN** the day ends
- **THEN** it never anchored that day

#### Scenario: Once a run
- **GIVEN** a run whose boat already anchored on an earlier island
- **WHEN** the piece stands again on a later island and its boat comes onto its lap at 09:00
- **THEN** it does not anchor

#### Scenario: Solo, no sunbathing in a fog
- **GIVEN** one offline player on the coast cay in the morning, in fog, the piece standing and the boat on its lap
- **WHEN** the boat passes, and then the fog lifts before 14:00
- **THEN** it does not anchor and nothing is read while the fog lasts, and it anchors once the sun is out

### Requirement: Robbing the anchored boat
While the boat is anchored and not yet robbed, a player who can act, is no captive and swims or floats at the surface within 1.5 tiles of its stern (2.5 tiles behind its centre) SHALL be offered *Registrar la lancha de la guardia* (2 s). When the hold completes the host SHALL give the holder the piece's contents (a flare and a life vest), all or nothing, set the run flag `set_piece:patrol_stops:robada`, offer the stern no more on any peer, and the holder reads «Te llevaste de la lancha una bengala y un chaleco salvavidas.». With no room for all of it nothing is taken and only the holder reads «No tienes dónde cargar lo de la lancha.». A player under water (diving) is not offered it. Solo: the one player robs it the same way.

#### Scenario: Solo, the theft unseen
- **GIVEN** one offline player who dived to the stern and surfaced while every swimmer was more than 3.5 tiles away
- **WHEN** they hold *Registrar la lancha de la guardia* for 2 s and stay unseen
- **THEN** they carry a flare and a life vest, the run holds `set_piece:patrol_stops:robada` and the stern offers nothing more

#### Scenario: No room
- **GIVEN** a player at the stern whose bag cannot take the life vest
- **WHEN** their hold completes
- **THEN** nothing is taken and they read «No tienes dónde cargar lo de la lancha.»

#### Scenario: Not from under water
- **GIVEN** a player diving beside the stern
- **WHEN** they look for the prompt
- **THEN** none is offered until they surface

### Requirement: The anchor ends at dusk
At dusk (18:00) the host SHALL weigh the anchor: the crew climbs aboard, the boat resumes its lap where it stopped, and every player on the island reads «La tripulación subió a la lancha y levó el ancla. Se acabó el chapuzón.», or «Rodríguez cuenta los chalecos... y le falta uno.» when the boat was robbed. Nothing else follows from the theft. Solo: the same.

#### Scenario: Solo, dusk after a theft
- **GIVEN** one offline player who robbed the anchored boat unseen
- **WHEN** the clock reaches 18:00
- **THEN** the crew is gone from the water, the boat is on its lap and the player reads «Rodríguez cuenta los chalecos... y le falta uno.»

### Requirement: A POI's sign rewards its reading
A POI MAY name read effects for its sign (`PoiData.sign_read_effects`). When a player's sign note opens at such a sign, the host SHALL land those effects on that player if the player is alive, standing and on the island, within the reach the host holds every interaction to (`PlayerBody.HOLD_REACH_PX`), each effect under its own limit, claimed in the run record as every limited effect is (`EffectApplier.apply`); a read that fails a check lands nothing. The piling's board (`el_pilote`) names two: +5 Ánimo to the reader once a run (`ONCE_PER_RUN`: each player's first read) and the run flag `pilote_leido`. A later read shows the ruling as ever and lands nothing more. With exactly 1 player, offline, the lone player swims out and reads it alone.

#### Scenario: Solo reads the ruling once for 5 Ánimo
- **GIVEN** one offline player on a final bar with the piling, Ánimo 50, in the flats within reach of the board
- **WHEN** they press E at the board, close the note, and press E again
- **THEN** the note shows the ruling both times, their Ánimo is 55 after the first read and still 55 after the second, and the run flag `pilote_leido` is set

#### Scenario: Out of reach lands nothing
- **GIVEN** the board's sign and a player 3 tiles from it
- **WHEN** the host hears that player read it
- **THEN** their Ánimo is unchanged and the flag is not set

#### Scenario: Any other sign changes nothing
- **GIVEN** a sign with no POI id, or a POI's sign whose POI names no read effects (the blue hole's, the buoy mast's)
- **WHEN** a player reads it
- **THEN** nothing is told to the host and nothing changes

### Requirement: A choice that takes time
A set piece's choice with `after_s` SHALL, when taken, start a wait instead of closing the piece: its line is read by everyone, and it is due `after_s` seconds later on the run's clock, so whatever makes the clock faster shortens it. Meanwhile the piece SHALL stay open with its other choices, and one of them taken SHALL call the wait off. The prompt SHALL show the hours of the clock left, as the HUD counts them, then that it is close and that it is time.

#### Scenario: A lone player loses patience
- **GIVEN** one offline player waiting
- **WHEN** they take another of the piece's choices
- **THEN** that one closes the piece and the wait never pays

#### Scenario: A lone player looks at the wedding
- **GIVEN** one offline player who chose to stay for the wedding, 360 s of the clock away
- **WHEN** they look at its prompt then, 20 s before it, and once it is due
- **THEN** it says "(faltan 12 h)", "(ya casi)" and "(¡ya es hora!)", and in English "(in 12 h)", "(any minute now)" and "(it's time!)"

### Requirement: A turn that is kept
Once a wait is due, the host SHALL give it to the nearest player who can act, holds its needs and stands within the site's reach, as if they had just picked it; with nobody there every player SHALL be told once and it SHALL keep.

#### Scenario: A lone player waits elsewhere
- **GIVEN** one offline player who picked a choice of 150 s and walked off
- **WHEN** 151 s of the clock pass and they come back
- **THEN** they were told it was due, and it is theirs on arrival

### Requirement: The queue at the well
The coast cay's village SHALL stand set piece `la_cola` on 40% of its runs, once a run, by its own dice: three balseros in line at the rusted well, whose drinking spot is shut while the piece is open. Its choices: wait 150 s for 2 well cups; cut in for 2 cups now at 15 Salud for the picker (refused below 25) and 10 Ánimo for each player within 8 tiles; or, with a Maestro within 5 tiles, 3 cups now and 10 Ánimo for every player. Any of them SHALL send the queue off and open the well.

#### Scenario: A lone player who is no Maestro
- **GIVEN** one offline Pescador at the queue
- **WHEN** they open the panel
- **THEN** they may wait or cut in, and organizing it is refused with its line

#### Scenario: A lone Maestro
- **GIVEN** one offline Maestro
- **WHEN** they organize it
- **THEN** 3 cups lie at the well and they gain 10 Ánimo

### Requirement: The wedding
The coast cay's village SHALL stand set piece `the_wedding` on 20% of its runs, once a run, by its own dice, on the beach west of the houses: everyone and everything of it on dry land and more than four tiles from where Ramón ties his boat. Its choices: stay, a wait of 360 s, for 30 Ánimo to each living player within 10 tiles; pour a bottle of rum, which is taken, for the same at once; or wish them well for 5 Ánimo. The first two SHALL set the run flag `boda_en_el_cayo` and SHALL be refused, with their line, to a party that robbed the other balseros.

#### Scenario: A lone player stays
- **GIVEN** one offline player who chose to stay
- **WHEN** 360 s of the clock pass and they are on the beach
- **THEN** the couple marry and they gain 30 Ánimo

#### Scenario: A lone player with rum
- **GIVEN** one offline player carrying a bottle of rum
- **WHEN** they pour it
- **THEN** the bottle goes, the couple marry at once and they gain 30 Ánimo

#### Scenario: A lone thief
- **GIVEN** one offline player who robbed the other balseros
- **WHEN** they ask to stay
- **THEN** they are told thieves are not invited, and nothing starts

#### Scenario: A lone player at Ramón's boat
- **GIVEN** one offline player in a village with the wedding on and Ramón at his boat
- **WHEN** they step up to the boat
- **THEN** no guest stands in the water or beside Ramón

### Requirement: The dark lighthouse's lamp
The tower of the dark lighthouse SHALL hold a lamp that any player can light: with a fuel jug in hand, a 6 s hold at the tower pours the jug in whole and lights it, at any hour. It burns five days on a full jug, cannot be put out, and lights the foot of the tower at night. Lighting it sets the run flag `faro_prendido` for every peer. A player with no jug in hand, or at a lit lamp, is offered the climb as on the standard island. The standard lighthouse has no such lamp: hers is lit through *El queroseno*. Solo: the lone player lights it alone.

#### Scenario: Solo lights it by day
- **GIVEN** a 1-player run, offline, on the dark lighthouse by day, a fuel jug in the player's hand
- **WHEN** the player holds interact at the tower for 6 s
- **THEN** the jug is spent, the lamp burns, and `faro_prendido` is set

#### Scenario: Without a jug the tower is climbed
- **GIVEN** a player at the dark lighthouse's tower with no jug in hand
- **WHEN** the player looks for what the interact button does
- **THEN** it is the climb

#### Scenario: A client lights it for everyone
- **GIVEN** a host and a client on the dark lighthouse, the client's player with a jug in hand
- **WHEN** that player lights the lamp
- **THEN** both peers show it lit and both hold `faro_prendido`

#### Scenario: The standard tower has none
- **GIVEN** the standard lighthouse key
- **WHEN** its fittings are stood
- **THEN** its tower has a lookout and no lamp

### Requirement: The chair on the family's porch
A POI whose data names a stay SHALL stand an empty chair beside it on every peer, on the first of its listed cells that is dry open ground with nothing on it. The storm key's family's house names one; the resort has no family and no chair. The chair SHALL offer nothing until the run holds every flag its data asks for: the hurricane has passed (`huracan_paso`) and a player of the run has slept a day in the family's bed (`cama_familia_dormida`). Then it SHALL offer any living, standing, free player on the island "Quedarse a vivir aquí (se acaba el viaje)", a 4 s hold, so nobody ends a run by a stray press. Solo: one player's hold ends the run.

#### Scenario: Solo, closed until the storm and the bed
- **GIVEN** one offline player at the chair while the hurricane is warned
- **WHEN** the hurricane passes and later they sleep a day in the bed
- **THEN** the chair offers nothing before the storm has passed, nothing between the two, and the stay after both

#### Scenario: Open ground on every key
- **GIVEN** the storm keys of run seeds 1 to 100
- **WHEN** each is laid
- **THEN** the chair stands beside the house on dry open ground a player can walk to from the landing

#### Scenario: Never forced
- **GIVEN** one offline player standing by the open chair
- **WHEN** they do not hold interact on it
- **THEN** the run goes on and every route off the key works as before

### Requirement: The patrol plane
On an on-graph island of the mid or far band, from island 3, where the `patrol_plane` set piece's own roll holds (data: one stay in five; never at run seed 0), a patrol plane SHALL fly over once a run, by day, no sooner than its moment after the landing, while a player is on the island and the weather neither keeps patrols in port nor blinds sight. It SHALL look with two straight passes, each over a player out on the island, the first heard before it moves in.

#### Scenario: Solo, seen in the open
- **GIVEN** one offline player standing in the open on a far island by day
- **WHEN** the plane passes over them
- **THEN** it has seen them on its first pass, the run flag `avioneta_aviso` is set, and they read that a box is coming and the American cutter will look for them

#### Scenario: Solo, hidden
- **GIVEN** one offline player under a roof with no fire lit
- **WHEN** the plane has flown its two passes
- **THEN** it goes with no box and no flag, and the player reads that it saw nobody

#### Scenario: Not at night, nor in a squall
- **GIVEN** the plane's moment come at night, or in a squall
- **WHEN** the day, or a clear sky, comes back
- **THEN** it flies then and not before

### Requirement: What the plane sees
The plane SHALL see a player who is out on the island, not hidden and under no shelter, or a lit fire, that stays within its sight of the point under it for its spot time (data). It SHALL see the party at most once.

#### Scenario: The fire gives them away
- **GIVEN** one offline player crouched in the scrub beside a lit fire
- **WHEN** the plane passes over
- **THEN** it has seen the party

### Requirement: The box
After it has seen the party, the plane's next pass SHALL drop a box by parachute on the nearest cell to them that a player can walk to, and the host SHALL lay what it held there as pick-ups: water pouches and rations, more for each extra player (data).

#### Scenario: Solo, the box lands beside them
- **GIVEN** one offline player the plane has seen
- **WHEN** its drop has come down
- **THEN** three water pouches and two rations lie on land within a few tiles of where they stood

### Requirement: The sea brings what the next raft needs
When a raft leaves an island with living players still on it, the host SHALL lay again, on the cells the island first laid them on, as many of its own raft materials (driftwood, inner tubes, rope) as those players fall short of a raft for them, counting what still lies where the island laid it and what they carry. A dropped player who may come back counts. Each player who stayed SHALL read once, on their own screen, who took the raft and that the sea brought more. An island that never laid all of a raft's materials (the last bar) brings nothing and says nothing. With exactly 1 player nobody stays behind, so nothing is laid and nothing is said.

#### Scenario: Left behind on the lighthouse key
- **GIVEN** two players whose raft took the island's only 2 inner tubes and all its driftwood and rope, one of whom carries 1 rope
- **WHEN** the other leaves on the raft alone
- **THEN** 6 driftwood, 2 inner tubes and 2 rope lie on the island again, and the one who stayed reads so

#### Scenario: Solo leaves nobody
- **GIVEN** a 1-player run, offline
- **WHEN** the player leaves on the raft
- **THEN** nothing is laid and no line shows

### Requirement: A choice says what it costs
A set piece's choice that takes an item from the player who picks it, or their Salud, SHALL say so in its label, in both languages, and one that takes time SHALL say how many hours. The radio contest's prompt SHALL say that the call uses up the VHF radio. Solo: the same words, read by the one player who pays.

#### Scenario: Solo at the radio contest
- **GIVEN** one offline player with a VHF radio at El Loco's radio while the station is on
- **WHEN** the prompt offers the call
- **THEN** it says the radio is used up, before they press

#### Scenario: Solo at the queue
- **GIVEN** one offline player at the queue at the well
- **WHEN** they read the choices
- **THEN** cutting in says it costs Salud, and waiting says it takes 5 hours

### Requirement: The lookout in the fog
In a weather that hides the islands (fog), a climb at a lookout SHALL find no route, cost nothing and not count as a climb, and every player on the island SHALL read that there is nothing to see until it lifts. The libreta keeps nothing from it.

#### Scenario: One offline player climbs the lighthouse in the fog
- **GIVEN** one offline player with 50 energy on the lighthouse key in fog
- **WHEN** they climb the tower
- **THEN** they still have 50 energy, no route is found and the notice row says why, and once the fog lifts the same climb costs 5 and shows what lies ahead

### Requirement: Shipwreck reef contents
Island `wreck_freighter` SHALL be a generated rocky key (120×72 cells, 1,300–1,700 land cells beside the ship's, a rock shore with a little beach on the west lee, rock and scrub inside) holding four POIs: the freighter's hull (the signature, a ship aground across its east end), the flotsam line, the palms and Ramón's son's raft on the rock shore. The 3×3 camp under the tarp at her bow and the floors of the ship's rooms (survival-meters "Under a ship's deck") are the island's only shade. Aboard lie 8 nails, 3 cans of food, the caldero and 1 or 2 sugars (the galley), 2 cloth and a rope (the camp), and, each only when its own dice lay it, 3 to 5 cigars (the cabin), an old newspaper (the camp) and a hand pump (the passage); the binoculars are one drawer of "The captain's chest". Driftwood lies on the beach (4) and on the rock shore (2), dry grass in the scrub (2). It offers the raft and one or two of the wreck repair, the fishing boat, the dolphins and the sail. It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds and carries every find alone.

#### Scenario: A solo wreck holds a raft and the galley
- **GIVEN** island 5 of `wreck_freighter` generated for a 1-player run, for each of six run seeds
- **WHEN** its pick-ups are counted
- **THEN** every island was accepted, the hull's `poi` line is in its text, the only shaded cells its text names are the camp's 9, nothing lies on the hull's cell, and it holds at least 6 driftwood, 2 inner tubes and 3 rope, and aboard 8 nails, 3 cans of food, the caldero and 2 cloth

#### Scenario: Solo lands under the hull
- **GIVEN** a 1-player run, offline, on a journey whose second island is `wreck_freighter`
- **WHEN** the crossing ends
- **THEN** the ship is drawn over her cells, the camp's 9 cells are shade, and the player picks up the caldero, the cans and the cloth aboard, alone

### Requirement: Shipwreck reef threats
The shipwreck reef SHALL draw land crabs on its shore at night and the reef's sea creatures (morays, reef sharks and El Tigre, its boss) by the same rules as a reef; no coast guard patrol comes to it. With exactly 1 player the same rules hold.

#### Scenario: The patrol never comes to the wreck
- **GIVEN** the content catalog
- **WHEN** the creatures whose island spawn rules match family shipwreck are listed
- **THEN** the land crab, the moray, the reef shark and El Tigre are among them, each by one rule, and the patrol boat is not

#### Scenario: Solo night on the wreck
- **GIVEN** a 1-player run, offline, on island `wreck_freighter` with creatures on
- **WHEN** night falls and the patrol is called
- **THEN** land crabs come out and no patrol boat appears in any phase

### Requirement: The freighter's hull
A chain with a ship (`ChainData.hull`, a deck plan drawn cell by cell in data) SHALL have it laid across the east end of its land. The chain's own land is painted first and moved west until it meets the margin; the ship then lies where every cell of her ground rooms, and the two cells before her open bow, are land, and every flooded cell of hers, and the two cells behind her open stern, are deep water. The berth is drawn among the three nearest the middle of the land. An attempt with no berth is rerolled. The plan's cells become bulkheads, sound deck, rotten plates, bare reef in the ground rooms and deep water where she is flooded; a plate drawn as doubtful is rotten on the plan's chance. The signature POI stands on the plan's anchor. Generation stays an integer draw from the island's seeds, so every peer builds the same ship.

The shipped freighter (`hull_carguero.tres`) SHALL be 24×11 cells: the camp at the bow, on the reef; the galley and the captain's cabin on the north side; the hold on the south; a passage two cells wide down the middle whose fifth to seventh cells are rotten across its whole width; and the flooded engine room astern, open to the sea.

#### Scenario: A ship on every seed
- **GIVEN** island 5 of `wreck_freighter` for each of 40 run seeds
- **WHEN** it is generated
- **THEN** none is the fallback, the ship's cells match her plan, her bow opens on land and her stern on the sea

#### Scenario: Every room can be reached alone
- **GIVEN** a generated shipwreck reef and exactly 1 player on foot at the landing
- **WHEN** the cells they can reach over land, decks and shallows are listed
- **THEN** every cell of the camp, the galley, the cabin, the passage, the hold and the catwalk is among them, and no bulkhead is

### Requirement: Loot in a ship's rooms
A POI's loot row that names a room (`SpawnEntryData.room`) SHALL lie on free cells of that room of the island's ship and nowhere else. A row that names none SHALL lay nothing aboard, and no other POI SHALL stand aboard. On an island without that room the row fits nowhere.

#### Scenario: The galley's nails are in the galley
- **GIVEN** a generated shipwreck reef
- **WHEN** its pick-ups are listed
- **THEN** the nails, the cans, the pot and the sugar lie in the galley, the cloth and the rope in the camp, and no other pick-up lies aboard but the cigars of the cabin, the newspaper of the camp and the hand pump of the passage, where their dice laid them

### Requirement: Set pieces aboard a ship
A ship's deck plan MAY name set pieces and the spot each stands at. On an island made from a chain with such a plan, every peer SHALL have each of them as the island's set-piece cell at that spot of the ship as she lies, worked out from the place of the ship's POI, with no line of its own in the island's text; whether it stands follows the rules of "Set pieces on a drawn island". The spot SHALL lie in one of the plan's rooms, and no pick-up is laid on it. One player offline: the same.

#### Scenario: The same cell from the text
- **GIVEN** a shipwreck reef made for run seed 3 and the layout a client reads from its text
- **WHEN** their set-piece cells are compared
- **THEN** they are the same, in the captain's cabin, and the text names no set piece

#### Scenario: A plan that is wrong
- **GIVEN** a plan whose set piece names a spot in a wall, or no spot
- **WHEN** the plan is checked
- **THEN** the check names that set piece

### Requirement: The captain's chest
Every shipwreck reef SHALL hold the captain's chest (`cofre_del_capitan`) in the captain's cabin, on a sound plate a player reaches on foot. It has three drawers and offers three choices, none of which needs a key, a tool or a teammate: the binoculars, the cast net, or the solar charger. The one who opens a drawer gets that one thing in their bag, or at their feet when it has no room, and the other two lock for the rest of the run. The binoculars no longer lie in the cabin. One player offline can take any of the three.

#### Scenario: Solo takes the net
- **GIVEN** one offline player at the chest
- **WHEN** they pick the cast net
- **THEN** a cast net is in their bag, the chest is closed with its second drawer out, and asking for the binoculars gives nothing

#### Scenario: Two hands
- **GIVEN** a host and a client at the chest
- **WHEN** the client asks for the charger and the host, right after, for the binoculars
- **THEN** only the client gets a thing, and both see the third drawer out

#### Scenario: A joiner
- **GIVEN** a chest with a drawer taken
- **WHEN** a third player joins on that island
- **THEN** they see the same drawer out and cannot open it

### Requirement: The flooded engine room
The freighter's flooded engine room SHALL hold an outboard at the bottom, under the middle of its deep water (the plan's spot `motor`). Three dives raise it. A dive counts once when it spends 3 s on deep water within 1.25 tiles of that middle; the party's dives add up and are kept for the stay. At the third the host lays the outboard as a heavy find on the catwalk, on every peer. The notice row tells each dive that counts and the one that raises it, and a creak is heard from the room. A joiner finds the count as it stands, told as no news. One offline player makes the three dives and drags the outboard out alone.

#### Scenario: Solo, three dives
- **GIVEN** one offline player over the engine with the energy for it
- **WHEN** they dive three times for 3.5 s, coming up between
- **THEN** the notice row says 1/3, then 2/3, then that the motor is up, and the outboard lies on the catwalk

#### Scenario: Solo, out through the ship
- **GIVEN** the outboard on the catwalk and one offline player on all fours
- **WHEN** they drag it forward over the rotten passage
- **THEN** it reaches the camp in the bow and no plate gives

#### Scenario: Two divers and a joiner
- **GIVEN** a host and a client who make the three dives between them
- **WHEN** a third player joins
- **THEN** both the first two saw every dive counted, and the third finds the outboard on the catwalk and the engine without it

### Requirement: The dives' place on a ship
A POI that stands on a ship MAY name the spot of the ship's plan where its dives are made; the content check SHALL name a spot the plan lacks, a called creature with no range to hunt in, a sound the bank lacks, and any of these on a POI with no dives. With no spot named, the dives are made at the middle of the water the POI stands by, as at the blue hole.

#### Scenario: A spot the plan lacks
- **GIVEN** a ship's plan without the spot its POI's dives name
- **WHEN** the content is checked
- **THEN** the check names the POI and the spot

#### Scenario: Every seed
- **GIVEN** shipwreck reefs of six seeds
- **WHEN** the engine room's dives are furnished
- **THEN** each has its middle on deep water joined to the open sea, and its outboard's place on the catwalk

### Requirement: The engine room's warning
A second warning SHALL be painted on the bulkhead by the catwalk: that there is a motor below and three dives raise it, that the noise brings her, and that she does not fit against the wall.

#### Scenario: Read before the first dive
- **GIVEN** one offline player at the after end of the passage
- **WHEN** they look at the bulkhead
- **THEN** the warning reads in their language

### Requirement: Set pieces on a ship's shore
A ship's plan MAY name set pieces that lie on the shore beside her (`shore_pieces`). Each whose dice come up SHALL stand on the shore cell nearest the ship's POI: rock or beach with water on one of its four sides, within 20 tiles of the POI on each axis, two tiles or more off the ship's plan, with nothing standing or lying on it or on the cells to its left and right. Every peer SHALL work the cell out from the island as built, so it needs no line in the island's text and moves nothing the generator laid. An island with no ship has none.

#### Scenario: Every seed
- **GIVEN** shipwreck reefs of eight seeds
- **WHEN** their shore pieces are placed
- **THEN** each has the drowned man on dry shore clear of the ship, within 24 steps' walk of her camp

#### Scenario: The same on a client
- **GIVEN** an island read back from its text
- **WHEN** its shore pieces are placed
- **THEN** they stand on the cells the host's do

### Requirement: The drowned man
Set piece `el_ahogado` SHALL lie on every shipwreck reef's shore, once a run: a man lashed to what is left of his raft. *Cover him with stones* SHALL say that it takes an hour and a half and costs Energía, and take 45 s of the clock and 20 Energía from whoever lays the last stone (refused, with its line, below 25), and give 12 Ánimo to each living player within 10 tiles. *Take the packet and go on* SHALL be done at once and cost each living player within 10 tiles 8 Ánimo. Either SHALL give whoever did it *Las cartas de la Yuma*, and Yunior's uncle's watch too while Yunior travels with the party and the run has not given the watch out.

#### Scenario: A lone player covers him
- **GIVEN** one offline player at 90 Energía and 50 Ánimo beside him
- **WHEN** they choose the stones and stand there when 45 s have passed
- **THEN** the letters are in their bag, they are at 70 Energía and 62 Ánimo, and a grave stands there

#### Scenario: A lone player too tired
- **GIVEN** one offline player at 10 Energía
- **WHEN** they choose the stones
- **THEN** it is refused and he lies as he was

#### Scenario: A lone player takes the packet with Yunior along
- **GIVEN** one offline player at 50 Ánimo travelling with Yunior, the watch not found yet
- **WHEN** they take the packet
- **THEN** the letters and the watch are in their bag and they are at 42 Ánimo

#### Scenario: Two players and a joiner
- **GIVEN** a host and a client beside him
- **WHEN** the client covers him and a third player joins later
- **THEN** both saw the grave made, there is one packet between them, and the third finds the grave

### Requirement: A choice's effect with conditions
An effect of a set piece's choice that names conditions SHALL be done only while they hold for the player who chose; the choice's other effects are done as usual. One that reaches the players nearby is read for each of them.

#### Scenario: Solo, without Yunior
- **GIVEN** one offline player travelling alone
- **WHEN** they cover the drowned man
- **THEN** they get the letters and no watch

### Requirement: The fallen shack
The rental shack SHALL be drawn at its workbench as a kiosk that still stands, its counter open and its roof half gone, at the size of the people beside it. It sorts with whoever stands by it, and turns see-through round every find and every player behind it (art-pass "Nobody is lost behind a building"). Solo: the same.

#### Scenario: Solo, a reef that rolls the board
- **GIVEN** a 1-player reef that offers the board
- **WHEN** it is built
- **THEN** one shack stands at the bench and no find is hidden by it

### Requirement: The tour boat's board
The tour boat SHALL hold one surfboard within 3 tiles with a chance of 30%, rolled on dice of its own, so an island's other finds lie where they would without it. Solo: the same chance.

#### Scenario: Nothing else moves
- **GIVEN** a mangrove key whose boat rolled the board
- **WHEN** it is generated without that row
- **THEN** every other find lies on the same cell

### Requirement: The rafts aground
The reef's empty raft and the shipwreck reef's blue raft SHALL be drawn at the cell where they ran aground, flat on the ground, under every find and every player, and SHALL block nobody. Solo: the same.

#### Scenario: Solo, a reef and a shipwreck reef
- **GIVEN** a 1-player reef and a 1-player shipwreck reef, offline
- **WHEN** they are built
- **THEN** the reef draws one empty raft and the shipwreck reef one blue raft, each at its POI's cell

### Requirement: The rescue's mark
About half of the empty rafts SHALL wear an orange cross, decided by the POI and its cell alone, so every peer and every reload draws the same one. The mark SHALL change nothing but the drawing. Solo: the same.

#### Scenario: A peer that has only the island's text
- **GIVEN** a reef the host generated
- **WHEN** a peer builds it from its text
- **THEN** the peer draws the same raft, marked or not

### Requirement: What the empty raft kept
The empty raft SHALL hold an inner tube with a chance of 70% and a plastic jug with a chance of 50%, one at most of each, rolled on dice of their own, so an island's other finds lie where they would without them. Solo: the same chances.

#### Scenario: Nothing else moves
- **GIVEN** a reef whose empty raft rolled its tube
- **WHEN** it is generated without those two rows
- **THEN** every other find lies on the same cell

### Requirement: Bicycle tubes on the flotsam line
A flotsam line SHALL hold one or two bicycle tubes with a chance of 30%, back after a squall, rolled on dice of their own so the finds the generator lays lie where they would without them. Solo: the same chance.

#### Scenario: Nothing else moves
- **GIVEN** a 1-player reef whose flotsam line rolled its tubes
- **WHEN** it is generated without that row
- **THEN** every other find the generator laid lies on the same cell

### Requirement: The garden's grapefruit
The lighthouse's old garden SHALL hold one grapefruit within 3 tiles, back each dawn. Solo: the same.

#### Scenario: Solo at the lighthouse
- **GIVEN** a 1-player lighthouse key
- **WHEN** it is generated
- **THEN** one grapefruit lies by the old garden

### Requirement: A ship's shade is no cave
An island made from a chain with a ship aground SHALL have no low-tide chamber, no crevice and no tide mark: the shade over rock in her bow is her camp, not a cave. At high tide every cell of her SHALL be the ground it is at low tide, and the walk from her catwalk to the raft site SHALL cross no water. Islands without a ship keep the chamber of their cave. The same with exactly 1 player, on every peer.

#### Scenario: Solo, high tide aboard
- **GIVEN** one offline player on the shipwreck reef of run seeds 10, 13 and 38, where the tide used to flood the bow's door, the camp's floor and the cells between the camp and the passage
- **WHEN** the high tide is in
- **THEN** every cell of the ship is what her plan makes it, and there is a dry way from the catwalk to the raft

#### Scenario: A reef's cave keeps its chamber
- **GIVEN** a reef with a limestone cave
- **WHEN** the high tide is in
- **THEN** its chamber is flooded as before, with its crevice in it

### Requirement: The freighter's lamp
A ship's lamp SHALL hang in the freighter's captain's cabin, dark. A player carrying a fuel jug lights it by holding interact 6 s; a full jug burns the whole night and it cannot be put out. Without a jug its prompt says it needs fuel. The first moment it burns in a lit phase the host sets the run flag `pescador_farol`, and the Miami fisherman meets the run on the Strait. One offline player does it all alone.

#### Scenario: Solo, seen at night
- **GIVEN** one offline player who lit the lamp by day
- **WHEN** night falls
- **THEN** the cabin has light, they read that a boat flashed its lights, and the last crossing has the fisherman in place of the last cutter

#### Scenario: No jug
- **GIVEN** one offline player at the lamp with no fuel jug
- **WHEN** they press interact
- **THEN** nothing happens, and the prompt says it needs fuel

### Requirement: Wreck and flotsam finds
The tour boat (`lancha_turistica`) SHALL lay one flare within 3 tiles of it, the empty raft (`balsa_vacia`) one dry blackout lamp within 4 tiles, and the flotsam line (`flotsam_line`) a fuel drum and a flare, each with chance 0.25, on its sand within 6 tiles. None of these rows comes back after a squall.

#### Scenario: The tour boat's flare
- **GIVEN** the mangrove chain generated at island 3 from any seed
- **WHEN** its pickups are read
- **THEN** exactly one flare lies within 3 tiles of the tour boat

#### Scenario: The empty raft's lamp
- **GIVEN** a reef generated with the empty raft
- **WHEN** its pickups are read
- **THEN** exactly one dry lamp lies within 4 tiles of the raft, and the flotsam line holds at most one drum and at most one flare

### Requirement: Sandbar dune edge runs long and straight
The sandbar's dune SHALL meet the bay's inner beach in long straight runs joined by 45° diagonals that change one column per row, so the slope pieces of "Land edges" draw each diagonal as one straight line: the west side runs straight down column 25 for rows 26 to 45, and the north-west and south-west sides are 45° diagonals. At most one corner of bare dune keeps a square tile. Reshaping the edge only trades dune and beach: the land, the six palms, the bay tips and every other cell's glyph stay where they were. Exactly 1 player, offline, finds the same sandbar with the new edge.

#### Scenario: The straight west run
- **GIVEN** the sandbar's layout
- **WHEN** rows 26 to 45 are read
- **THEN** column 24 is dune (or a palm in it) and column 25 is beach on every one of them

#### Scenario: No square jogs
- **GIVEN** the built sandbar
- **WHEN** every dune cell on whole sand with no brush on it and a corner mask with one corner of land or one corner of water is checked
- **THEN** at most one of them takes its square tile; every other takes a slope piece

#### Scenario: The same land, solo
- **GIVEN** the sandbar built for one offline player
- **WHEN** its view is drawn
- **THEN** its sand layer has 1,750 cells, its three dune palms still stand in the dune, (45, 20), (46, 20), (45, 51) and (46, 51) are beach, and the dune layer draws at least 110 slope pieces

### Requirement: Nails pried from the freighter
A standing POI whose data names what a tool pries out of it (the freighter's hull on the shipwreck reef: nails, two a pull, four pulls a stay, on the target kind `nail_plate`) SHALL have its plates stood on its cell (aboard a ship, on the spot of the plan its data names: the freighter's in the hold) as a fitting when the island is furnished, on every peer at the same path. With a tool in hand whose verb works that kind (the pliers' PRY_NAILS: a 4 s hold that wears the pliers one use), a player's completed hold gives them the pull's count of the item, or as much as fits in their bag, and the plates keep the rest. Once every pull's units are gone the plates are bare for the stay. With bare hands or any other tool the prompt says it takes pliers and a press does nothing. Bare, the prompt says no nails are left. The plates draw a rusted strip with nail heads by the share still in it; drawing never changes the simulation. The nails the galley lays are still laid. Solo: the one offline player pries the nails alone.

#### Scenario: Solo pries two nails
- **GIVEN** one offline player on the shipwreck reef beside the freighter's plates, pliers in hand
- **WHEN** they hold interact 4 s
- **THEN** two nails go into their bag, the pliers lose one use, six nails stay in the plates, and no message was sent

#### Scenario: Bare hands read what it takes
- **GIVEN** a player beside the plates with nothing in hand
- **WHEN** the prompt is shown and they press interact
- **THEN** the prompt reads that it takes pliers to pry the hull's plates, and nothing changes

#### Scenario: Four pulls strip it
- **GIVEN** a player with pliers in hand
- **WHEN** they complete four pulls and try a fifth
- **THEN** they hold eight nails, the prompt reads that no nails are left in the hull, and the fifth gives nothing

### Requirement: Heavy finds and the people
No standing NPC and nobody and nothing of a balseros camp SHALL be placed on a cell where the island lays a heavy find (the rolled one or a POI's own) or on the eight cells round it, so that the find is seen and the interact button tells the two apart. The finds keep their cells. The same for one offline player as for four.

#### Scenario: Solo talks to El Loco
- **GIVEN** one offline player on the rocky cay, on either of its faces
- **WHEN** they stand at El Loco's feet and press interact, then at the battery's cell
- **THEN** the first talks to him and the second takes hold of the battery, which lies two tiles or more from him

### Requirement: A scene once a run
A paraje MAY be marked as met once a run. The parajes of a chain so marked SHALL be shuffled once with the run seed and dealt round the stops of the journey that may hold the chain, the last stop first; an island of the chain SHALL lay only those dealt to its stop, by the rules every paraje follows. An island at no such stop may lay them all. Every peer reads the same deal from the run seed, and nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Two reefs, no scene twice
- **GIVEN** one offline player and run seeds whose reefs are islands 3, 4 and 5
- **WHEN** the three reefs are generated
- **THEN** no scene marked once a run stands on two of them, and each reef lays at least one

#### Scenario: Every scene has its turn
- **GIVEN** the reef's nine scenes and 40 run seeds
- **WHEN** the deal is read for islands 3, 4 and 5
- **THEN** each island is dealt three, all nine are dealt in every run, and each scene comes to each island on some run

### Requirement: A roof is no cave
The low-tide chamber SHALL open only beside shade over rock that the island itself was generated or drawn with: a cave, or a building of its own, where it is told as a hollow in the rocks (weather-daynight "A hollow with no cave is told as one"). The shade of a route's starter (the car run aground) and of a paraje SHALL open none, on whatever ground it falls. The same with exactly 1 player, offline.

#### Scenario: Solo by the stranded car
- **GIVEN** one offline player on a blue-hole reef, which has neither a cave nor a building of its own, with a stranded car whose shade falls on rock
- **WHEN** the tide comes in
- **THEN** no cell of rock near the car floods

### Requirement: A reef's own name
A shape family MAY have a name and a landing line in both languages, and the standing POI the line points at. A standard island of a chain with families SHALL take its family's name, kept beside the island's text, so its text and hash are as they were; a chain variant SHALL keep its own. The reef's five families SHALL each have a name and a line. The fork's words name the chain, not the family. The same with exactly 1 player, offline.

#### Scenario: Solo, the reefs of a run have different names
- **GIVEN** one offline player and run seeds 1 to 20
- **WHEN** the plain reefs of each run are generated
- **THEN** no two of a run have the same name, and each has the same hash as with the name left out

#### Scenario: The hole keeps its name
- **GIVEN** a reef cay that draws the blue hole
- **WHEN** it is generated
- **THEN** it is named "El hoyo azul"

### Requirement: Another sign on the next island
A paraje MAY list further signs, each in Spanish with its English. The run seed SHALL roll which of its signs comes first, by a seeded integer draw, and each island of the journey SHALL take the next, so two islands in a row that stand the same paraje never say the same, on every peer alike. A paraje met once a run stands with its first sign. What a player reads there is the one of its signs they have not read ("What a sign says next time"), looking from the one that stands. The camp of the ones who left has five signs; the stranded boat and the raft for sale have three each. A sign SHALL promise nothing that may not lie there: the raft for sale says of its rope, which half of them have, that it may be gone. The same with exactly 1 player, offline.

#### Scenario: Solo at the second camp
- **GIVEN** one offline player who read the camp's sign on island 1
- **WHEN** they find a camp of the ones who left on island 2
- **THEN** its sign is another one's

#### Scenario: One sign only
- **GIVEN** a paraje that lists no further signs
- **WHEN** it stands on any island
- **THEN** it says its one sign

#### Scenario: Solo at the camp in the next run
- **GIVEN** one offline player who read one of the camp's signs in an earlier run
- **WHEN** they read a camp that the run seed gives the same sign
- **THEN** they read another one's

### Requirement: Nothing to read under the raft
The ground the raft is drawn over SHALL be the four cells from its site toward the land beside it and the four behind them. On a chain whose raft is tied at the water's edge (the buoy), the raft's site SHALL be one from which that ground holds no cell as far from the water as the signature POI asks for, so the mast is never hidden. The domino box and its clue SHALL never be laid on that ground. The same with exactly 1 player, offline.

#### Scenario: Solo on the buoy
- **GIVEN** one offline player on any run's buoy, with their raft tied on the rim
- **WHEN** they look at the deck
- **THEN** the raft lies clear of the mast and the painted channel shows whole

#### Scenario: Solo by the domino box
- **GIVEN** one offline player on an island that holds the domino box
- **WHEN** the box and its clue are laid
- **THEN** neither is under the raft

### Requirement: Every thing within a hand's reach
Every fixed thing a player can use SHALL have a spot a player can stand on where the interact button is its own. To that end nobody and nothing the host stands or lays after the island is built (NPCs, balseros' camps, slogans, the domino box and its clue) SHALL be on the ground the raft is drawn over or on the cells round its site, on or beside the cell of a carrier other than their own, or on the cell of the manual's stand or pages, the place of Ánimo or a buried cache; an NPC with no other cell to stand on stands as if none of these were there. The manual's stand and pages SHALL lie more than two tiles off every cell the raft is drawn over, where her work would answer before them, and at least two tiles from the place of Ánimo and the heavy finds, and the place of Ánimo at least two tiles from the heavy finds; one drawn too near goes to the nearest free cell that is not, and the others stay where they were drawn. The raft's jobs SHALL open on a side with no palm where there is one. Every peer finds the same cells. The same with exactly 1 player, offline.

#### Scenario: Solo, everything answers
- **GIVEN** one offline player on islands of several run seeds, with the raft's site and again with the raft built
- **WHEN** every spot round each fixed thing is tried
- **THEN** each thing has one where the button is its own, and each way off the island has one on the beach

#### Scenario: Solo lifts the find by the shrine
- **GIVEN** one offline player on a reef whose shrine is drawn on the cell of its heavy find
- **WHEN** the island is furnished
- **THEN** the shrine stands two tiles or more from the find, which can be taken hold of

#### Scenario: Solo reads the page by the raft
- **GIVEN** one offline player on the island that holds the manual, in a run whose dice draw a page on the ground the raft is drawn over
- **WHEN** they stand on the page
- **THEN** it lies where the raft no longer answers, and the button picks it up

### Requirement: A place is told
The first time ever that a player on their feet comes within 6 tiles of a place that stands on the island and has words of its own, the libreta's card SHALL show that player the place's name over those words, in the player's language. The place told SHALL be kept in that install's profile and never told again, on that run or a later one. It SHALL wait while another page is on the card, and SHALL NOT be told on an island whose variant has broken that place. Every standing place SHALL have a name and words that fit the card whole in Spanish and in English. It SHALL be local to each player: nothing is sent and nothing in the simulation reads it. With exactly 1 player, offline, it SHALL be the same.

#### Scenario: Solo, the quarry the first time
- **WHEN** a player alone comes near the rocky key's quarry for the first time ever
- **THEN** the card shows "La cantera" and its words, and the profile keeps it

#### Scenario: Told already
- **WHEN** that player comes near a quarry again, on this run or another
- **THEN** nothing is shown for it

#### Scenario: A page is being read
- **WHEN** the island's own line is on the card as the player comes near
- **THEN** the place waits until the card is free

#### Scenario: The well without a rope
- **WHEN** a player comes near the well of the dark lighthouse
- **THEN** the well is not told there

### Requirement: The yacht flat's painter
The painter of layout rule `YACHT_FLAT` SHALL paint the reef painter's ground and then lay one flat of shallows off the island's long north or south coast: the water within 18 columns and 14 rows of the flat's middle and 13 cells of the land (one less a column past the eleventh), at least 4 cells from the grid's edge, the middle lying 8 cells from the land and at least 28 columns from the middle of the lee beach. Only deep water becomes shallows: the land, its count and every distance to water are the reef painter's. It SHALL mark six berths on the flat, within 14 columns and 10 rows of its middle so that all lie off one coast, each 6 to 10 cells from the land, the first at 6, and at least 6 tiles from every other, and an attempt with no such coast or no room for six paints nothing and fails. A POI whose placement is `BERTH` stands on one of the berths the painter marked, and nowhere else. The party's size changes nothing.

#### Scenario: Only the sea changes
- **GIVEN** the same dice handed to the reef painter and to the yacht flat's painter
- **WHEN** both paint
- **THEN** every cell that differs was deep water and is shallows, the land counts are equal, and six berths lie in the shallows six or more tiles apart

#### Scenario: No room
- **GIVEN** a chain whose island is too short for a flat 28 columns from its beach
- **WHEN** the painter runs
- **THEN** it paints nothing and gives one reason

### Requirement: The yacht graveyard
The shipwreck reef SHALL list the variant `yates` (weight 0.5 against the freighter's 1.0), named "El cementerio de yates", painted with the yacht flat. It places the six yachts on the berths, the flotsam line, the palms and Ramón's son's raft, and no freighter: no hull, galley, ship rats or nailed plates. It offers the chain's routes, its wreck row with a hint of its own, and the board at weight 0.5, whose starter, the yacht club's shed (`caseta_club`: a workbench under a 3×3 roof with a tarp, a hardwood and 2 rope, and no board), stands only when the board is offered. Run seed 0 gives the freighter, whose text and hash are what they were. Exactly 1 player can build a raft from what lies ashore, with no dive.

#### Scenario: A solo graveyard
- **GIVEN** island 5 of a 1-player run with the yachts drawn, for each of twenty run seeds
- **WHEN** it is generated
- **THEN** no island is the fallback, each holds six yachts in the shallows 6 to 10 tiles from the land and more than 14 from the landing, the blue raft, and at least 6 driftwood, 2 inner tubes and 3 rope ashore

#### Scenario: The board
- **GIVEN** a yacht graveyard that offers the board
- **WHEN** its pick-ups ashore are read
- **THEN** the club's shed stands with its tarp, hardwood and rope, and no surfboard lies ashore

### Requirement: The six yachts
Each yacht SHALL be a standing POI that is a vault under water, holding: *Miss Hialeah* a surfboard; *Dulce Vida* 3 cans of food, a sugar and 2 beers; *Segunda Hipoteca* 8 nails, 2 resin and pliers; *Viento Prestao* a tarp, 2 rope and 2 cloth; *Pulmón Libre* fins and a wetsuit scrap; *Cero Impuestos* binoculars, 2 flares and a bottle of rum. Its goods are seen from outside: a player who comes within 9 tiles of a shut yacht reads what it holds, once a stay each, nearest first and one note at a time, after one note that says how a yacht is opened and that the bank takes three. Nothing is read once no more may be opened.

#### Scenario: Read from the shore
- **GIVEN** one offline player standing on the dry ground nearest a yacht 6 tiles out
- **WHEN** they stay there
- **THEN** they read how a yacht is opened, and then what that yacht holds, without swimming

### Requirement: Three yachts of six
A dive that spends 3 s within 2.5 tiles of the middle of a shut yacht SHALL open it: its goods go into the diver's bag and what does not fit floats up where they dive, on the host. A dive opens one yacht at most; coming up first, or swimming off to another, starts from nothing; swimming on top does nothing. The party's dives add up, and with the third yacht open the sand buries the rest for the stay. Exactly 1 player makes all three dives.

#### Scenario: Three dives alone
- **GIVEN** one offline player with 30 energy or more
- **WHEN** they dive 3.5 s at three yachts in turn
- **THEN** the three are open, their goods are the player's or afloat beside them, the other three are buried, and a fourth dive opens nothing

#### Scenario: Four divers at once
- **GIVEN** four players diving at four yachts in the same three seconds
- **WHEN** the time is up
- **THEN** three yachts are open and three are buried

#### Scenario: A solo diver beside the bow
- **GIVEN** one offline player diving two tiles from the middle of a shut yacht, beside its bow
- **WHEN** they stay down 3 s
- **THEN** its hatch is forced

### Requirement: The cay has no box and no slogans

The secret cay SHALL have no domino box, no clue, no painted slogans and no found note, whatever number it carries. The island that had them SHALL keep them: the party that comes to it again finds them, an opened box still open. The same with one player offline.

#### Scenario: A lone player goes to the cay and comes back
- **GIVEN** one player offline who opened island 4's box and left for the secret cay
- **WHEN** they look about the cay, and later stand on island 4 again
- **THEN** the cay has no box and no clue, and island 4 has its box, open

#### Scenario: A client on the cay
- **GIVEN** a host and a client who leave island 5 for the secret cay
- **WHEN** the cay loads
- **THEN** neither sees a slogan or the note

### Requirement: A big building hides more ground
A place whose building is bigger than a house SHALL say how many cells past each side of its roof and how many rows behind it the picture hides. Nobody SHALL be stood on that ground and no box, clue or slogan put there; for every other building the ground is a house's. What the generator lays SHALL NOT move.

#### Scenario: Solo, the slogans of the hotel's key
- **GIVEN** a 1-player run on the storm key's hotel
- **WHEN** the island's five slogans are put
- **THEN** all five stand and none is behind the hotel

### Requirement: Faster ways make the same island
A shorter way of working out an island SHALL give what the plain rule gives: a ring is the Chebyshev distance to the nearest source, a walk is the shortest there is over the ground's costs, and a map read by its bare ground glyphs at once is the map read cell by cell. For a run seed, a chain and an index the layout, its hash, its attempts and their failures SHALL be the same before and after such a change. With exactly 1 player, offline, it is the same.

#### Scenario: The rings and the walks
- **GIVEN** small grids of every share of sources and of ground, one of a single row among them
- **WHEN** the rings and the walk are worked out
- **THEN** each equals the one found by trying every source and every step

#### Scenario: A map read at once
- **GIVEN** every handmade island
- **WHEN** it is read
- **THEN** its ground, palms, animals, signs and what lies about are those of reading each cell by itself

### Requirement: The hollow is not behind the cave
The cave's inner chamber (The low-tide chamber) and its tide mark SHALL NOT lie on ground that the cave's rock hides (four rows up from the back of its roof and a cell past each side) while the island has other cells that will do. Every peer works out the same cells from the island alone. With exactly 1 player, offline, it is the same.

#### Scenario: Reefs and rocky keys
- **GIVEN** reefs and rocky keys at islands 3 to 5 for several run seeds
- **WHEN** each chamber is worked out
- **THEN** its first cell, which holds the find, is on ground the cave's rock does not hide, and there is a chamber wherever there was one

### Requirement: Something left far inland
On the journey's islands 3 and 4 (`inland_pieces_tuning.tres`: `islands`), generated from the reef, mangrove, rocky key or lighthouse chain, one set piece SHALL stand far from the landing, on every peer with no message. Which one SHALL come from the tuning's pieces shuffled by the run seed, one an island in that order, so a run never holds the same one twice while others are left; ground without `room` for a `wide` piece SHALL take the last piece dealt instead. Its cell SHALL come from dice of the island's own rows, among the cells whose walk from the first landing cell is between `walk_share` of the walk to the island's farthest ground (0.5 to 0.85) and within `walk_tiles` (28 to 55), with the ground of `room` round it (else `small_room`), 6 tiles clear of the island's places, out of the reach of a boat's keeper (`kept_routes`: more than 19 tiles from El Viejo's skiff), 4 of its creatures' posts and 2 of everything else that stands; with none so far, the farthest that is clear. The cell SHALL count among the island's taken cells. No terrain, place, pick-up or route of the island SHALL move for it. Run seed 0 stands none.

Each piece SHALL be a set piece with three choices, named with what they give, of which one is taken: *La que no salió* (a tarp and a rope; 4 nails, a chismosa and a rope; or 2 inner tubes and 2 ropes), *La maleta de la suegra* (3 cans; 2 suero casero; or 3 aloe and 2 rags) and *La cápsula del tiempo* (2 flares; a lighter and 2 torches; or +15 Ánimo to every player within 6 tiles). With any of them come the two coconuts tied to the rag's pole. What is given SHALL lie on the ground before it. A choice closes it for the run.

#### Scenario: Solo, the walk pays
- **GIVEN** one offline player on island 3 of a run whose number deals the raft that never left
- **WHEN** they walk to it, press interact and choose "La vela"
- **THEN** a tarp, a rope and two coconuts lie before it, it stands in pieces without its sail, and it can't be chosen from again

#### Scenario: Two islands, two things
- **GIVEN** the runs 1 to 200
- **WHEN** islands 3 and 4 are dealt
- **THEN** the two pieces are never the same, and each of the three comes in more than a quarter of the runs on each island

#### Scenario: No room for a raft
- **GIVEN** a mangrove island where the run's number deals the raft that never left
- **WHEN** the island loads
- **THEN** the run's third piece stands there

#### Scenario: Nothing else moves
- **GIVEN** any island of those chains
- **WHEN** it is made
- **THEN** its text and its hash are what they were before this change

#### Scenario: Two players
- **GIVEN** a host and a client on the same island
- **WHEN** the client chooses the children's letters with the host beside them
- **THEN** both gain 15 Ánimo, and both see the capsule open without its letters, as does a player who joins later

### Requirement: A rope for a raft too loose to leave
A chain SHALL be able to name a loose-raft kit (`ChainData.loose_raft_kit`): when the party's raft lands there standing but under the line at which a launch is refused, the host lays the kit on the land nearest the raft, one pick-up per item. Every chain's kit is empty but the final bar's, which is one rope, so that with the bar's driftwood the raft can be mended once and launched. A raft that can launch finds no kit. With exactly 1 player, offline, the lone player finds the same rope.

#### Scenario: Solo lands on the bar with a raft that would be refused
- **GIVEN** a solo player, offline, whose raft lands on a final bar at under 30 integrity and above 0
- **WHEN** the island is loaded
- **THEN** the raft stands, one rope lies on the bar with its driftwood, and one mend takes the raft past the refusal line

#### Scenario: Solo lands on the bar with a raft that can leave
- **GIVEN** a solo player, offline, whose raft lands on a final bar at 30 integrity or more
- **WHEN** the island is loaded
- **THEN** no rope lies on the bar

### Requirement: The dive says how it is done
Whoever swims where a dive would raise a prize or open a hatch SHALL be told which button to hold, or to press once where one press keeps them down (the option, and any touch screen), on the device in use, until a dive has worked on that island. Whoever comes up from there before it gave SHALL be told that they came up too soon; or, when the air ran out, to go down again right over it. Whoever has not the strength a dive starts with SHALL be told to float until they get their breath, in the place of any of these.

#### Scenario: Solo, over the engine
- **GIVEN** one offline player who swims over the outboard in the freighter's engine room
- **WHEN** they have made no dive yet
- **THEN** the notice says to hold the dive button and stay under, once and not every frame

#### Scenario: Solo, a tap
- **GIVEN** the same player
- **WHEN** they come up after half a second
- **THEN** nothing is counted and the notice says they came up too soon

#### Scenario: Solo, they know how
- **GIVEN** one offline player who has opened a yacht's hatch
- **WHEN** they swim over the next one
- **THEN** the notice does not explain the dive again

#### Scenario: Solo, one press
- **GIVEN** one offline player with "Agacharse y correr con un toque" on
- **WHEN** they swim over the engine
- **THEN** the notice says to press the dive button once and stay under

#### Scenario: Solo, worn out
- **GIVEN** one offline player over the engine with 10 of energy or less, or winded
- **WHEN** they swim there, or come up from a dive that raised nothing
- **THEN** the notice says that without strength nobody dives, and to float without swimming

#### Scenario: Solo, out of air
- **GIVEN** one offline player whose dive began to one side of the engine
- **WHEN** the air runs out with nothing raised
- **THEN** the notice says so, and to go down again right over it

### Requirement: An island kept is the island asked for
An island made ahead or kept in memory SHALL be handed out only for the run seed, stop and journey it was made for. The same holds for exactly 1 player, offline.

#### Scenario: Two journeys, one seed
- **GIVEN** exactly 1 player, offline, and two journeys that may both stop at a reef on island 3
- **WHEN** the reef of one is made and then the other's is asked for with the same seed
- **THEN** each gets its own

### Requirement: No find lies in the raft's site
A find that the map of a drawn island (the sandbar, the coast cay, the secret cay, and their other faces) puts on the ground the picture of the raft's site covers SHALL be laid beside it, on the nearest free land at least a tile away from that ground and not north of where it lay (there the words over whoever works at the site would cover it), at the water's edge when it lay there, the same on every peer. When there is no such land within twelve steps it SHALL stay where the map put it. The map, the seeds and every other find do not change, and a generated island lays its finds by its own rules. On every island a salt crust or the old net ("Salt crusts and the old net") that the dice put on that ground, a tile from it or on a find laid beside it SHALL lie on the nearest cell its own rules allow instead, so whoever comes to work at the raft is offered the raft. The same with exactly 1 player, offline.

#### Scenario: Solo on the sandbar
- **GIVEN** exactly one player offline on the sandbar, whose map draws a board and a rope where the raft goes up
- **WHEN** the island is built
- **THEN** neither lies in the site, both lie on free sand within a few steps of it, and all the island's finds are there

#### Scenario: Solo, salt by the last raft
- **GIVEN** exactly one player offline on a final sandbar whose dice put a salt crust beside the raft's site
- **WHEN** they stand at the site
- **THEN** the words over them offer the raft, and the crust lies farther along the water

### Requirement: What left in a friend's bag
When a player leaves an island with raft materials in their bag and no raft of it goes with them (rowed away by the guard, gone from the run, or off by another route), while living players stay and no raft stands there, the host SHALL lay again as many of those materials as left, and no more than the players who stay fall short of a raft with what the site holds, what they carry and what lies on the island. Everyone rowed away from this island by the guard, who comes back, counts among them. The pieces SHALL lie on the cells the island first laid them on. Everybody on the island SHALL read "La marea trajo de vuelta lo que Papo llevaba pa' la balsa." when something was laid. One who quits and comes back later still has what they left with. An island that never laid all of a raft's materials brings nothing. Solo: nobody stays, so nothing is laid and nothing is said.

#### Scenario: Caught with the tubes
- **GIVEN** three friends on the lighthouse key, Papo with 2 inner tubes, chela with 1 and none on the ground
- **WHEN** the guard rows Papo away
- **THEN** 1 inner tube lies on the island again, and Yuni and chela read that the tide brought it back

#### Scenario: Quitting with the tubes
- **GIVEN** the same island, Papo with both tubes
- **WHEN** Papo has left the run
- **THEN** 2 inner tubes lie on the island again

#### Scenario: Solo loses nothing to nobody
- **GIVEN** exactly one player, offline
- **WHEN** their run ends
- **THEN** the island lays nothing

#### Scenario: Two caught together
- **GIVEN** three friends on the lighthouse key, whose raft for three takes 5 rope, two of them with 3 each and none on the ground
- **WHEN** the guard rows both away in one boat
- **THEN** 5 rope lie on the island

### Requirement: What a sign says next time
Whoever reads a sign with more than one text SHALL get, on their own screen, the first of its texts they never read, in this run or an earlier one of their profile, looking from the one it stands with on, and once all were read the one read longest ago. Read again in the same run, after a capture or in a run gone on with too, it SHALL say what it said the first time. Signs that stand with the same words are one sign. Nothing is sent. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the first board run after run
- **GIVEN** one offline player with a new profile
- **WHEN** they read the first board in each of four runs, on either sandbar
- **THEN** it says its plain text, then the second, then the third, then the plain one again, each with the ninety miles, the raft's parts and the night

#### Scenario: Solo, back on the coast cay
- **GIVEN** one offline player who read the crossed sticks, was captured and sent back, and lands on the coast cay again
- **WHEN** they read the sticks
- **THEN** they say what they said the first time

#### Scenario: Solo, two niches in one run
- **GIVEN** one offline player who read the Virgin's niche on island 3
- **WHEN** they look at another one on island 5
- **THEN** its text is another

#### Scenario: Two players at one board
- **GIVEN** a host with a new profile and a client whose player read the first board in an earlier run
- **WHEN** each reads it
- **THEN** the host's player reads the plain text, the client's the second, and nothing is sent

### Requirement: Every text of a sign says what it teaches
A sign's further texts SHALL be data of the sign, outside the island's own text and hash, in Spanish and English, each whole in the sign note. What is painted there and what the sign teaches SHALL be in every one of them. The sandbar's first board, the Virgin's niche and the broken raft SHALL have three texts; the coast cay's and the fishing village's signs, the twin sandbars' channel, the antenna, the pole of names, the dead light, the refrigerator and the blue hole two each.

#### Scenario: Solo, the wall that tells of the light
- **GIVEN** one offline player who read the guard post's wall in an earlier run
- **WHEN** they read it in this one
- **THEN** the painted slogan is the same, what is scratched under it is other words, and they still say to tie down flat or paddle out of the light when it finds you

### Requirement: Who opened the locked box
When the locked box opens, whoever opened it SHALL read what the lock did, and every other player on the island SHALL read who opened it, that it was the domino padlock, and whether it was opened without a sound or broken with a noise, each in their own language. A player off the island SHALL read nothing. The message SHALL carry the peer, never the words. Solo: the lone player reads what the lock did.

#### Scenario: A friend dials the code
- **GIVEN** a host and a client, Papo, on the box's island
- **WHEN** Papo sets the right faces
- **THEN** he reads "El candado cedió sin un ruido." and the host reads "Papo abrió una caja con candado de dominó, sin un ruido."

#### Scenario: Solo opens it
- **GIVEN** one offline player at the box
- **WHEN** they set the right faces, or break it
- **THEN** they read "El candado cedió sin un ruido." or "El candado saltó. Lo oyó medio cayo."

### Requirement: Each box its own paper
The clue of each dominoes box of a run SHALL be worded in a way that no other box of that run has, while there are as many ways as boxes. The run seed draws the first, so another run starts with another. Every peer reads the same one. Solo, offline, the same.

#### Scenario: Solo finds two boxes in a run
- **GIVEN** one offline player who reaches two islands with a box
- **WHEN** they read the paper by each
- **THEN** the two are worded in different ways
