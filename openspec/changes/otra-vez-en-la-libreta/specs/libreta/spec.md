## MODIFIED Requirements

### Requirement: The promise
When a run starts, each player SHALL see on their own HUD a cream paper card (the sign note's look and width; under the objective row at (200,44) ashore, in the sign note's place while that player rides a crossing) under the header "Día 1 · Milla 0" with that run's promise: three or four short handwritten sentences in the second person saying who the balsero left on the shore and what they promised, ending "Son noventa millas." The promise SHALL be picked from the `promise` pool of `game/resources/dialogue/libreta_lines.tres` as (run seed + the player's look slot) modulo the pool's size, so the same seed gives the same promise and the players of one co-op run each get a different one. The pool SHALL hold 16 promises, each with its answer for the landing. The card SHALL never pause, hold or block play: it leaves by itself after its reading time (1 s plus 1 s per 15 characters), an interact press dismisses it and still reaches the game, and it gives way when the player opens a sign note. The promise is not one of the libreta's island lines.

#### Scenario: Solo run opens on the promise
- GIVEN a 1-player offline run with run seed 3
- WHEN the run starts
- THEN the card shows the promise of seed 3 for that player's slot under "Día 1 · Milla 0", the tree is not paused and the HUD takes input

#### Scenario: Solo, the same seed again
- GIVEN a 1-player offline run with run seed 11 that is abandoned
- WHEN a new 1-player run starts with seed 11
- THEN it opens on the same promise

#### Scenario: Four slots, four promises
- GIVEN one run seed
- WHEN the promise is picked for slots 0, 1, 2 and 3 (with 1 player, slot 0 alone is drawn)
- THEN the four promises are different

### Requirement: A line per island
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL come from the island's own pool (`stop_<index>`, at least 8 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. A line of any pool (an island's, the shared one, the mourning, worn and night ones and the landing's) that this install's player read in an earlier finished run SHALL be passed over for the next in the pool, until all of them were read; then the one read longest ago is written. The profile keeps the ids read, bounded; the promise is not passed over. An island that already has its line SHALL write nothing more, so an island restarted after a capture, or reached again after being sent back, never writes twice. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

#### Scenario: Solo arrival on the coast cay
- GIVEN a 1-player offline run on the sandbar
- WHEN the player arrives on island 2
- THEN the libreta holds one entry for index 2 at the journey's mile for island 2, and the card shows it

#### Scenario: Solo capture restart
- GIVEN a 1-player run whose libreta holds island 2's line
- WHEN a capture restarts the previous island and the player then reaches island 2 again
- THEN the libreta still holds exactly one line, the same one

#### Scenario: Solo, four runs to island 2
- GIVEN a 1-player profile and a pool of eight lines for island 2
- WHEN four runs in a row reach it and end
- THEN each run's libreta holds another of the eight, and only the ninth run reads the first one's again

### Requirement: Feats in the libreta
When the party does a feat that has a line (a boss killed or driven off, a moray killed, a barracuda school broken), every peer SHALL write that line in its libreta once a run. A feat's line has several ways, and each peer writes the one its player has not read, in this run or an earlier one, the plain one first; when all were read, the one read longest ago. The way never changes what the feat counts for.

#### Scenario: The tiger driven off
- **WHEN** El Tigre is driven off for the first time in a run
- **THEN** every peer's libreta gets the drive-off line, and a second drive-off writes nothing

#### Scenario: No line
- **WHEN** a land crab is killed
- **THEN** nothing is written

#### Scenario: Solo
- **WHEN** one player offline drives the tiger off
- **THEN** their libreta gets the line

#### Scenario: Solo, the same feat in the next run
- **GIVEN** a 1-player offline profile whose last run broke a barracuda school
- **WHEN** the next run breaks one
- **THEN** their libreta says it in other words
