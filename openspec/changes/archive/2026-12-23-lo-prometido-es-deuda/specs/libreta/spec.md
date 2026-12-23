## ADDED Requirements

### Requirement: What was left promised
When a run ends with this peer's player dead, the libreta on the summary SHALL open with a page headed "Pendiente" ("Still owed"), before every page written on the trip: how things stand on the shore with the promise that run opened on. The lines are the `promise_owed` pool of `libreta_lines.tres`, one for each promise in the promises' order, in Spanish and English, of at most 125 characters. Each SHALL laugh at the thing promised, never at the wait or the death. A player who landed, was taken home or stayed with the family has no such page, and a run cut short has none; whoever died has it, whatever became of the others. It is not kept as the libreta's last line, so the next run's sandbar never shows it. Each peer reads its own.

#### Scenario: Solo, lost on the second island
- **GIVEN** a 1-player offline run that opened on the brother's roof and reached the coast cay
- **WHEN** its player dies
- **THEN** the summary's libreta opens with "Pendiente" and the line about the roof, and the cay's page comes after

#### Scenario: Solo, a landing
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** no page is headed "Pendiente", and the last page answers the promise as before

#### Scenario: One friend lands, the other died
- **GIVEN** a 2-player run in which the client's player died and the host's landed
- **WHEN** the summaries show
- **THEN** the client's libreta opens with what they left promised, and the host's does not

### Requirement: The guard in the libreta
Each time the coast guard's scene ends and the party is let go, every living player's libreta SHALL gain a line about it, from the `captured` pool: the one this install's player has not read, in this run or an earlier one, the first of them first, and once all were read the one read longest ago. Caught by the American cutter, the line SHALL come from the `captured_us` pool and say that it was the Americans. The line SHALL claim nothing about where the party is taken, nor about a paper, which some of the scene's outcomes say was never written. Its day and mile are those of the place where the party is let go. A dead player's libreta gains none, and neither does a run that a cutter ends.

#### Scenario: Solo, caught twice
- **GIVEN** a 1-player offline run caught on the coast cay
- **WHEN** the guard takes its player back and catches them again
- **THEN** the libreta has two lines about the guard, in different words, and one about the cay

#### Scenario: Solo, the Americans
- **GIVEN** a 1-player offline run whose raft the American cutter stops off the last island
- **WHEN** the lieutenant's scene ends
- **THEN** the libreta's new line speaks of the Americans, and not of the guard

#### Scenario: Solo, let go onto a cay not written about
- **GIVEN** a 1-player offline run whose player talks the guard into letting them go on
- **WHEN** the next island loads
- **THEN** the card shows the line about the guard and then the island's own

## MODIFIED Requirements

### Requirement: The libreta in the run summary
The run summary SHALL show, under the players' rows, this peer's libreta so far under "La libreta": each line beside its day and mile, in order, all the lines starting at the same column. A run that wrote no line shows no libreta, but for the page "Pendiente" of whoever died ("What was left promised").

#### Scenario: Solo death on island 2
- GIVEN a 1-player offline run that reached island 2 and died there
- WHEN the summary shows
- THEN it lists island 2's line under "La libreta", below the player's row

#### Scenario: Solo death on the sandbar
- GIVEN a 1-player offline run that died on island 1
- WHEN the summary shows
- THEN the libreta holds the page "Pendiente" and no line about a cay

### Requirement: A line per island
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL be about the cay itself, from its pool (`isle_<cay>`, or `isle_<cay>.<variant>`; at least 2 lines for every cay of island 2 or later), picked by the slot among the ones this player never read; with none left, or for a cay with no pool, it SHALL come from the stop's pool (`stop_<index>`, at least 8 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. A line of any pool (a cay's, a stop's, the shared one, the mourning, worn and night ones and the landing's) that this install's player read in an earlier finished run SHALL be passed over for the next in the pool, until all of them were read; then the one read longest ago is written. The profile keeps the ids read, bounded, with the promise's among them ("The promise"). An island that already has its line SHALL write nothing more, so an island restarted after a capture, reached again after being sent back, or gone back to another day, never writes twice. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

#### Scenario: Solo arrival on the coast cay
- GIVEN a 1-player offline run on the sandbar
- WHEN the player arrives on island 2
- THEN the libreta holds one entry for index 2 at the journey's mile for island 2, and the card shows it

#### Scenario: Solo capture restart
- GIVEN a 1-player run whose libreta holds island 2's line
- WHEN a capture restarts the previous island and the player then reaches island 2 again
- THEN the libreta still holds exactly one line about that island, the same one, beside the guard's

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
