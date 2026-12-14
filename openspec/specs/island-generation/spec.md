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
The generator SHALL produce a grid of the chain template's size with a landmass shaped by the template's layout rule from seeded integer steps, never floating-point noise, with its land cell count inside the template's land band, no land inside the template's edge margin, and no land cell farther from water than the template allows. Land shares named elsewhere (sandbar ~15% land, lighthouse ~45%) become land bands when those templates are written. Bands from the shoreline: deep water, shallows (the template's width, 1–2 tiles), the shore band (2–4 tiles: beach, or the template's shore terrain with beach on its lee side), then the chain's interior biome (dune, mangrove, rock, scrub). No grid is larger than 128×128, the size a peer accepts as island text. With exactly 1 player the landmass is the one 4 players get.

#### Scenario: Sandbar
- **GIVEN** chain = sandbar
- **WHEN** an island is generated
- **THEN** land is 10–20% of tiles, there is no interior biome beyond dune, and no tile is more than 6 tiles from water

#### Scenario: The reef cay's landmass
- **GIVEN** a 1-player run, offline
- **WHEN** island 3 of `reef_traps` is generated for each of 200 run seeds
- **THEN** every island is 128×96 with 2,000–2,600 land cells (16–22% of its cells) in one 4-connected landmass, no land within 8 cells of the grid's edge, every land cell within 16 tiles of water, every water cell within 2 tiles of land is shallows and every other water cell is deep, the shore band is 2–4 tiles deep with beach on the west-facing coast and rock elsewhere, and rock covers 20–40% of the interior beyond it with scrub on the rest

### Requirement: Biome rules
Mangrove tiles SHALL only touch shallow or brackish water. Rock chains SHALL have cliff edges (impassable from the low side). Lagoons SHALL be enclosed shallow water with one channel.

#### Scenario: Lagoon and mangrove rules
- GIVEN a generated island with a lagoon and mangrove
- WHEN its tiles are checked
- THEN the lagoon is enclosed shallow water with exactly one channel, and no mangrove tile touches water other than shallow or brackish

### Requirement: POI placement
The generator SHALL place the POIs of the chain's table (`docs/ISLANDS.md`), as many as the template's POI count allows, honoring: the minimum distance each POI's data names between its anchor and every other anchor (12 tiles unless the data says otherwise), shoreline access for boats and wrecks, no duplicate kinds, at most one set piece. Guaranteed POIs SHALL always be placed. The table is the chain template's: its signature and guaranteed POIs first, in the template's order, then the rolled ones by their chances; a rolled POI that finds no valid spot is skipped, never forced. Each POI's anchor goes on a cell its data allows (placement, anchor terrain, distance from water, shoreline access), reachable from the first landing cell over land and shallows and inside the template's walk band for that POI; its pieces (pick-ups, palms, shaded cells, a water source) go on the cells its data names around the anchor. No data names a cell: where a POI may go is a data change, and a new POI made of existing items is a data file. Until set pieces exist the generator places none. With exactly 1 player the same POIs are placed, and each can be reached alone.

#### Scenario: Rock island POIs
- **GIVEN** chain = rock
- **WHEN** an island is generated
- **THEN** it has 3–6 POIs from the rock table, at least 12 tiles apart, no two of the same kind, at most one set piece, and the binoculars cairn among them

#### Scenario: The reef cay's zones
- **GIVEN** a 1-player run, offline
- **WHEN** island 3 of `reef_traps` is generated for each of 200 run seeds
- **THEN** every island has the lobster traps, the flotsam line, the palm grove, the limestone cave and the empty raft, 25–65% of the islands also have the sea grape thicket, no two POIs are of the same kind, every pair of POI anchors is at least 16 tiles apart, and no island has a set piece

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
A generated island SHALL be rejected and regenerated if any POI is unreachable from the player spawn by land+shallows, or if no escape route is reachable. The player spawn is the first landing cell. An island is also rejected if its land count or land share leaves the template's band, land lies inside the edge margin, it has more than one landmass, a land cell is farther from water than the template allows, a guaranteed POI is missing, two POI anchors are closer than their minimum distance, a landing cell, the raft build site, a pick-up, a palm or a shaded cell cannot be reached from the first landing cell over land and shallows, the landing is not the template's number of beach cells within its spread, a lone arrival's walk to the raft site, a POI anchor or the farthest land cell leaves the template's band, or its layout reads with problems. Each regeneration is the next attempt with its own derived seeds, so every peer makes the same attempts and accepts the same one. The template caps the attempts (50 for the reef cay) and names how many of the last ones skip rolled POIs (5); if every attempt fails, the island is the chain's fallback island, the first valid attempt from the template's own fallback seed, the same on every peer. No check depends on party size: the island that passes for one player is the island for four. An attempt MAY be rejected as soon as one of these is known to fail (the far-end band is checked before any POI is tried, and an attempt whose placement failed is not written or checked further); every peer still rejects the same attempts and accepts the same one.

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
- **GIVEN** a 1-player run, offline, and an attempt whose farthest land is under 25 s from its first landing cell
- **WHEN** the attempt is checked
- **THEN** it is rejected for its far end, no POI is placed on it, and the next attempt is tried

#### Scenario: The fallback island of the bigger reef
- **GIVEN** the `reef_traps` template, generated for a 1-player run, offline
- **WHEN** its fallback island (run seed 9090, index 0) is generated
- **THEN** it is accepted without a fallback, passes every check of the new bands, and has the recorded hash

### Requirement: Handmade sandbar
The first island of every run SHALL be the handmade sandbar (*el banco de arena*, `docs/ISLANDS.md` §1), read from an island layout data file, not generated: an open crescent of beach, dune and sea-grape brush opening east, in shallows and deep water, larger than the 640×360 view, with 940–1,100 land cells, land 10–20% of its cells and no land cell more than 6 tiles from water. Its arc is about 90 tiles along the middle, a walk of about 22–25 s for one player at the walking speed (4 tiles/s). Moving or adding a palm, a pick-up or a spawn point SHALL need only a data change.

#### Scenario: The sandbar is data
- GIVEN the sandbar layout file
- WHEN the island is built
- THEN it is larger than 640×360 px, it has 940–1,100 land cells, 10–20% of its cells are land, and no land cell is more than 6 tiles from water

### Requirement: Sandbar contents
The sandbar SHALL hold the ruined hut, a palm grove, the flotsam line and tide pools (always there until a tide exists), spread along the crescent: the hut on the north horn, the palm grove mid-arc (every palm at least 20 tiles from the hut), the tide pools on the south horn, the flotsam line on the inside curve and the raft build site on the beach where the flotsam lands. Every pick-up, palm, tide pool, the workbench and the raft build site SHALL be reachable on foot or wading from every spawn point, so exactly 1 player, offline, can reach and take all of it alone. The island holds 3 rope in all (1 on the flotsam line, 2 in the hut) so a player can build the raft on day 1. Its 6 palms hold 7 coconuts for one player (2, 1, 1, 1, 1, 1 in reading order; it was 10 until tuning-pass-1): enough for the day a run spends there and for a second day on the meters alone, and few enough that a careful lone player ends the first day under 40 thirst. A party gets its share by the per-head rule (11, 15 and 20 for 2, 3 and 4 players).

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
- **THEN** thirst and hunger never reached 0 and 3 of the 7 coconuts are left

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
Island `reef_traps` SHALL hold up to six kinds of zone, each with one job, with the counts and cell rules of its template and POI files: on every reef the flotsam line (2 inner tubes, 2–3 plastic jugs, 2 rope), the palm grove (3 palms, 5 coconuts), the lobster traps (6 rope and 2 lobsters) and the empty raft (3 driftwood and 1 rope); the limestone cave (the island's only shade, with a 2-cup seep that refills each dawn) on every reef from island 5 and on the earlier reefs that draw it; and the sea grape thicket (4 sea grapes) where it is drawn or rolled ("Zones by stage"). Its 8 driftwood lie in three places: 3 on the beach, 2 on the rock shore and 3 at the empty raft. It has no workbench, drinking spot, sign or tide pool. The other `docs/ISLANDS.md` §4 reef POIs join as data when their items exist. Exactly 1 player finds all of it.

#### Scenario: A solo reef's contents
- **GIVEN** island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pick-ups, palms and shaded cells are counted
- **THEN** it has 6 trap rope and 2 lobsters, 2 inner tubes, 2–3 plastic jugs, 2 flotsam rope, 3 driftwood and 1 rope at the empty raft, 3 driftwood on the beach and 2 on the rock shore (8 driftwood and 9 rope in all), 2 dry grass in the scrub, one pick-up of 2 rain cups that comes back at dawn when it has a cave and none otherwise, 4 sea grapes when it has a thicket and none otherwise, nothing else, its shaded cells are the cave's 9 when it has one and none otherwise, and it has 3 palms holding 5 coconuts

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
A lone arrival's shortest walk over land and shallows at 4 tiles/s from the first landing cell of a `reef_traps` island SHALL lie inside the bands of that island's growth row: to the raft site, to the centre of each zone it has, and to the farthest land cell. Shipped bands, in seconds, for islands 3, 4, 5 and 6: raft site 3–8 on all four; flotsam line 4–15, 4–15, 4–18, 4–20; palm grove 4–26, 8–30, 8–36, 8–42; lobster traps 12–34, 12–45, 14–56, 16–68; limestone cave 8–32, 15–40, 18–50, 20–60; empty raft 11–34, 20–45, 22–56, 25–68; sea grape thicket 6–30, 10–40, 12–50, 14–60; farthest land 16–34, 25–45, 24–56, 27–68. So exactly 1 player, offline, can reach and take everything and build the raft alone on every reef.

#### Scenario: A lone arrival's walks on the reef
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, for each of 20 run seeds, and one offline player on the first landing cell walking at 4 tiles/s
- **WHEN** the shortest walks over land and shallows are measured
- **THEN** every walk is inside its island's band

#### Scenario: A solo player builds a raft on the reef
- **GIVEN** one offline player on the first landing cell of island 3 of `reef_traps` for run seed 1
- **WHEN** they take 6 driftwood, both inner tubes and 3 rope and build at the raft site
- **THEN** a raft stands at integrity 100 and nobody else was needed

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

### Requirement: Coast cay coastline
The coast cay's coast SHALL bend and step rather than run in ruler lines (this replaces `docs/ISLANDS.md` §2's "a C of two 12-wide strips and a rocky spur round shallow flats"). No more than 10 consecutive land cells along one row or column have water (deep, shallows or brackish) on the same side, and the rock meets the sand in no straight seam longer than 10 cells. The shallows ring keeps its width. Exactly 1 player, offline, finds the same coast.

#### Scenario: No ruler-straight coast
- **GIVEN** the coast cay layout file, built for one offline player
- **WHEN** every row and column is scanned for land cells with water on the same side, and for rock cells with beach, dune or scrub on the same side
- **THEN** no such run is longer than 10 cells

### Requirement: Coast cay rocky point
The coast cay's rocky point SHALL narrow toward its southern tip: each of its southmost three rows is at most half as wide, in rock cells, as its widest row. The observation post keeps its cells and has rock on all four sides. Exactly 1 player, offline, finds the same point.

#### Scenario: The rocky point narrows round the post
- **GIVEN** the built coast cay
- **WHEN** the rock cells of the rocky point are counted row by row
- **THEN** each of its southmost three rows holds at most half as many rock cells as its widest row
- **AND** every cell next to the observation post's block, on all four sides, is rock

### Requirement: Coast cay driftwood and scrub
The coast cay's 8 driftwood SHALL lie in groups of 1 to 3 (pieces within 2 tiles of each other are one group), with no more than 3 on any row or column. Its scrub SHALL grow in clumps: every 8-connected clump holds at least 4 scrub cells and a 2×2 block of scrub, and the cay holds 25 to 45 scrub cells, so its cover stays about what it was. Exactly 1 player, offline, finds the same groups.

#### Scenario: Driftwood and scrub in groups
- **GIVEN** the built coast cay
- **WHEN** its driftwood and scrub cells are read
- **THEN** no group of driftwood holds more than 3 pieces, no row or column holds more than 3 driftwood, there are 25 to 45 scrub cells, and every clump of scrub holds at least 4 cells and a 2×2 block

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
- **THEN** (45, 20), (46, 20), (45, 51) and (46, 51) are beach, it has 995 land cells, and its land band, land share and 6-tile rule still hold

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
The island keeper SHALL build island `n` of a run from the journey (journey "Travel follows the journey"): a handmade layout by its id, or a chain's island generated from the run seed and `n`, so a journey that repeats a chain (four `reef_traps` cays at indexes 3 to 6) gives four different islands, the same on every peer. Each island knows its index, and its ramp stage is `Journey.stage(n)`. With exactly 1 player, offline, the same islands are built.

#### Scenario: Four reefs in one solo run
- **GIVEN** a 1-player run, offline, with run seed 1
- **WHEN** the player reaches islands 3, 4, 5 and 6
- **THEN** each is the `reef_traps` island generated for run seed 1 at that index, with that island hash

### Requirement: Per-head island contents
The host SHALL lay an island's contents for the living, connected players it counts (dropped and dead players do not count), on generated and handmade islands alike, without changing the layout or its hash. Consumables (the coconuts on its palms and every pick-up of an item tagged food) are the layout's units × (1 + 0.6 per player past the first), rounded half up: ×1, ×1.6, ×2.2, ×2.8. A water pick-up (an item tagged water and not food: the reef's seep) gives 1 more cup per player past the first: 2, 3, 4, 5, and its dawn refill gives the same. On an island with a raft site, each item the raft asks more of per player (crafting: driftwood 2, rope 1) has that many more units. Added units go one at a time round the item's cells, or the palms, in reading order. A player who joins later brings their share at once; nothing is taken back when a player dies or drops. An off-graph layout (the secret cay) is never scaled. This is the only party rule for island contents: it replaces "Party scaling on generated islands" (×0.8 driftwood per extra player), and a layout's `scaling` field is no longer read. The numbers are in `party_tuning.tres`. With exactly 1 player nothing is scaled.

#### Scenario: A solo reef is the layout
- **GIVEN** the host of a 1-player run, offline, arriving on island 3 of `reef_traps`
- **WHEN** the pick-ups are placed
- **THEN** every pick-up of the layout lies there with its count: 8 driftwood, 9 rope (8 before `island-zones`), 2 inner tubes and a seep of 2 cups

#### Scenario: The reef by party size
- **GIVEN** island 3 of `reef_traps`
- **WHEN** its host places the pick-ups for 1, 2, 3 and 4 living, connected players
- **THEN** the driftwood is 8, 10, 12 and 14, the rope 9, 10, 11 and 12 (8 to 11 before `island-zones`), the inner tubes 2 each time, the seep 2, 3, 4 and 5 cups, and the island hash is the same each time

#### Scenario: The coast cay for four
- **GIVEN** the handmade coast cay, whose palms hold 10 coconuts
- **WHEN** its host lays it for 4 players
- **THEN** the palms hold 28 coconuts, there are 6 more driftwood and 3 more rope than for 1 player, and the nails are unchanged

#### Scenario: A late joiner
- **GIVEN** a reef laid for 1 player
- **WHEN** a second player joins
- **THEN** 2 more driftwood, 1 more rope and 1 more cup lie on the island, and nothing is laid twice

### Requirement: The ramp on islands
An island's consumables and water SHALL thin with its ramp stage: 20% fewer for each stage from stage 1 (island 3), never under a fifth of what the island holds for the party: ×1 at stage 0, then ×0.8, ×0.6, ×0.4 and ×0.2 at stages 1 to 4 (islands 3 to 6), and ×0.2 at any later stage (`la-sequia`, 2026-12-12; it was 20% fewer for each stage past stage 1 with no share floor, and `run-bot`'s 10% before that), applied with the per-head factor and rounded half up, never below 1 unit of a kind the island holds. The fifth keeps any island past stage 4 at the same share for every party size: without it four players would be left the single unit a lone player keeps. The raft's materials (driftwood, rope, inner tubes) never thin, so every reef keeps the materials for a raft and for mends. A creature spawn rule may name a stage from which it spawns one more (`extra_from_stage`): the reef's sharks are 3, and 4 from stage 3 (island 5). With exactly 1 player the same holds. (Changes docs/GAME_DESIGN.md §10 "Co-op rules".)

#### Scenario: Solo reefs thin out
- **GIVEN** a 1-player run whose reef layouts hold a palm grove of 5 coconuts and a seep of 2 cups
- **WHEN** the player reaches islands 3, 4, 5 and 6 (stages 1 to 4)
- **THEN** the coconuts are 4, 3, 2 and 1, the cups 2, 1, 1 and 1, and the driftwood is 8 and the rope 9 on each

#### Scenario: Four players on the last reef
- **GIVEN** a 4-player run on island 6 (stage 4)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts (20 × 0.2) and the seep gives 1 cup (5 × 0.2)

#### Scenario: The fifth holds for a party
- **GIVEN** a 4-player run on an island at ramp stage 5
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts, not the single unit that 20% a stage alone would leave (20 × 0)

#### Scenario: One more shark
- **GIVEN** a 1-player run
- **WHEN** the reef's sharks spawn on island 4 and on island 5
- **THEN** there are 3 on island 4 and 4 on island 5

### Requirement: The raft's cost per head
The level's raft site SHALL ask, for each living, connected player past the first, 2 more driftwood and 1 more rope, added to the last build stage that lists them (the rail): 6/2/3 driftwood, inner tubes and rope for 1 player, then 8/2/4, 10/2/5 and 12/2/6. The host sets the party when the site is placed and whenever the count changes, and tells every client; deposits already made stay, and a smaller party simply asks less. Every island with a raft site holds the extra units ("Per-head island contents"), so the materials for a party's raft are on the island that held a solo raft's. Mends and fittings cost the same for any party. With exactly 1 player the raft is the recipe as written.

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

### Requirement: Reef cay tour
Collecting everything on a `reef_traps` island SHALL take a lone arrival longer on each reef of the journey than on the one before: from the first landing cell to the nearest pick-up or palm not yet visited, again and again, then to the raft site, at 4 tiles/s, plus every pick-up's harvest hold and one climb per coconut. With the holds the tour SHALL be 90–140 s on island 3, 115–180 s on island 4, 145–200 s on island 5 and 165–225 s on island 6, with a median under 130 s on island 3 and of at least 185 s on island 6 (measured medians: 120, 150, 173 and 196 s). Its walking alone SHALL be at least 40 s on island 3 and 100 s on island 6. With exactly 1 player, offline, the tour is the same: it reads only the layout.

#### Scenario: One player's collect-everything tour
- **GIVEN** islands 3 to 6 of `reef_traps` generated for a 1-player run, offline, for each of run seeds 1–10
- **WHEN** the nearest-neighbour tour over every pick-up and palm, ending at the raft site, is walked and its holds are added
- **THEN** every tour is inside its island's band, each island's median is more than 10 s over the island before, island 3's median is under 130 s and island 6's at least 185 s

#### Scenario: The tour's walking on the first and the last reef
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, offline, for each of 20 run seeds
- **WHEN** the tour is walked
- **THEN** its walking is at least 40 s on island 3 and 100 s on island 6, and island 6's median is over one and a half times island 3's

### Requirement: The bigger reef travels
A generated `reef_traps` island SHALL travel as before: the travel message carries the chain id, the index and the hash, and the island's canonical text, sent only to a peer whose own island differs, SHALL fit the session's limit (64 KiB) and the parser's (128×128 cells). With exactly 1 player, offline, a crossing from one reef lands on the next reef the run seed names, with no port opened.

#### Scenario: The island text fits
- **GIVEN** island 3 and island 6 of `reef_traps` for each of 20 run seeds
- **WHEN** each island's canonical text is written
- **THEN** it is under 65,536 bytes, its rows are 128 columns and 96 rows, and the parsed text has the island's hash

#### Scenario: One player crosses from reef to reef
- **GIVEN** exactly 1 player, offline, on island 3 of `reef_traps` for run seed 1
- **WHEN** their raft crossing ends
- **THEN** they stand on the first landing cell of island 4 of `reef_traps` for run seed 1, a 128×96 island with the hash their own game generates, with the raft beached on its site

### Requirement: Generation cost
Generating one `reef_traps` island, rerolls included, SHALL stay a short pause: a mean of at most 3 attempts per island over 20 run seeds at islands 3 and 6, and a mean under 2 s per island on the test machine (measured: about 0.3 s). With exactly 1 player, offline, the cost is the same, since the party is never read.

#### Scenario: Forty reefs for one player
- **GIVEN** a 1-player run, offline
- **WHEN** islands 3 and 6 of `reef_traps` are generated for run seeds 1–20
- **THEN** none is the fallback island, the mean is at most 3 attempts per island, and the mean time per island is under 2 s

### Requirement: Reef tinder
Island `reef_traps` SHALL lay 2 dry grass as ambient pick-ups on scrub cells at least 12 tiles apart, one unit each, never respawning and the same for 1 to 4 players, after every other pick-up so that none of them moves. With the reef's 8 driftwood this lets a fire be made on a reef, which has no workbench: `island-generator` decision 10 chose "no workbench on the reef" so that a fire without a bench would be its own crafting change, and `fire-anywhere` is that change. The reef still has no workbench, no rain catcher and no lighter. One offline player reaches both pick-ups from the first landing cell over land.

#### Scenario: Solo reef tinder
- **GIVEN** 1-player generated reefs for run seeds 1 to 20
- **WHEN** their pick-ups are counted
- **THEN** each holds exactly 2 dry grass, both on scrub, and 8 driftwood

### Requirement: The reef tour with its holds
A generated reef's collect-everything tour for a lone arrival (every pick-up and every coconut, then the raft site), counted as walking plus the harvest holds of crafting-inventory "Pick-up" and one climb per coconut, SHALL take about 150 s on a reef nothing has thinned: 120 to 175 s on every island of run seeds 1–20 at island 3, with a median of 140 to 160 s. No pick-up within the flotsam line or the beach's driftwood has a hold, so the raft's first materials by the landing are still a press. With exactly 1 player the tour is that player's alone; the figure does not read the party.

#### Scenario: Solo tour on twenty first reefs
- **GIVEN** the first reef of run seeds 1 to 20, for 1 player
- **WHEN** the tour's walking and holds are summed
- **THEN** each is between 120 and 175 s and the median is between 140 and 160 s (measured: 131–164 s, median 150; 93 s of it walking)

### Requirement: Growth table
The generator SHALL read, for a chain's island at journey index `index`, the row of `res://resources/island_growth.tres` whose chain is that chain and whose first stage is the highest not above `Journey.stage(index)`, and generate from the chain's template with that row's grid, land band, land share, inland limit, spine shape, walk bands, zone spread, zone count, guaranteed zones, rolled zones and drawn zone count in place of the template's. A chain with no row, or a stage under its first row, SHALL be generated from the template alone. The template file is never written to and the chain's id, seeds and names do not change. Rows are data: adding a stage or another chain's growth is an edit of that file. The party is never read; with exactly 1 player, offline, the same row is read.

#### Scenario: Each reef reads its row
- **GIVEN** the shipped journey, whose islands 3 to 6 are `reef_traps` at ramp stages 1 to 4
- **WHEN** each is generated for a 1-player run, offline
- **THEN** island 3 is 96×72, island 4 128×96, island 5 128×112 and island 6 128×128, each from the row of its stage

#### Scenario: Before the ramp the template stands
- **GIVEN** `reef_traps` at an index whose ramp stage is 0, or a chain with no row
- **WHEN** it is generated
- **THEN** the island is the template's own (128×96 for `reef_traps`), and the template's fallback island (run seed 9090, index 0) keeps its recorded hash

#### Scenario: The stage follows the journey
- **GIVEN** a journey whose ramp starts at island 5
- **WHEN** island 3 and island 6 of `reef_traps` are generated
- **THEN** island 3 is the template's size and island 6 reads the first row, and a cached island of the shipped journey is not returned for the other

### Requirement: A reef grows along the journey
Each `reef_traps` row SHALL give a bigger island than the row before: a larger grid, a land band wholly above the one before, a longer spine and no fewer zones. The first reef (island 3) SHALL be smaller than the reef `island-zones` built (under 2,000 land cells) and the last (island 6) larger (over 2,600). Shipped: 1,100–1,450, 2,000–2,600, 2,700–3,300 and 3,400–4,100 land cells. Every island passes its own row's checks (land, margin, one landmass, inland limit, landing, raft site, walk bands, reach). With exactly 1 player, offline, the islands are the same.

#### Scenario: Four reefs for one player
- **GIVEN** a 1-player run, offline, for each of run seeds 1–10
- **WHEN** islands 3, 4, 5 and 6 are generated
- **THEN** none is the fallback island, each has its row's grid, a land count inside its row's band and a zone count inside its row's, each passes every check of its row, and the median land count rises from each island to the next

#### Scenario: One player lands on four growing reefs
- **GIVEN** exactly 1 player, offline, with no port opened, on run seed 1
- **WHEN** they land on islands 3, 4, 5 and 6 in turn
- **THEN** each island is bigger than the one before, they stand on its first landing cell, the raft is beached on its site, and every pick-up can be walked to

### Requirement: Zones by stage
Every `reef_traps` island SHALL have the lobster traps, the flotsam line, the palm grove and the empty raft, so a raft's and a mend's materials (8 driftwood, 9 rope, 2 inner tubes for one player) and the grove's coconuts are on every reef at every stage. Island 3 SHALL hold four or five zones, drawing none or one of the limestone cave and the sea grape thicket; island 4 four or five, drawing exactly one of the two (five unless it fits nowhere); islands 5 and 6 five or six: the cave always, and the thicket rolled. A template MAY ask for a drawn number of its rolled POIs (`rolled_poi_count`): the number is drawn from the POI stage's generator, then that many are picked one at a time by weight; a relaxed attempt makes the same draws and places none. A solo player needs no teammate for any zone.

#### Scenario: Zones on each reef
- **GIVEN** islands 3 to 6 of `reef_traps` generated for a 1-player run, offline, for each of run seeds 1–10
- **WHEN** their zones and pick-ups are counted
- **THEN** each has the traps, the flotsam line, the grove with 3 palms and the empty raft, 8 driftwood, 9 rope and 2 inner tubes; islands 3 and 4 never have both the cave and the thicket; islands 5 and 6 always have the cave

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
- **THEN** the island is `reef_traps_6`, marked as the fallback, 128×128, and its map is the stage 4 fallback's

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
After an island is built, its keeper SHALL roll buried caches from `game/resources/buried_caches.tres` without changing the island's layout or hash: with the table's chance (0.6) the island gets up to the table's count (1) of caches, each on a beach cell reachable on foot from the first landing cell, at least 8 tiles of walking from it and more than 2 tiles from every spawn, palm, pick-up, tide pool, drinking spot, sign, hut cell, the workbench, the raft's site, the chest and the decor. The roll's seed is the layout's rows and the island's place in the journey, so every peer places the same caches with nothing sent. An off-graph layout (the secret cay) gets none. A cache shows as a patch of turned sand with two crossed sticks and takes interact: with nothing that digs in hand the hold is 6 s and costs the digger 5 energy; with a digging tool in hand it follows the tool's row (player-movement "The tool in hand"). The first completed hold opens it, on the host: two different rows of the table, picked by weight from a roll that depends only on the island and the cache, are laid beside the hole as ordinary pick-ups; the cache shows as an open hole, takes no more holds, and every client and every later joiner sees it open. A client never opens a cache by itself. Solo: one offline player finds and opens a cache alone, with or without a tool.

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

### Requirement: Places with an aura
An on-graph island SHALL stand at most one set piece that names an Ánimo aura. The piece is picked on every peer from the layout alone (its rows and the island's number in the run): by weight among the island set pieces whose `min_island` is at most the island's number, after which the piece's own `chance` decides whether it stands. It stands on a free sand cell that is at least `place_min_walk_tiles` of walking from the first landing cell and `place_clear_tiles` clear of everything else standing on the island and of its buried caches. Nothing is sent for it. The piece is a flavour sign: looking at it opens its text on the reader's HUD and changes nothing. The sandbar (island 1) and an off-graph layout get none. A one-player island gets the same piece on the same cell.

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
A tap on a closed box SHALL open the dial panel for the player who tapped. Setting the dials is an intent: the host checks that the player is alive, standing and within the table's reach, that the guess has the lock's shape and that the player's last try was at least the table's gap ago, then scores it and answers that player alone with how many faces are in place and how many are in the code but out of place. A guess equal to the code SHALL open the box on every peer and make no noise. One offline player opens it alone, with the clue or from the scores.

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
A player holding a tool the tool-verb table lets force the lock (pliers, 8 s; a machete, 10 s) SHALL be offered that hold on a closed box instead of the tap, worded as loud. While the hold runs the host SHALL make a noise at the box of the table's radius every `force_noise_every_s` seconds, which patrols hear by the existing noise trigger. Letting go opens nothing; the noises already made stand. The finished hold opens the box, spends the tool's wear and drops the same contents the code would have. A lone player forces it by the same rule.

#### Scenario: Solo forces it with pliers
- **GIVEN** one offline player holding pliers at the closed box
- **WHEN** they hold interact for 8 s
- **THEN** the box is shut at 7.9 s and open at 8 s, at least 3 noises of 10 tiles were made at it, and the pliers have one use less

#### Scenario: Letting go
- **GIVEN** the same player 4 s into the hold
- **WHEN** they let go
- **THEN** the box is shut and the noises made so far were made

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
An island on the journey's graph SHALL have, with the chance in `trail_tuning.tres`, one trail: 3 to 5 track marks along a walked way on dry ground from a start at least `min_walk_tiles` from the landing to an end, and one of three ends (a catch, an ambush, the island's buried cache where it has one). The trail SHALL be worked out after the island is built, from the layout's rows and the island's place in the journey alone, so every peer has the same trail with nothing sent; the layout and its hash are unchanged. By day (`phases`) the first mark shows, and a living player within `reveal_tiles` of the newest mark finds the next; with every mark found, a living player within `reveal_tiles` of the end ends the trail. At night no mark shows and nothing is found. The weather `washed_weather_id` removes the trail for good. The host alone decides what is found and tells each client; a joiner gets the state after its island has loaded. Solo: one offline player follows it alone, and nothing is sent.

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
When the party is owed a wreck (crossing "Bottle with a note"), the host SHALL lay it on the next island that loads and has room: on a free sand cell reachable on foot, at least the buried caches' minimum walk from the first landing cell and clear of everything that stands on the island and of its buried caches, picked from the run's seed and the island's index. The wreck is the tuning's heavy find and pick-ups laid beside that cell after the island is furnished (never while it is built), so every peer and every late joiner gets them through their own keepers. The host tells every peer in the run the wreck's island and cell, and a joiner once its island has loaded; a peer applies only an index of 1 or more and a cell inside the map. On the wreck's island every peer draws a pole with a rag at the cell, and each peer's libreta writes once, a few seconds after landing, which way the pole lies from the landing (north, south, east or west). An island that loads again gets its wreck again on the same cell. An island with no such cell gets none and the wreck stays owed. Solo: one offline player finds the pole, the heavy find and the pick-ups, and nothing is sent.

#### Scenario: Solo lands on the wreck's island
- **GIVEN** a solo run offline that fished a bottle out
- **WHEN** the party reaches the next island
- **THEN** a pole stands on a sand cell at least 8 tiles of walking from the landing, the heavy find and the pick-ups lie within a tile and a half of it, the libreta says which way it is, and no message was sent

#### Scenario: A malformed message
- **GIVEN** a client's keeper
- **WHEN** it is told of a wreck on island 0 or at a cell off the map
- **THEN** it keeps no wreck

### Requirement: Coconuts in the wind
From the moment a squall is warned until it ends, the host SHALL now and then shake one coconut loose from a palm that still holds one, has dry walkable ground beside it and stands within the tuning's distance of a living player, at most the tuning's number per squall on an island and never two at once from one palm. Every peer SHALL see a shadow on the landing cell for the tuning's warning time before it lands. When it lands the host takes one coconut from the palm and lays one coconut pick-up there through the session's pick-up spawner; nothing is ever laid when the island is furnished, and a client lays and takes nothing. A palm stripped while the coconut fell lands nothing. In still air, with bare palms or with nobody near, nothing falls. Every number is in `coco_drops.tres`. It works the same with exactly 1 player, offline, where nothing is sent.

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
On one island of each run, picked from the run seed among the islands `island_min` to `island_max` (2 to 5) and never an off-graph layout, the island SHALL hold a soaked manual: a stand on a dry land cell 4 to 14 steps of walking from the first landing cell, and `pages` (3) loose pages on dry land cells at least 10 steps from the landing and 8 tiles from the page or stand picked before, every cell reachable on foot and clear of everything that stands on the island. The cells are picked after the island is built, from its rows and its place in the journey, so every peer lays them the same and the generator is untouched; an island with room for fewer than `pages_min` (2) pages holds none. On the host, a completed hold on a page (1 s) finds it for the whole party; while pages are missing the stand's prompt only counts them ("Mirar el manual (1/3)") and does nothing; with every page found, a completed hold on the stand (3 s, "Armar el manual (3/3)") puts it together once and applies the data's reward, TEACH_RECIPE to the solver's party through the taught-recipe path. Every client sees pages found and the manual done, and a joiner finds them as they stand. With exactly 1 player offline that player finds every page and learns the recipe alone, and nothing is sent.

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
- **THEN** the first hold does nothing and the prompt reads "el manual (0/3)"; each page is found; the last hold puts it together, the player knows `raft_amarre` for the run, the stand cannot be used again and nothing was sent

#### Scenario: Solved by a party
- **GIVEN** a host, a client and a later joiner
- **WHEN** the client's player finds one page and the host's the rest, and the client's player puts it together
- **THEN** every player knows the recipe on the host, the client's own list has it, and every peer shows the manual done

#### Scenario: A client cannot say it found a page
- **GIVEN** a host and a client
- **WHEN** the client's copy of a page reports a hold
- **THEN** the page is found on neither peer

### Requirement: Painted slogans
An island the slogan table names SHALL carry `per_island` of the table's slogans, each a sign drawn as a painted slogan on a free dry cell a player can walk to, and one found note. Which slogans, where, and the order the note gives SHALL be picked by the host from the run seed and the island's number after the island is built, without changing the generated island, and told to every peer and to each joiner, so every peer stands the same signs with the same words. Slogans keep the table's distances from the landing and from each other where the island allows. Every slogan is invented, in formal Spanish with an English translation, and shows a small mark under it; the note names the marks in order in the spoken voice. Reading a slogan or the note is the sign note and changes nothing by itself. A returning party finds them where they were.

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
An island whose layout has shaded cells on rock (the reef's limestone cave) SHALL get an inner chamber: up to `chamber_cells` (3) joined rock cells, each 2 to 4 tiles from the cave's shade, outside the shade, reachable on foot from the first landing cell and clear of everything that stands on the island, picked from the layout's rows and the island's place in the journey so every peer picks the same cells. At low tide the chamber is dry rock and its cache, a crevice on its first cell, can be searched with a `cache_hold_s` (4 s) hold, once: the host lays `cache_rolls` (2) different rows of `cache_loot` beside it, the same whoever searches, and every client and any later joiner sees it searched. At high tide the chamber is deep water and the cache cannot be searched. When the chamber floods, the host charges each living player standing in it: `caught_meters` (energy -12, morale -8) at once and, with chance `sweep_chance` (0.5), `sweep_units` (1) of what is in their hand, which is left as a pick-up in the chamber. A tide mark stands on a rock cell beside the chamber and shows the waterline and the warning steps. An island with no such cave (the sandbar, the coast cay, the journey's first reef) has no chamber. All of it works for exactly 1 player offline: one player searches alone and, caught, swims out alone.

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
A generated chain MAY have shape families, rows of `res://resources/island_shapes.tres`, each with a name, a turn pattern (one arc, a hook at one end, an S), a bend, the ramp stages it is dealt at, and optionally a spine of its own. The run seed SHALL shuffle a chain's families once per run. The run's islands of that chain SHALL take a family in journey order: of the families that hold at the island's stage, one the run has not had yet (the one that holds for the fewest later stages first, then the shuffled order); when every such family has been had, one that is not the family of the island before, while another holds. An island SHALL be generated at its stage's grid, land and zones whatever its family. A family with a spine of its own SHALL fit that spine to the stage's grid and widen the land to hold the stage's land, and its `walk_scale` SHALL lower the least walks the island is checked against. A chain with no family SHALL be generated from its stage alone. The reef cay SHALL have five families (`herradura`, `anzuelo`, `ese`, `barra`, `caracol`) such that islands 3 to 6 of every run are of four different families. The generator's report SHALL name the family. With exactly 1 player, offline, the islands are the same as for any party.

#### Scenario: Solo, the four reefs of a run
- **GIVEN** one offline player and run seed 1
- **WHEN** islands 3, 4, 5 and 6 are generated
- **THEN** each is valid without the fallback, and the four reports name four different families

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
- **THEN** it holds 1 to 4 hicaco, each on the far half of the island by walk from the first landing cell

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
The host SHALL lay 3 to 4 unknown plants on every journey island once it is built, and none on an off-graph island: ordinary pick-ups on dune and scrub cells a player can walk to from the landing, at least 6 steps from it and 3 tiles apart, never on a cell the layout lays a pick-up on (beach cells when there are too few). On half the islands one of them is the manchineel; the rest are drawn by spawn weight among the other unknown plants. They are rolled from the island's seed with dice of their own, on cells nothing else is laid on, so nothing else on the island moves and its hash is unchanged; they are not scaled by party size and never laid again on the same island. The numbers live in the identification data table.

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
