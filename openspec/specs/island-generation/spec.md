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
The generator SHALL produce a grid of the chain template's size (96×64 unless the template says otherwise) with a landmass shaped by the template's layout rule from seeded integer steps, never floating-point noise, with its land cell count inside the template's land band, no land inside the template's edge margin, and no land cell farther from water than the template allows. With exactly 1 player the landmass is the one 4 players get.

#### Scenario: Sandbar
- GIVEN chain = sandbar
- WHEN an island is generated
- THEN land is 10–20% of tiles, there is no interior biome beyond dune, and no tile is more than 6 tiles from water

#### Scenario: The reef cay's landmass
- GIVEN a 1-player run, offline
- WHEN island 3 of `reef_traps` is generated for each of 200 run seeds
- THEN every island is 96×64 with 1,000–1,300 land cells (16–22% of its cells) in one 4-connected landmass, no land within 8 cells of the grid's edge, every land cell within 10 tiles of water, every water cell within 2 tiles of land is shallows and every other water cell is deep, the shore band is 2–4 tiles deep with beach on the west-facing coast and rock elsewhere, and rock covers 20–40% of the interior beyond it with scrub on the rest

### Requirement: Biome rules
Mangrove tiles SHALL only touch shallow or brackish water. Rock chains SHALL have cliff edges (impassable from the low side). Lagoons SHALL be enclosed shallow water with one channel.

#### Scenario: Lagoon and mangrove rules
- GIVEN a generated island with a lagoon and mangrove
- WHEN its tiles are checked
- THEN the lagoon is enclosed shallow water with exactly one channel, and no mangrove tile touches water other than shallow or brackish

### Requirement: POI placement
The generator SHALL place 3–6 POIs from the chain's table (`docs/ISLANDS.md`) honoring: minimum distance 12 tiles between POIs, shoreline access for boats/wrecks, no duplicate kinds, at most one set piece. Guaranteed POIs (e.g. binoculars cairn on rock) SHALL always be placed. The table is the chain template's: its signature and guaranteed POIs first, then the rolled ones by their chances; a rolled POI that finds no valid spot is skipped, never forced.

#### Scenario: Rock island POIs
- GIVEN chain = rock
- WHEN an island is generated
- THEN it has 3–6 POIs from the rock table, at least 12 tiles apart, no two of the same kind, at most one set piece, and the binoculars cairn among them

#### Scenario: The reef cay's POIs
- GIVEN a 1-player run, offline
- WHEN island 3 of `reef_traps` is generated for each of 200 run seeds
- THEN every island has the lobster traps, the limestone cave and the flotsam line, 35–65% of the islands also have a palm grove and the rest have no palms, no two POIs are of the same kind, every pair of POI anchors is at least 12 tiles apart, and no island has a set piece

### Requirement: Escape routes
Each island SHALL expose 2–3 escape-route POIs chosen from the chain's allowed list, with at least one always-buildable route (raft) unless the chain says otherwise. An island set up for exactly one living, connected player SHALL also expose at least one reachable route that needs no background skill and no starting item (docs/GAME_DESIGN.md §10), even where the chain overrides the raft rule. Solo otherwise uses the same base numbers as co-op. An off-graph handmade layout (the secret cay, secret-cay) exposes only the routes its layout lists instead of 2–3; the cay lists only the raft, which one player with an empty inventory can gather, build and launch, so it meets the solo guarantee. (Changes docs/ISLANDS.md "Each island rolls 2–3 escape routes" for off-graph layouts.)

#### Scenario: Raft always offered
- GIVEN a chain that does not override the raft rule
- WHEN an island is generated
- THEN it exposes 2–3 escape-route POIs from the chain's allowed list, one of them the raft

#### Scenario: Solo island where the chain drops the raft
- GIVEN a 1-player run whose only player is a Músico, and a chain whose allowed list overrides the raft rule
- WHEN island 5 is generated
- THEN at least one of its 2–3 escape routes needs no background skill and no starting item, and is reachable from the player spawn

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
A generated island SHALL be rejected and regenerated if any POI is unreachable from the player spawn by land+shallows, or if no escape route is reachable. The player spawn is the first landing cell. No check depends on party size: the island that passes for one player is the island for four.

#### Scenario: Unreachable POI
- GIVEN a generated island where one POI cannot be reached from the player spawn by land and shallows
- WHEN validation runs
- THEN the island is rejected and regenerated

### Requirement: Handmade sandbar
The first island of every run SHALL be the handmade sandbar (*el banco de arena*, `docs/ISLANDS.md` §1), read from an island layout data file, not generated: an open crescent of beach, dune and sea-grape brush opening east, in shallows and deep water, larger than the 640×360 view, with 940–1,100 land cells, land 10–20% of its cells and no land cell more than 6 tiles from water. Its arc is about 90 tiles along the middle, a walk of about 22–25 s for one player at the walking speed (4 tiles/s). Moving or adding a palm, a pick-up or a spawn point SHALL need only a data change.

#### Scenario: The sandbar is data
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it is larger than 640×360 px, it has 940–1,100 land cells, 10–20% of its cells are land, and no land cell is more than 6 tiles from water

### Requirement: Sandbar contents
The sandbar SHALL hold the ruined hut, a palm grove, the flotsam line and tide pools (always there until a tide exists), spread along the crescent: the hut on the north horn, the palm grove mid-arc (every palm at least 20 tiles from the hut), the tide pools on the south horn, the flotsam line on the inside curve and the raft build site on the beach where the flotsam lands. Every pick-up, palm, tide pool, the workbench and the raft build site SHALL be reachable on foot or wading from every spawn point, so exactly 1 player, offline, can reach and take all of it alone. The island holds 3 rope in all (1 on the flotsam line, 2 in the hut) so a player can build the raft on day 1.

#### Scenario: The sandbar loads
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it has 6 palms holding 10 coconuts in all (`docs/ISLANDS.md` "Resource rules"), one workbench, the hut's cells are the only shaded cells, and its pick-ups are 1 tarp, 2 driftwood, 1 knife and 2 rope in the hut, 2 inner tubes, 3 plastic jugs and 1 rope on the flotsam line, 6 driftwood on the beach and 3 dry grass on the dune

#### Scenario: Everything is in reach of a lone player
- GIVEN the built sandbar and its solo spawn point
- WHEN paths over land and shallows are checked from that point
- THEN every palm, pick-up, tide pool, the workbench and the raft build site can be reached, and the same holds from every co-op spawn point

#### Scenario: A lone player's walks
- GIVEN one offline player at the solo spawn point, walking at 4 tiles/s
- WHEN the shortest walk over land and shallows is measured
- THEN every palm is 6–11 s away, the raft build site 4.5–8 s and every tide pool 13–17.5 s, and the far horn is 15 s or more

### Requirement: Palm climbing
A player SHALL gather a coconut by holding interact on a palm that still has one for the timed-interaction hold (2 s): the host puts 1 coconut in their inventory and takes 5 energy from them. A palm with no coconut left, or a player whose inventory cannot take the coconut, gains nothing and pays nothing. Climbing needs no teammate; exactly 1 player can take all 10 coconuts alone.

#### Scenario: A solo player climbs every palm
- GIVEN one offline player at energy 100 on the sandbar with room for 10 coconuts
- WHEN they climb the 6 palms until none has a coconut left
- THEN they hold 10 coconuts, their energy is 50 and climbing again gives nothing and costs nothing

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
- THEN the island is the sandbar, the player is at its solo spawn point, and the hut's 4 pick-ups, the flotsam line's 6 pick-ups and the 6 palms are there

#### Scenario: Hosted run on the sandbar
- GIVEN a host and a client in the lobby
- WHEN the host begins the run
- THEN both are on the sandbar at co-op spawn points 20–30 tiles from the next in join order, and the client sees the same pick-ups as the host

#### Scenario: A client's pick-up is applied by the host
- GIVEN a hosted sandbar run and a client next to an inner tube
- WHEN the client interacts with it
- THEN the host puts the tube in the client's inventory, the client's inventory shows it, and the tube is gone on both peers

### Requirement: Handmade coast cay
The second island of every run SHALL be the handmade coast cay (*el cayo de la costa*, `docs/ISLANDS.md` §2, base variant), read from a layout data file, not generated: beach, dunes, a rocky point and a small brackish lagoon, larger than the 640×360 view, with 1,000–1,150 land cells (16–22% of its cells) and no land cell more than 6 tiles from water. Its long axis is about 60 tiles. The layout names its chain family (coast) and no next island yet. Exactly 1 player changes none of this.

#### Scenario: The coast cay is data
- GIVEN the coast cay layout file
- WHEN the island is built
- THEN it is larger than 640×360 px, it has 1,000–1,150 land cells, 16–22% of its cells are land, no land cell is more than 6 tiles from water, and its chain family is coast

### Requirement: Coast cay landing
The coast cay SHALL have a landing of 4 beach cells, every pair at most 5 tiles apart, read from its layout; players land on them in join order, and the first is also where a lone arrival stands. Moving or adding a point of interest, a pick-up or the landing SHALL need only a data change. Exactly 1 player lands alone on the first cell.

#### Scenario: The landing
- GIVEN the built coast cay
- WHEN its landing cells are read
- THEN there are 4, all beach, every pair at most 5 tiles apart, and the first is where a lone arrival stands

### Requirement: Coast cay contents
The coast cay SHALL hold the observation post on the rocky point (4 nails, 1 mirror; a dead radio and two wall slogans as signs; the only shade), the lagoon, 4 aloe on a dune, a rope cache on the north dune (4 rope, 1 lighter, a crossed-stick sign), a flotsam line (2 inner tubes, 2 plastic jugs), 8 driftwood, 2 dry grass on the dune beside the workbench, 5 palms with 10 coconuts and the raft build site. This changes the counts in `docs/ISLANDS.md` §2, which listed no dry grass. Flotsam and driftwood return after a squall; the dry grass does not. Counts are fixed, not scaled by party size. Exactly 1 player finds the same counts.

#### Scenario: The coast cay loads
- GIVEN the coast cay layout file
- WHEN the island is built
- THEN it has 5 palms holding 10 coconuts, its pick-ups are 4 nails and 1 mirror at the post, 4 aloe on the dune, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood on the beach and 2 dry grass on the dune within 3 tiles of the workbench, it has 4 signs (the radio and two slogans at the post, and the crossed-stick sign), one lagoon drinking spot and one raft build site, and the post's cells are the only shaded cells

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
A layout MAY list signs: a glyph with a Spanish and an English line. A player who interacts with a sign SHALL see its line in a sign note on their own HUD (inventory-hud "Sign note"), in the game's language; teammates see nothing, and reading changes nothing else. A sign's interact prompt reads "[E] Mirar" ("[E] Look" in English), because signs are looked at as much as read. The observation post's dead radio and wall slogans, and the cache's crossed sticks, are signs; their lines satirise the system and daily life and never quote a real person. Exactly 1 player, offline, reads them the same way.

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
Each stage of generation (landmass, bands, landing, POIs, pick-ups, routes) SHALL draw from its own random stream whose seed is derived from the run seed, island index, chain id, attempt and stage name through SHA-256, never the engine's `hash()`, and every choice the generator makes SHALL be integer arithmetic, so peers on Windows and Linux build the same cells. The island hash is the SHA-256 of the island's canonical text (its rows, legend and marker fields in a fixed order).

#### Scenario: A POI roll never moves the land
- GIVEN a 1-player run with run seed 1 and a copy of the `reef_traps` template whose palm grove chance is 1 instead of 0.5
- WHEN island 3 is generated from each template
- THEN the first attempt of each has the same terrain, cell for cell, though their POIs may differ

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
A generated island's terrain SHALL run in bands from the shoreline: deep water, shallows (the template's width, 1–2 tiles), the shore band (2–4 tiles: beach, or the template's shore terrain with beach on its lee side), then the chain's interior biome (dune, mangrove, rock, scrub). Land shares named elsewhere (sandbar ~15% land, lighthouse ~45%) become land bands when those templates are written.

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
- GIVEN a 1-player run, a copy of the `reef_traps` template with the palm grove at chance 1, and an extra check, added by the test, that rejects any island with a palm grove
- WHEN island 3 is generated
- THEN no attempt from the 46th on rolls a palm grove, and the accepted island has none

### Requirement: Chain template as data
A chain template SHALL be a `ChainData` file in `game/resources/chains/`, its POIs `PoiData` files in `game/resources/pois/`, together holding every number and rule the generator reads. The layout rule names a painter in code: a chain whose rule has a painter needs no script edit, and changing a POI, a pick-up or a number is a data change. Creature rules stay on the creatures' spawn rules. With exactly 1 player the template is read the same way.

#### Scenario: The reef cay's template loads
- GIVEN the content catalog
- WHEN `chains/reef_traps.tres` and the POI files `lobster_traps`, `limestone_cave`, `flotsam_line` and `palm_grove` load
- THEN `reef_traps` has family reef, layout rule reef ring, a 96×64 grid, edge margin 8, land 1,000–1,300 cells, inland limit 10, shallows 2, a shore band 2–4 of rock with beach on the west, the lobster traps as signature, the cave and the flotsam line guaranteed, the palm grove at 0.5, 3–6 POIs, the raft guaranteed and binoculars-and-swim, 50 attempts with 5 relaxed, and the content check reports no errors

#### Scenario: A re-weighted POI is data
- GIVEN a 1-player run and two copies of the `reef_traps` template made in a test, one with the palm grove at chance 1 and one at chance 0
- WHEN island 3 is generated from each for 20 run seeds
- THEN every island from the first has a palm grove, no island from the second has one, and no script changed

### Requirement: A generated island builds like a handmade one
The generator SHALL output an island layout of the same kind as a handmade one, held in memory and never written to the content folders, so the island scene, the creature spawner and island travel build it as they build the coast cay, and its terrain is a `GridTerrain` like theirs. Its id is the chain id and island index (`reef_traps_3`) and it reads with no problems; a layout that names no palm glyph has no palms, which is not a problem. With exactly 1 player nothing differs.

#### Scenario: The island scene builds a generated reef
- GIVEN island 3 of `reef_traps` generated for a 1-player run
- WHEN the island scene is given its layout before it enters the tree
- THEN its terrain, bounds (96×64 cells) and palms are the generated island's, its layout reads with no problems, and the creature spawner reads chain family reef

#### Scenario: A reef with no grove is sound
- GIVEN a 1-player run whose island 3 of `reef_traps` rolled no palm grove
- WHEN its layout is read
- THEN it has no palms and its layout reports no problems

### Requirement: Reef cay contents
Island `reef_traps` SHALL hold the lobster traps, the limestone cave (the island's only shade, with a seep that refills each dawn), the flotsam line, 8 driftwood and, on about half of the islands, a palm grove, with the counts and cell rules of its template and POI files. It has no workbench, drinking spot, sign or tide pool. The other `docs/ISLANDS.md` §4 reef POIs join as data when their items exist. Exactly 1 player finds all of it.

#### Scenario: A solo reef's contents
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- WHEN its pick-ups, palms and shaded cells are counted
- THEN it has 6 trap rope, 2 inner tubes, 2–3 plastic jugs, 2 flotsam rope, 8 driftwood and one pick-up of 2 rain cups that comes back at dawn, its shaded cells are the cave's 9 and no others, and it has either 3 palms holding 5 coconuts or no palm

#### Scenario: Where a solo reef's pieces lie
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- WHEN its pieces are located
- THEN each trap rope lies on a shallows cell beside rock within 10 tiles of the traps' anchor on shoreline rock, at least 3 tiles from the other traps, and never comes back; the cave's anchor is rock at least 3 tiles from water with the 3×3 round it shaded and the rain cups on it; each flotsam pick-up lies on beach within 6 tiles of its anchor, at least 2 tiles from the others, and comes back after a squall; each driftwood lies on beach at least 3 tiles from the others and comes back after a squall; and each palm, when there is a grove, stands on beach within 5 tiles of its anchor, at least 2 tiles from the others, and is climbed as on the sandbar (2 s, 5 energy)

### Requirement: Reef cay landing
Island `reef_traps` SHALL have a landing of 4 beach cells beside shallows on its west-facing beach, every pair at most 5 tiles apart; players land on them in join order, and the first is where a lone arrival stands. Its raft build site is a beach cell that is not a landing cell. Exactly 1 player lands alone on the first cell.

#### Scenario: The reef's landing
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- WHEN its landing cells are read
- THEN there are 4, all beach and each beside shallows, every pair at most 5 tiles apart, the first is where a lone arrival stands, and the raft build site is a beach cell that is none of them

### Requirement: Reef cay walks
A lone arrival's shortest walk over land and shallows at 4 tiles/s from the first landing cell of `reef_traps` SHALL be 0.5–3 s to the raft site, 1–7 s to the flotsam line's centre, 6–18 s to the cave's centre, 6–22 s to the traps' centre, 3–15 s to the palm grove's centre ("POI anchors, pieces and centres"), at most 20 s to every driftwood and 9–22 s to the farthest land cell, so exactly 1 player, offline, can reach and take everything and build the raft alone.

#### Scenario: A lone arrival's walks on the reef
- GIVEN island 3 of `reef_traps` generated for a 1-player run, for each of 50 run seeds, and one offline player on its first landing cell walking at 4 tiles/s
- WHEN the shortest walks over land and shallows are measured
- THEN every walk is inside its band

#### Scenario: A solo player builds a raft on the reef
- GIVEN one offline player on the first landing cell of island 3 of `reef_traps` for run seed 1
- WHEN they take 6 driftwood, both inner tubes and 3 rope and build at the raft site
- THEN a raft stands at integrity 100 and nobody else was needed

### Requirement: Reef cay routes
Island `reef_traps` SHALL offer the raft (always) and binoculars-and-swim, the two routes of its table that exist, so it meets "Escape routes" with 2 routes; the raft needs no background skill and no starting item, so an island set up for one living player always has a route they can take. The turtle joins the table as data when it exists. Exactly 1 player can build and launch the raft alone.

#### Scenario: A solo reef's routes
- GIVEN island 3 of `reef_traps` generated for a 1-player run whose only player is a Músico with no binoculars
- WHEN its routes are listed
- THEN they are the raft and binoculars-and-swim, the raft needs no background skill and no starting item, and its build site is reachable from the first landing cell

### Requirement: Reef cay creatures
On island `reef_traps` the creature spawner SHALL place 3 reef sharks offshore (deep water at least 2 tiles from shore) and, at night, land crabs on each beach as on the coast cay; it places no gulls, since the reef has no nest palms. These come from the creatures' own spawn rules naming the reef family; no script names the reef. With exactly 1 player there are 3 sharks and 6 crabs per beach.

#### Scenario: A solo reef's creatures
- GIVEN the host of a 1-player run on island 3 of `reef_traps`
- WHEN the creature spawner starts and the night begins
- THEN 3 reef sharks swim in deep water at least 2 tiles from shore, each beach of at least 8 cells has 6 land crabs, and there are no gulls

### Requirement: Party scaling on generated islands
On a generated island the host SHALL scale each pick-up group its data marks with a party factor as it places pick-ups, keeping the floor of (cells × factor^(players − 1)) in reading order, players being the living, connected players at set-up; then it puts back cells of each raft-recipe input until the island holds that recipe's amount. The layout and its hash never change; a client never places a pick-up; handmade layouts keep their counts. With exactly 1 player nothing is scaled.

#### Scenario: The reef's driftwood by party size
- GIVEN island 3 of `reef_traps`, whose only scaled group is driftwood at ×0.8 per extra player
- WHEN its host places the pick-ups for 1, 2, 3 and 4 living, connected players
- THEN 8, 6, 6 and 6 driftwood are placed

#### Scenario: A solo reef keeps every driftwood
- GIVEN the host of a 1-player run, offline, arriving on island 3 of `reef_traps`
- WHEN the pick-ups are placed
- THEN all 8 driftwood are placed, as listed in the layout

#### Scenario: Four players never lose the raft
- GIVEN a host with 3 clients arriving on island 3 of `reef_traps`
- WHEN the host places the pick-ups
- THEN 6 driftwood, 2 inner tubes and 8 rope are placed, every client sees the same pick-ups, and the island hash is the one a 1-player run gets

### Requirement: Dawn refill
When dawn begins, the host SHALL put back every pick-up whose respawn is daily and that was taken, at its own cell; pick-ups still lying there are not doubled. A client sees the refilled pick-ups and never places one. With exactly 1 player, offline, the same refill happens.

#### Scenario: A solo player's seep fills again
- GIVEN one offline player on island 3 of `reef_traps` who took the cave's 2 rain cups during the day
- WHEN the next dawn begins
- THEN a pick-up of 2 rain cups lies on the cave's anchor again, and the trap rope they took is not back

### Requirement: Travelling to a generated island
A layout's next island SHALL be able to name a chain template; island travel then generates it from the run seed, the next island index and that chain on every peer and lands the riders as on a handmade island. The host's travel message carries the island id, its index (1–8) and, for a chain, the island hash; any other message is ignored. The world state tells joiners the same three. No shipped layout names a chain yet. With exactly 1 player, offline, the crossing's end loads it at once.

#### Scenario: A solo crossing lands on a generated reef
- GIVEN a 1-player run, offline, on a test copy of the coast cay whose next island names `reef_traps`, with run seed 1
- WHEN the player's raft crossing ends with the raft at integrity 70
- THEN the island is island 3 of `reef_traps` for run seed 1, the player stands on its first landing cell, a raft with integrity 70 stands at its raft build site, and the run has not ended

#### Scenario: Host and client land on the same reef
- GIVEN a host and a client on a test copy of the coast cay whose next island names `reef_traps`
- WHEN the host travels
- THEN both peers build island 3 of `reef_traps` with the same island hash, both players stand on its landing cells, and the client sees the host's pick-ups

#### Scenario: A bad travel message is ignored
- GIVEN a client in a hosted run
- WHEN a travel message arrives from the client itself, or names an unknown id, or carries index 9 or a hash that is not 64 hex characters
- THEN no island is loaded on any peer

### Requirement: Dev scene for generated islands
A dev scene SHALL build a generated island from a chain, a run seed and an island index, let one offline player walk it from its first landing cell, step to the next or previous seed on a key, and show the template's numbers it measured (land cells, attempts, whether it is the fallback island, the walks to the raft site and the POIs, the generation time). It lives in `game/scenes/dev/`, outside the content folders, so no run offers it.

#### Scenario: Walking generated reefs alone
- GIVEN the dev scene with chain `reef_traps`, run seed 1 and island index 3
- WHEN it loads, and then steps to run seed 2
- THEN one offline player stands on each island's first landing cell, the shown numbers are that island's, and no error is logged
