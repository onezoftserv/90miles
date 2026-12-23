## MODIFIED Requirements

### Requirement: Existence roll
Once per run the host SHALL roll from the run seed whether the run holds the secret, once for the pair. On success both pieces are always placed, one per island, on two different run indices inside the tuning window (2 to 5), so never on the sandbar or the final approach. The same seed always gives the same answer. A 1-player run rolls the same way. A run started from a clave (endings-progression "A trip with a clave") SHALL never hold the secret, whatever its number rolls: neither piece is placed, nothing else on its islands changes, and nothing in the game says so. A daily SHALL roll like any run.

#### Scenario: One run in three
- **GIVEN** the shipped tuning (run chance 0.33)
- **WHEN** the roll is made for 3,000 different seeds
- **THEN** between 30% and 36% of them hold the secret, and every one that does places the map and the compass on two different indices from 2 to 5

#### Scenario: Same seed, same plan
- **GIVEN** a seed whose roll succeeded with the map on index 3 and the compass on index 5
- **WHEN** the roll is made again from that seed in a solo offline game
- **THEN** it succeeds again with the map on index 3 and the compass on index 5

#### Scenario: Never and always
- **GIVEN** a tuning file with run chance 0, then one with run chance 1
- **WHEN** the roll is made for 100 seeds with each
- **THEN** no run holds the secret with chance 0, and every run holds both pieces with chance 1

#### Scenario: Solo, a friend's lucky trip
- **GIVEN** a normal run that held the map on island 3, and its four words given to a friend who plays alone, offline
- **WHEN** the friend searches the same spot of island 3
- **THEN** there is no map, and everything else on that island is as in the first run
