## ADDED Requirements

### Requirement: Mangrove ground
Mangrove and hardwood hammock SHALL be walkable ground: every keeper that walks an island (reachability, spawns, places, POI placement) walks them, and the island text has a glyph for each, written only on an island that has the terrain, so every reef keeps its text and hash. The generator's walk times count a mangrove cell at half speed (a step onto it costs twice its half-tiles) and every other walkable cell at full speed. No structure stands on mangrove unless its recipe names mangrove (none does); the small fire, the still and the rain catcher may stand on the hammock. People stand on dry ground only (sand, rock, scrub, the hammock), never in the roots. With exactly 1 player nothing differs.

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
Island `mangrove_maze` SHALL be a generated island (104×84 cells, 1,900–2,400 land cells, the far end 18–40 s from the landing at mangrove speed) with five POIs: the sunk eco-tour boat on the roots at the water's edge (the signature: 2 tarps, 2 life vests, a rum, 2 inner tubes, 2 rope), the hardwood hammock on the hammock (2 hardwood, 2 dry grass, a rope), the crab mounds on the roots (2 raw crabs, back each night), the oyster roots (4 oysters on the mangrove's edge) and the spit's palm grove. Driftwood lies on the beach (4) and in the roots beside the water (3). It always offers the raft and the skiff, and rolls among the dolphins, the fishing boat and the board (with the rental shack). It has no growth row and no shape deal: the same size at any index. Exactly 1 player can build a raft from what it holds. Land crabs come to its beach at night; no shark, moray, barracuda or jellyfish rule names it.

#### Scenario: A solo mangrove holds a raft and the skiff's parts
- **GIVEN** island 3 of `mangrove_maze` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its pick-ups are counted
- **THEN** it holds at least 6 driftwood, 2 inner tubes and 3 rope, at least 3 palms with coconuts, 4 oysters and 2 hardwood

#### Scenario: The skiff's parts are laid for a lone player
- **GIVEN** a 1-player run, offline, landed on the mangrove key
- **WHEN** the lone player gathers what the island laid for the skiff
- **THEN** they hold 6 nails, 2 resin and a fuel drum
