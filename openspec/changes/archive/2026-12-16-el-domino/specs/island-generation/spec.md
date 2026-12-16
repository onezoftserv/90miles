## ADDED Requirements

### Requirement: The dominoes night
On an on-graph island from the second (`min_island` 2) that is not the run's last island, the dominoes' set piece (`dominoes_night`, any family) SHALL stand when its roll holds for that island: `chance` 0.2 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0, so every peer knows it with no message and no other roll of the island moves. Standing, the host SHALL lay one box of dominoes (the item `dominoes`) as an ordinary pick-up on an open land cell 2 to 4 walking steps from the raft's build site (the solo spawn on an island with none): no palm, bench, chest, sign, tide pool, scenery or standing POI on it and no roof over it, so it lies in plain sight; the cell is chosen on dice of its own among those with no pick-up on them, after every other pick-up of the island is laid, and SHALL set the run flag `set_piece:dominoes_night:laid`. A run with that flag lays no box again: the flag is read by the host as it lays, so a later island whose roll holds lays nothing. With no such cell the box is not laid and the flag is not set. Every peer and every joiner sees the box through the pick-ups' own sync, and anyone picks it up and carries it as any item. It moves nothing of the island's. Solo: the one offline player finds it the same way.

#### Scenario: Solo, the box at camp
- **GIVEN** one offline player on island 2, the dominoes' set piece pinned to stand
- **WHEN** the island is furnished
- **THEN** one box of dominoes lies on a land cell 2 to 4 walking steps from the raft's build site, and the run has the flag `set_piece:dominoes_night:laid`

#### Scenario: Once a run
- **GIVEN** a run whose flags already hold `set_piece:dominoes_night:laid`
- **WHEN** a later island on which the piece stands is furnished
- **THEN** no box is laid

#### Scenario: Never on the first or the last island
- **GIVEN** the piece's roll read for islands 1 and 6 of 2,000 run seeds
- **WHEN** the islands are furnished
- **THEN** no box is laid on either

#### Scenario: One stay in five
- **GIVEN** 2,000 run seeds and island 3
- **WHEN** the piece's roll is read for each
- **THEN** it holds for 17 to 23% of them, and never at run seed 0

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the dominoes pinned to stand and pinned not to stand on the coast cay
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, creatures and every other pick-up are the same
