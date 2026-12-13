## ADDED Requirements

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
Island `lighthouse_caridad` SHALL be a compact generated island (88×68 cells, 1,250–1,600 land cells, a rock shore with beach on the west lee, scrub with about a fifth of rock inside, the far end 8–24 s from the landing) holding five standing POIs: the keeper's house (the signature and the island's only shade, a 3×3 porch drawn as a house, with a coil of rope), the lighthouse tower on the rock shore, the well, the dock on the shore beside the shallows (2 driftwood, 2 rope and 2 inner tubes, and the rowboat with no oars drawn there) and the old garden (a mango tree whose 2 mangoes grow back each dawn, 2 sea grapes and an aloe). Driftwood lies on the beach (4) and on the rock shore (2), dry grass in the scrub (2). It offers the raft and rolls among the Gulf Stream, the fishing boat, the dolphins and the sail. It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds.

#### Scenario: A solo lighthouse holds a raft
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its pick-ups are counted
- **THEN** every island was accepted within its attempts and holds at least 6 driftwood, 2 inner tubes and 3 rope, 2 mangoes, 2 sea grapes and an aloe, and its only shaded cells are the keeper's house's 9

#### Scenario: A lone arrival reaches every place
- **GIVEN** the same islands
- **WHEN** paths over land and shallows are checked from the first landing cell
- **THEN** every POI cell, pick-up and shaded cell can be reached, and every POI's centre is inside its walk band

### Requirement: The lighthouse well
A well SHALL hold one cup while its bucket is up. Holding interact for 1 s puts that cup (the POI's water item: a well cup, 30 thirst) in the player's hands; a player with no room takes nothing and the cup stays. The bucket is up again the POI's seconds per cup (20) after the last cup was drawn. It never runs dry, the island's stage never thins it, and a party of any size draws at the same pace. The host keeps the bucket; every client hears it go up or down on each change and with the join state, and the prompt shows the seconds left while it is down; a press then does nothing. With exactly 1 player, offline, the lone player draws every cup.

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
The lighthouse key SHALL have few threats: land crabs on its beach at night (6 per beach, as on the sandbar), no coast guard patrol, no sharks and no boss. With exactly 1 player the same rules hold.

#### Scenario: No patrol lands on the lighthouse
- **GIVEN** the content catalog
- **WHEN** the creatures whose island spawn rules match family lighthouse are listed
- **THEN** the land crab is among them and the patrol boat, the sharks and El Tigre are not
