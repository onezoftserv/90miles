# island-generation delta: cada-cayo-su-nombre

## ADDED Requirements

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

## MODIFIED Requirements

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
