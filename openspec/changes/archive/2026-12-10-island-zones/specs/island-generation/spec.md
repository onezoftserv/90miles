# island-generation (delta: island-zones)

Applies after `island-generator` and `la-travesia`: "Landmass", "POI placement" and "Validation" are in the main spec as `island-generator` modifies them; "Reef cay contents" and "Reef cay walks" are requirements `island-generator` adds.

## MODIFIED Requirements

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

### Requirement: Reef cay contents
Island `reef_traps` SHALL hold six kinds of zone, each with one job, with the counts and cell rules of its template and POI files: the flotsam line (2 inner tubes, 2–3 plastic jugs, 2 rope), the palm grove (3 palms, 5 coconuts), the lobster traps (6 rope and 2 lobsters), the limestone cave (the island's only shade, with a 2-cup seep that refills each dawn), the empty raft (3 driftwood and 1 rope) and, on about half of the islands, the sea grape thicket (4 sea grapes). Its 8 driftwood lie in three places: 3 on the beach, 2 on the rock shore and 3 at the empty raft. It has no workbench, drinking spot, sign or tide pool. The other `docs/ISLANDS.md` §4 reef POIs join as data when their items exist. Exactly 1 player finds all of it.

#### Scenario: A solo reef's contents
- **GIVEN** island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pick-ups, palms and shaded cells are counted
- **THEN** it has 6 trap rope and 2 lobsters, 2 inner tubes, 2–3 plastic jugs, 2 flotsam rope, 3 driftwood and 1 rope at the empty raft, 3 driftwood on the beach and 2 on the rock shore (8 driftwood and 9 rope in all), one pick-up of 2 rain cups that comes back at dawn, 4 sea grapes when it has a thicket and none otherwise, nothing else, its shaded cells are the cave's 9 and no others, and it has 3 palms holding 5 coconuts

#### Scenario: Where a solo reef's pieces lie
- **GIVEN** island 3 of `reef_traps` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pieces are located
- **THEN** each trap rope and each lobster lies on a shallows cell beside rock within 10 tiles of the traps' anchor on shoreline rock, at least 3 tiles from the others of its kind, and never comes back; the cave's anchor is rock at least 3 tiles from water with the 3×3 round it shaded and the rain cups on it; each flotsam pick-up lies on beach within 6 tiles of its anchor, at least 2 tiles from the others of its kind, and comes back after a squall; the empty raft's anchor is shoreline rock beside shallows and its planks and rope lie on rock within 4 tiles of it and never come back; each sea grape lies on scrub within 4 tiles of its anchor, at least 2 tiles from the others; each beach driftwood lies on beach at least 6 tiles from the others, each rock-shore driftwood on rock beside shallows at least 30 tiles from the other, and both come back after a squall; and each palm stands on beach within 5 tiles of its anchor, at least 2 tiles from the others, and is climbed as on the sandbar (2 s, 5 energy)

#### Scenario: The raft's materials are spread, and one player can still build
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, offline, for each of 20 run seeds
- **WHEN** the driftwood and rope are counted by their walk from the first landing cell
- **THEN** fewer than 6 driftwood and fewer than 3 rope lie within 10 s of the landing, the island holds at least 7 driftwood, 2 inner tubes and 4 rope (one player's raft and one mend), and every pick-up, palm, the cave and the raft site can be walked to over land and shallows

#### Scenario: One player mends alone
- **GIVEN** exactly 1 player, offline, landed on island 3 (and on island 6) of `reef_traps` for run seed 1 with the raft beached at integrity 40
- **WHEN** they walk to the nearest driftwood and the nearest rope, take them, walk to the raft and mend it
- **THEN** the walk is under 90 s, the raft's integrity is higher than 40, and nobody else was needed

### Requirement: Reef cay walks
A lone arrival's shortest walk over land and shallows at 4 tiles/s from the first landing cell of `reef_traps` SHALL be 3–8 s to the raft site, 4–15 s to the flotsam line's anchor, 8–30 s to the palm grove's, 12–45 s to the lobster traps', 15–40 s to the cave's, 20–45 s to the empty raft's, 10–40 s to the sea grape thicket's and 25–45 s to the farthest land cell, so exactly 1 player, offline, can reach and take everything and build the raft alone.

#### Scenario: A lone arrival's walks on the reef
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, for each of 20 run seeds, and one offline player on the first landing cell walking at 4 tiles/s
- **WHEN** the shortest walks over land and shallows are measured
- **THEN** every walk is inside its band

#### Scenario: A solo player builds a raft on the reef
- **GIVEN** one offline player on the first landing cell of island 3 of `reef_traps` for run seed 1
- **WHEN** they take 6 driftwood, both inner tubes and 3 rope and build at the raft site
- **THEN** a raft stands at integrity 100 and nobody else was needed

## ADDED Requirements

### Requirement: Reef cay tour
Collecting everything on `reef_traps` SHALL take a lone arrival at least 60 s of walking at 4 tiles/s: from the first landing cell to the nearest pick-up or palm not yet visited, again and again, then to the raft site. (The design goal is 150 s; design.md "The tour" says why this island cannot give it. The number is the owner's to raise with the land band.) With exactly 1 player, offline, the tour is the same: it reads only the layout.

#### Scenario: One player's collect-everything tour
- **GIVEN** island 3 and island 6 of `reef_traps` generated for a 1-player run, offline, for each of 20 run seeds
- **WHEN** the nearest-neighbour tour over every pick-up and palm, ending at the raft site, is walked
- **THEN** it is at least 60 s on every island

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
