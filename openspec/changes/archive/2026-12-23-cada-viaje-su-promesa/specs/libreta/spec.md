## MODIFIED Requirements

### Requirement: The promise
When a run starts, each player SHALL see on their own HUD a cream paper card (the sign note's look, as wide as its words and the sign note's 240 px at most, centred; under the objective row with its top at y 44 ashore, in the sign note's place while that player rides a crossing) under the header "Día 1 · Milla 0" with that run's promise: three or four short handwritten sentences in the second person saying who the balsero left on the shore and what they promised, ending "Son noventa millas." The promise SHALL be picked from the `promise` pool of `game/resources/dialogue/libreta_lines.tres`: from (run seed + the player's look slot) modulo the pool's size on, the first one this install's player has not read in an earlier finished run, and once all of them were read the one read longest ago. So one seed gives a new profile one promise, the new players of one co-op run each get a different one, and a player's runs never open on the same one twice until all were told. The landing's answer SHALL be that promise's own. A run left for later and gone back to keeps its promise. The pool SHALL hold 18 promises, each with its answer for the landing. The card SHALL never pause, hold or block play: it leaves by itself after its reading time (1 s plus 1 s per 15 characters), an interact press with nothing else to do dismisses it and still reaches the game (a press on what the prompt names, or that a note, a window or the run menu takes, leaves it), and it waits, its time standing still, while a sign's note, the run menu or its map is open, a window lies over it or a danger is called at sea. The promise is not one of the libreta's island lines. A run that is gone on with (one player's, a party's, or a guest's who comes back into it) SHALL open instead on the last page written in that player's libreta, under its own day and mile, once the island they are on has its line; with no page written yet it opens on the promise. "Cómo se juega" waits behind either.

#### Scenario: Solo run opens on the promise
- GIVEN a 1-player offline run with run seed 3
- WHEN the run starts
- THEN the card shows the promise of seed 3 for that player's slot (the profile has read none) under "Día 1 · Milla 0", the tree is not paused and the HUD takes input

#### Scenario: Solo, the same seed again
- GIVEN a 1-player offline run with run seed 11 that is abandoned
- WHEN a new 1-player run starts with seed 11
- THEN it opens on the same promise

#### Scenario: Four slots, four promises
- GIVEN one run seed and profiles that have read no promise
- WHEN the promise is picked for slots 0, 1, 2 and 3 (with 1 player, slot 0 alone is drawn)
- THEN the four promises are different

#### Scenario: Solo, a press on something
- **GIVEN** a solo player on their first island beside a palm with the promise showing
- **WHEN** they press interact on the palm, and later with nothing in reach
- **THEN** the promise stays after the first press and leaves with the second

#### Scenario: Solo, a sign read under the page
- **GIVEN** a solo player with the promise showing
- **WHEN** they read a sign and close its note with interact
- **THEN** the promise comes back with the time it had left

#### Scenario: A client's run menu
- **GIVEN** a client with the promise showing, in a run no menu pauses
- **WHEN** they open the run menu, wait, and pick "Seguir" with the gamepad's A
- **THEN** the promise comes back with the time it had left

#### Scenario: Solo, a run picked up again
- **GIVEN** a 1-player offline run left for later on island 2
- **WHEN** the player goes on with it
- **THEN** the card opens on island 2's own page, under its day and "Milla 6", and not on the promise

#### Scenario: Solo, left on the first island
- **GIVEN** a 1-player offline run left on island 1, with no page written
- **WHEN** the player goes on with it
- **THEN** the card opens on the promise

#### Scenario: A party picks its run up again
- **GIVEN** a host and a friend who left their run on island 2
- **WHEN** both are in it again
- **THEN** each card opens on that player's own page of island 2

#### Scenario: Solo, one run after another
- GIVEN a 1-player offline profile
- WHEN eighteen runs in a row end, all of them with the same seed
- THEN they opened on eighteen different promises, and the nineteenth opens on the first one's

#### Scenario: Solo, the landing answers
- GIVEN a 1-player offline run that opened on the fifth promise because the fourth was read before
- WHEN the player lands
- THEN the landing's page ends on the fifth promise's answer


### Requirement: A line per island
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL be about the cay itself, from its pool (`isle_<cay>`, or `isle_<cay>.<variant>`; at least 2 lines for every cay of island 2 or later), picked by the slot among the ones this player never read; with none left, or for a cay with no pool, it SHALL come from the stop's pool (`stop_<index>`, at least 8 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. A line of any pool (a cay's, a stop's, the shared one, the mourning, worn and night ones and the landing's) that this install's player read in an earlier finished run SHALL be passed over for the next in the pool, until all of them were read; then the one read longest ago is written. The profile keeps the ids read, bounded, with the promise's among them ("The promise"). An island that already has its line SHALL write nothing more, so an island restarted after a capture, reached again after being sent back, or gone back to another day, never writes twice. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

#### Scenario: Solo arrival on the coast cay
- GIVEN a 1-player offline run on the sandbar
- WHEN the player arrives on island 2
- THEN the libreta holds one entry for index 2 at the journey's mile for island 2, and the card shows it

#### Scenario: Solo capture restart
- GIVEN a 1-player run whose libreta holds island 2's line
- WHEN a capture restarts the previous island and the player then reaches island 2 again
- THEN the libreta still holds exactly one line, the same one

#### Scenario: Solo, four runs to island 2
- GIVEN a 1-player profile that has read every line about the coast cay, and a pool of eight lines for island 2
- WHEN four runs in a row reach it by day with a sound raft and end
- THEN each run's libreta holds another of the eight

#### Scenario: Solo, one cay over several runs
- GIVEN a 1-player profile, a cay with two lines of its own and a stop with eight
- WHEN ten runs in a row reach it by day with a sound raft and end
- THEN the first two libretas hold the cay's two lines, the next eight the stop's, all different, and the eleventh run reads the first one's again

#### Scenario: Solo, gone back to at night
- GIVEN a 1-player offline run that reached a cay by day, on lines read before, and was left for later there at night
- WHEN the player goes on with it
- THEN the libreta holds the line it had, on its day, and no night one
