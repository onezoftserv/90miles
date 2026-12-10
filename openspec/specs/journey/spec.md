# journey Specification

## Purpose

TBD - created by archiving change la-travesia. Update Purpose after archive.

## Requirements

### Requirement: The journey's data
The run's journey SHALL be data in `game/resources/journey.tres`: the islands in order (a handmade layout id or a chain id each), the miles from Cuba at each, the total (90), the acts and the island index the ramp starts from. `Journey` reads it and nothing else decides where island `n` is: the island after it, its mile, its ramp stage (0 up to the ramp's first index, then one more per island) and its act. Shipped: sandbar 0, coast cay 6, four `reef_traps` cays at 20, 35, 50 and 66, land at 90; stages 0, 0, 1, 2, 3, 4. Adding or swapping a stop is a data edit. The lookups never read the party size, so with exactly 1 player they are the same.

#### Scenario: Solo reads the journey
- **GIVEN** a 1-player run, offline
- **WHEN** the journey is asked about island 3
- **THEN** it is `reef_traps` at mile 20, stage 1, in the act "El arrecife", and the island after it is `reef_traps`

#### Scenario: Past the last island
- **GIVEN** the shipped journey of 6 islands
- **WHEN** the journey is asked for the island after island 6
- **THEN** there is none, and the mile past it is 90

### Requirement: Travel follows the journey
An island that is the journey's island at its index SHALL lead to the journey's next island at the next index, whatever its layout names; a chain is generated from the run seed and that index (island-generation). An island that is not the journey's island at its index (a test fixture, a dev scene) follows its layout's `next_island`, and an off-graph cay that names none returns to the journey: it leads to the island after the one it was reached from. Capture releases (guardacostas-capture) follow the same rule. With exactly 1 player, offline, the player's crossing ending is the whole condition, as before.

#### Scenario: Solo leaves the coast cay
- **GIVEN** a 1-player run, offline, with run seed 1 on the coast cay (island 2)
- **WHEN** the player's raft crossing ends with them alive
- **THEN** island 3 of `reef_traps` for run seed 1 loads, the history's index is 3, and the run goes on

#### Scenario: The secret cay returns to the journey
- **GIVEN** a 1-player run that reached the secret cay from the sandbar (index 1)
- **WHEN** the player's crossing from the cay ends
- **THEN** the coast cay loads as island 2

#### Scenario: A fixture island keeps its own next island
- **GIVEN** a test layout that is not on the journey and names `chain_b` next
- **WHEN** the party leaves it
- **THEN** `chain_b` loads

### Requirement: The landing
Leaving the journey's last island by a crossing with at least one living rider SHALL be the final crossing: when nobody is left playing on the island, the party has landed at mile 90. On every peer `IslandTravel.landed` becomes true and `journey_landed` is emitted once, and the run is over (the summary shows, as when a run ends any other way). A run that ends with nobody alive, or by a capture's release from the last island, is not a landing. With exactly 1 player the landing needs only that player's crossing to end with them alive.

#### Scenario: Solo lands
- **GIVEN** a 1-player run, offline, on island 6
- **WHEN** the player's raft crossing ends with them alive
- **THEN** `landed` is true, `journey_landed` was emitted once, the islands reached are 6 and the run is over

#### Scenario: A whole solo run
- **GIVEN** a 1-player run, offline, with run seed 1
- **WHEN** the player crosses from each island in turn, mending or rebuilding the raft when it is refused or lost
- **THEN** they stand on islands 1 to 6 in order, islands 3 to 6 are the generated reefs of run seed 1 at those indexes, and the sixth crossing lands them

#### Scenario: Dying on the last island
- **GIVEN** a 1-player run on island 6
- **WHEN** the player dies there
- **THEN** the run is over, `landed` is false and `journey_landed` is never emitted

#### Scenario: One of two lands
- **GIVEN** a 2-player run on island 6
- **WHEN** one rider's crossing ends alive and the other player then dies on the island
- **THEN** the party has landed, on both peers
