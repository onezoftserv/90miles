# island-generation (delta: reef-shapes)

## ADDED Requirements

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
