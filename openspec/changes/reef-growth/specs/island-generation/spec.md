# Spec Delta: island-generation

Built on `island-zones`, which archives first: the three MODIFIED requirements below restate its text per stage and keep its scenarios.

## ADDED Requirements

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

## MODIFIED Requirements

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
