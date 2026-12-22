## MODIFIED Requirements

### Requirement: A line per island
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL come from the island's own pool (`stop_<index>`, at least 4 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. A line of any pool (an island's, the shared one, the mourning, worn and night ones and the landing's) that this install's player read in an earlier finished run SHALL be passed over for the next in the pool, until all of them were read; then the one read longest ago is written. The profile keeps the ids read, bounded; the promise is not passed over. An island that already has its line SHALL write nothing more, so an island restarted after a capture, or reached again after being sent back, never writes twice. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

#### Scenario: Solo arrival on the coast cay
- GIVEN a 1-player offline run on the sandbar
- WHEN the player arrives on island 2
- THEN the libreta holds one entry for index 2 at the journey's mile for island 2, and the card shows it

#### Scenario: Solo capture restart
- GIVEN a 1-player run whose libreta holds island 2's line
- WHEN a capture restarts the previous island and the player then reaches island 2 again
- THEN the libreta still holds exactly one line, the same one

#### Scenario: Solo, four runs to island 2
- GIVEN a 1-player profile and a pool of four lines for island 2
- WHEN four runs in a row reach it and end
- THEN each run's libreta holds another of the four, and the fifth run reads the first one's again
