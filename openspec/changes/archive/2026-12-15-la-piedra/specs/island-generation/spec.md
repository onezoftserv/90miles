## ADDED Requirements

### Requirement: Cliff ground
Cliff SHALL be walkable ground at full speed, in no shade: every keeper that walks an island (reachability, spawns, places, POI placement) walks it, and the island text has a glyph for it, written only on an island that has cliff, so every reef keeps its text and hash. People may stand on it. With exactly 1 player nothing differs.

#### Scenario: A reef keeps its hash
- **GIVEN** a 1-player run with run seed 1, offline
- **WHEN** island 3 of `reef_traps` is generated
- **THEN** its text and hash are the ones it had before cliff was walkable

### Requirement: The rock colony painter
The `BIRD_CLIFFS` layout rule SHALL be painted from seeded integer steps: the reef's land steps with the chain's numbers; cliff on the shore within 2 cells of the coast that faces away from the lee; beach within the shore width of the lee coast (beach where both apply); rock on all other land; shallows round the land except where the nearest land is cliff, which stays deep water. Cliff counts as land in every check.

#### Scenario: Cliffs drop into deep water
- **GIVEN** island 4 of `rock_colony` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its terrain is read
- **THEN** every island was accepted within its attempts with no failure, it holds only deep water, shallows, beach, rock and cliff, most of its land is rock, its cliffs lie east of its beach and within 2 tiles of the water, water that touches only cliff is deep, and water that touches only beach is shallows

### Requirement: Rocky key contents
Island `rock_colony` SHALL be a generated island (72×96 cells, its spine running north and south, 1,300–1,700 land cells, the far end 8–24 s from the landing) with five POIs: the bird colony on a cliff top (the signature: 6 bird eggs within 4 tiles, laid again each dawn), the radio cave on rock (a 3×3 shade, the island's only shade; a rope and a cloth), the cairn on a cliff top (the binoculars one cell from it; climbed for 5 energy, it finds the island's routes and names the next cay), the rain pools on rock (three stacks of 3 rain cups, laid again after a squall) and the reef's flotsam on the beach. Driftwood lies on the beach (6, back after a squall) and on rock beside the beach (2). No palm, plant or fresh-water source other than the pools. It always offers the raft and the binoculars-and-swim route and may roll the fishing boat. It has no growth row and no shape deal. Exactly 1 player can build a raft from what it holds. Its beach is drawn as shingle.

#### Scenario: A solo rocky key holds a raft, water and the binoculars
- **GIVEN** island 4 of `rock_colony` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its pick-ups are counted
- **THEN** it holds at least 6 driftwood, 2 inner tubes and 3 rope, 9 rain cups in three stacks, 6 bird eggs, one binoculars beside the cairn, and no palm

#### Scenario: The only shade is the cave
- **GIVEN** the same islands
- **WHEN** their shaded cells are read
- **THEN** they are the 9 cells within 1 tile of the radio cave's cell
