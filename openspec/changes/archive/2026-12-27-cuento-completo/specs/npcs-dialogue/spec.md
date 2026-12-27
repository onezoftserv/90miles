## ADDED Requirements

### Requirement: The note says what the talk told
When the first talk of a run with a person opens in a state for which their libreta file has a pool of its own (`met_<state>`), the line that their first talk writes SHALL come from that pool, unless the player knows them from an earlier run. Ramón met by his boat SHALL have one, which speaks of him and the boat and not of his son. Solo, offline, the same.

#### Scenario: Solo, met by the boat
- **GIVEN** exactly one player, offline, who never met Ramón and talks to him first by his boat
- **WHEN** the talk is closed
- **THEN** the libreta gains one line, about him and La Esperanza II

#### Scenario: Solo, met by the traps
- **GIVEN** exactly one player, offline, whose first talk with Ramón is on the reef
- **WHEN** the talk is closed
- **THEN** the libreta gains a line of the pool of any first meeting

#### Scenario: Solo, by the boat and then by the traps
- **GIVEN** exactly one player, offline, who met Ramón by his boat on one island and talks to him by his traps on the next
- **WHEN** that talk is closed
- **THEN** the libreta has two lines about him, one of each pool

### Requirement: A quarrel told whole is left for a good while
Once every round of the quarrel of "A quarrel comes in rounds" was told on an island, the camp SHALL rest `argue_again_s` (300 s, data) before the first round comes again. Between two other rounds the rest SHALL stay `argue_rest_s`. Solo, offline, the same.

#### Scenario: Solo, building beside them
- **GIVEN** exactly one player, offline, who works beside the camp until its last round is over
- **WHEN** they go on working there
- **THEN** nobody shouts for 300 s, and then the first round begins

### Requirement: A lobster in a red tide
While the red tide is on, Ramón's words as he pays for the wood that mends his trap (`ramon_la_nasa`) SHALL say that the lobster is not to be eaten in a red tide and is good on a cay with clean water, to a stranger, to whoever he knows from another run, and quietly with a guard looking on. What he gives SHALL NOT change. Solo, offline, the same.

#### Scenario: Solo, paid in a red tide
- **GIVEN** exactly one player, offline, who brings Ramón two pieces of driftwood for his trap on a reef with the red tide
- **WHEN** he pays
- **THEN** they get the rope and the lobster, and are told to save it for a cay with clean water

## MODIFIED Requirements

### Requirement: The NPC in the libreta
When the panel of a player's first talk with a standing NPC closes, that player's libreta SHALL gain one extra line about the NPC, picked from `game/resources/dialogue/<npc id>_libreta.tres`: from the `known` pool when this player met the NPC in an earlier finished run ("NPC memory"), else from the pool of the state the talk opened in (`met_<state>`) when the file has one ("The note says what the talk told"), else from the `met` pool. The line SHALL be the pool's at (run seed + the player's look slot) modulo its size, or the first after it that this player has not read, or, when all were read, the one read longest ago. It is written under the island's day and mile, shown on the libreta card and kept like an island's line. It SHALL be written once per NPC per run (a note of a `met_<state>` pool is one of its own, so whoever hears that talk first may have one line of each), never for a dead player, and it SHALL not count as the island's own line. Every NPC the libreta writes about SHALL have 3 `known` lines, each within the libreta card's limits for an island's line in both languages, which name nobody as a stranger and never say how an earlier run ended. The line is local to the peer, as the libreta is.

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
