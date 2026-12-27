## ADDED Requirements

### Requirement: The libreta writes what the talk held
The pages the libreta writes of a first talk with Yunior, El Chino, Ramón, the lady of the cay, Tomás, the tourist, Yamilé, Marisol and the motor crew SHALL tell of no question, answer, payment or state of their favour that such a talk does not always hold, a friend's favour done before included. Solo, offline, the same.

#### Scenario: Solo, a first talk with Yunior
- **GIVEN** exactly one player, offline, whose first talk with Yunior has just closed
- **WHEN** the libreta writes of him, with any run seed
- **THEN** its line quotes nothing that he did not say

#### Scenario: After a friend fixed the motor
- **GIVEN** two players, one of whom has settled the motor crew's quarrel
- **WHEN** the other talks to the crew for the first time
- **THEN** the crew's greeting and the libreta's page speak of no motor that will not start

### Requirement: Tomás answers the way out
When Tomás will not follow a leader who leaves by swimming (the route "Binoculars and swim"), his words SHALL be about swimming and not about a raft, in at least two ways. Solo, offline, the same.

#### Scenario: Solo, swimming off
- **GIVEN** exactly one player, offline, with Tomás along and binoculars in the bag, on a cay with a route to swim
- **WHEN** they swim away
- **THEN** he says that he does not swim at his age, and stays

## MODIFIED Requirements

### Requirement: Tania's forecast knows the boats are in port
While the weather keeps the boat that goes round an island in port, wherever it was on its round, the forecast on a companion's badge SHALL say that it is in port, as "Tania reads the patrol's log" has it, and so SHALL a talk with no fresher news to tell (nothing of the boat while the hurricane blows). Neither SHALL tell of it as one that comes, nor give a time to its next pass. A boat docked with its squad ashore SHALL still count as here. Solo, offline, the same.

#### Scenario: Solo, a squall stops the boat halfway round
- **GIVEN** exactly one player, offline, with Tania on a cay whose boat is away on its lap
- **WHEN** a squall starts
- **THEN** her badge says "Lancha en puerto", and so does she once she has told the news of the squall

### Requirement: The NPC in the libreta
When the panel of a player's first talk with a standing NPC closes, that player's libreta SHALL gain one extra line about the NPC, picked from `game/resources/dialogue/<npc id>_libreta.tres`: from the `known` pool when this player met the NPC in an earlier run, however it ended ("NPC memory"), or from `known_<state>` when the file has one for the state the talk opened in, else from the pool of that state (`met_<state>`) when the file has one ("The note says what the talk told"), else from the `met` pool. The line SHALL be the pool's at (run seed + the player's look slot) modulo its size, or the first after it that this player has not read, or, when all were read, the one read longest ago. It is written under the island's day and mile, shown on the libreta card and kept like an island's line. It SHALL be written once per NPC per run (a note of a `met_<state>` or `known_<state>` pool is one of its own, so whoever has such a pool may have one line of each), never for a dead player, and it SHALL not count as the island's own line. Every NPC the libreta writes about SHALL have 3 `known` lines, each within the libreta card's limits for an island's line in both languages, which name nobody as a stranger and never say how an earlier run ended. The line is local to the peer, as the libreta is.

#### Scenario: Solo, once
- GIVEN a 1-player offline run with run seed 7 on island 3
- WHEN the player talks to Ramón four times
- THEN the libreta gains exactly one line, the pool's line for seed 7 and the player's slot, under island 3's mile, after the first panel closes

#### Scenario: Solo, the next island still writes
- GIVEN that libreta
- WHEN the player reaches island 4
- THEN island 4 writes its own line

#### Scenario: Each player's own
- GIVEN a host and a client on island 3 (with 1 player there is one libreta)
- WHEN only the client's player talks to Ramón
- THEN the client's libreta has the line and the host's does not

#### Scenario: Solo, somebody met in the run before
- GIVEN a 1-player offline profile whose last run talked to Ramón and ended
- WHEN the next run talks to him for the first time
- THEN the libreta gains a line of his `known` pool, and the run after that another one

#### Scenario: Solo, an old friend by his boat
- **GIVEN** a 1-player offline profile that knows Ramón from an earlier run
- **WHEN** the next run's first talk with him is by his boat
- **THEN** the libreta gains the line of the `known` pool of that state, about him and the boat
