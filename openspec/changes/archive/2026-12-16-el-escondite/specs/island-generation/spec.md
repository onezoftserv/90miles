## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Mangrove maze contents
Island `mangrove_maze` SHALL be a generated island (104×84 cells, 1,900–2,400 land cells, the far end 18–40 s from the landing at mangrove speed) with six POIs: the sunk eco-tour boat on the roots at the water's edge (the signature: 2 tarps, 2 life vests, a rum, 2 inner tubes, 2 rope), the hardwood hammock on the hammock (2 hardwood, 2 dry grass, a rope), the crab mounds on the roots (2 raw crabs, back each night), the oyster roots (4 oysters on the mangrove's edge), the spit's palm grove and the hideout in the roots (a can of carne rusa and a plastic jug; "The mangrove's hideout"). Driftwood lies on the beach (4) and in the roots beside the water (3). It always offers the raft and the skiff, and rolls among the dolphins, the fishing boat and the board (with the rental shack). It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds. Land crabs come to its beach at night; no shark, moray, barracuda or jellyfish rule names it.

#### Scenario: A solo mangrove holds a raft and the skiff's parts
- **GIVEN** island 3 of `mangrove_maze` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its pick-ups are counted
- **THEN** it holds at least 6 driftwood, 2 inner tubes and 3 rope, at least 3 palms with coconuts, 4 oysters and 2 hardwood

#### Scenario: The skiff's parts are laid for a lone player
- **GIVEN** a 1-player run, offline, landed on the mangrove key
- **WHEN** the lone player gathers what the island laid for the skiff
- **THEN** they hold 6 nails, 2 resin and a fuel drum
