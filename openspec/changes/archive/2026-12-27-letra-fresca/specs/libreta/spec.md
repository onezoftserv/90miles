## ADDED Requirements

### Requirement: Back on the same cay
A landing on an island of index 2 or more that the party has landed on before in the run SHALL write a note in each living player's libreta, shown on their card: one of the six lines of `de_vuelta`, the first they never read, then the one read longest ago. The island's own line stays one. The only way back is a capture's, so the lines MAY speak of the coast guard. The first island writes none, nor does a guest who came in later. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, sent back and here again
- **GIVEN** one offline player who landed on the coast cay, was captured there and sent back to the sandbar
- **WHEN** they land on the coast cay again
- **THEN** the card shows a line about being back, and the libreta holds the cay's own line and that note

#### Scenario: Solo, a third time
- **GIVEN** the same player, sent back and landed once more
- **THEN** the card says it in other words

#### Scenario: Solo, gone on with
- **GIVEN** a 1-player run left for later on a cay it landed on twice
- **WHEN** the player goes on with it
- **THEN** the card opens on that note, once

### Requirement: Let go by the coast guard
When a whole-party capture ends with the party set down on the next island (the plea heard, the favour, Marisol), each living player's libreta SHALL write a note of that boat, once a run, in one of two ways, the one the player has not read; the cay writes its own line all the same. A landing by any other way, or a capture that sends the party back, writes none. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the captain lets them go
- **GIVEN** one offline player captured on island 2 whose plea is heard
- **WHEN** they are set down on island 3
- **THEN** the libreta holds island 3's own line and a note about arriving on the guard's launch

#### Scenario: Two players
- **GIVEN** a host and a client let go together
- **WHEN** both stand on the next island
- **THEN** each one's libreta holds the note

### Requirement: The page after a landing
When the last run of a player's profile ended with them on land, their next run SHALL show a second page after the promise, under the same header: one of the three lines of the pool `after_landing`, in turn by how many times they have landed. The libreta page lists it after the promise. A run after one that did not land, or that landed without them, has none, and a run gone on with keeps its own. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the run after the first landing
- **GIVEN** one offline player whose last run landed
- **WHEN** a new run opens
- **THEN** the card shows the promise and then, under "Día 1 · Milla 0", a line about having made it already

#### Scenario: Solo, after a death
- **GIVEN** one offline player who landed two runs ago and died in the last one
- **WHEN** a new run opens
- **THEN** the card shows the promise alone

## MODIFIED Requirements

### Requirement: A line per island
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL be about the cay itself, from its pool (`isle_<cay>`, or `isle_<cay>.<variant>`; at least 2 lines for every cay of island 2 or later), picked by the slot among the ones this player never read; with none left, or for a cay with no pool, it SHALL come from the stop's pool (`stop_<index>`, at least 8 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. A line of any pool (a cay's, a stop's, the shared one, the mourning, worn and night ones and the landing's) that this install's player read in an earlier finished run SHALL be passed over for the next in the pool, until all of them were read; then the one read longest ago is written. The profile keeps the ids read, bounded, with the promise's among them ("The promise"). A cay that already has its line SHALL write no other of its own, so an island restarted after a capture, reached again after being sent back, or gone back to another day, never writes twice ("Back on the same cay" adds a note); another cay of the same stop, taken at the fork after a capture, has its own. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

#### Scenario: Solo arrival on the coast cay
- GIVEN a 1-player offline run on the sandbar
- WHEN the player arrives on island 2
- THEN the libreta holds one entry for index 2 at the journey's mile for island 2, and the card shows it

#### Scenario: Solo capture restart
- GIVEN a 1-player run whose libreta holds island 2's line
- WHEN a capture restarts the previous island and the player then reaches island 2 again
- THEN the libreta still holds exactly one line of the island's own, the same one, beside the guard's and a note about being back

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

#### Scenario: Solo, the other cay of the fork
- GIVEN a 1-player run whose libreta holds the line of one of the two cays of stop 3
- WHEN a capture sends the player back and they head for the other one
- THEN the libreta gains that cay's own line
