## MODIFIED Requirements

### Requirement: The NPC in the libreta
When the panel of a player's first talk with a standing NPC closes, that player's libreta SHALL gain one extra line about the NPC, picked from `game/resources/dialogue/<npc id>_libreta.tres`: from the `known` pool when this player met the NPC in an earlier finished run ("NPC memory"), else from the `met` pool. The line SHALL be the pool's at (run seed + the player's look slot) modulo its size, or the first after it that this player has not read, or, when all were read, the one read longest ago. It is written under the island's day and mile, shown on the libreta card and kept like an island's line. It SHALL be written once per NPC per run, never for a dead player, and it SHALL not count as the island's own line. Every NPC the libreta writes about SHALL have 3 `known` lines, each within the libreta card's limits for an island's line in both languages, which name nobody as a stranger and never say how an earlier run ended. The line is local to the peer, as the libreta is.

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
