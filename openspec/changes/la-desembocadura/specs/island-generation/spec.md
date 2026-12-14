# Spec Delta

## ADDED Requirements

### Requirement: The river painter
The `RIVER_MOUTH` layout rule SHALL be painted from seeded integer steps: the mangrove painter's land, sand spit, beach on the lee shore, mangrove on all other land and one 4-connected hardwood hammock of 30–45 cells where the ground lies highest, at least 3 cells from water; then one river of brackish water from a mouth on the mangrove coast, winding inland toward the hammock and stopping 3 cells short of it, 2 to 5 cells wide (its first steps two cells wider) with its line and width drifting as it goes; then backwaters of brackish water grown off the river's banks where the ground lies lowest, never on a coast cell, until the island's land count is its target. No mangrove cell touches deep water. Brackish water is swum and not waded, so every POI, pick-up and dry cell SHALL be reachable from the first landing cell on foot or wading, without crossing the river. Every peer paints the same island from the same dice.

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
The mangrove chain (`mangrove_maze`) SHALL list the variant `rio` with weight 0.5 against the standard's 1.0, so about one mangrove key in three is the river mouth (`docs/ISLANDS.md` "Chain variants", mangrove Variant B). The island is named "La desembocadura" ("The river mouth") with its own description, and each player says one line on landing. Its overrides set the layout rule to `RIVER_MOUTH`; its size, land, spit, beach, routes, guaranteed POIs, pick-ups and creature rules are the chain's. Its signature POI is the passenger launch, heeled over on the river's bank (`LAGOON_EDGE`, 10–45 s from the landing at mangrove speed) in place of the eco-tour boat, holding 3 life vests, 2 inner tubes, 2 rope, a tarp and 2 driftwood. Two bull sharks lie in the river's brackish water within 12 tiles of the launch; their posts roll after every other post rule, so no other island's creatures move, and the maze (which has no launch) has none. Exactly 1 player can build a raft from what it holds and reach every POI without swimming.

#### Scenario: Solo, landing at the river mouth
- **GIVEN** exactly one offline player whose island 3 is the mangrove key and draws the river mouth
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
