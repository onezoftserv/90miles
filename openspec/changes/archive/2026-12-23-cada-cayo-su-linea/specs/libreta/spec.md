## MODIFIED Requirements

### Requirement: A line per island
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL be about the cay itself, from its pool (`isle_<cay>`, or `isle_<cay>.<variant>`; at least 2 lines for every cay of island 2 or later), picked by the slot among the ones this player never read; with none left, or for a cay with no pool, it SHALL come from the stop's pool (`stop_<index>`, at least 8 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. A line of any pool (a cay's, a stop's, the shared one, the mourning, worn and night ones and the landing's) that this install's player read in an earlier finished run SHALL be passed over for the next in the pool, until all of them were read; then the one read longest ago is written. The profile keeps the ids read, bounded; the promise is not passed over. An island that already has its line SHALL write nothing more, so an island restarted after a capture, reached again after being sent back, or gone back to another day, never writes twice. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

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

### Requirement: Lines that answer the run
An arrival line SHALL answer what the peer already holds, in this order: a teammate who died since the last line (the `mourning` pool; written for each new death, fond and with a laugh in it, as at a Cuban wake, never at the death itself, never a name or a count); else, on a cay none of whose lines this player has read in this run or an earlier one, a line about that cay; else a beached raft under 50 integrity (the `worn` pool, at most once a run); else an arrival at night (the `night` pool, at most once a run); else the line of "A line per island". The `worn` and `night` pools SHALL hold at least 8 lines each.

#### Scenario: Solo never mourns
- GIVEN a 1-player offline run
- WHEN the player arrives on any island
- THEN no `mourning` line is written, and the line is the cay's, the stop's, the worn one or the night one

#### Scenario: A teammate died on the last island
- GIVEN a 2-player run in which one player died on island 2
- WHEN the survivor arrives on island 3
- THEN the survivor's line is from the `mourning` pool, and the line on island 4 is not, unless another player died

#### Scenario: Solo, the first time on a cay with a worn raft
- GIVEN a 1-player offline run whose player has never written about the blue hole
- WHEN they arrive there at night on a raft under 50 integrity
- THEN the line is about the blue hole, and the next run that gets there the same way writes a worn raft's line

### Requirement: Runs talk to each other
When a run ends, by death or by landing, the last line of that player's libreta (the line written on land after a landing) SHALL be saved, in both languages, in `user://perfil.cfg`: a versioned file that holds nothing else and never a name. A run that wrote no line keeps the line before it. A missing, broken or newer-version file reads as empty. On the next run the sandbar, in each of its variants and however it is dressed, SHALL hold a second sign two cells east of the hut note, reading in the sign note "Una hoja de libreta que devolvió la mar, pa'l que venga detrás:" and that line, since the line speaks of a cay further on; before any run has left one it shows a default line. Each peer shows its own profile's line. Tests SHALL use a scratch path (the profile sits beside the settings file the shell is given), never the real file.

#### Scenario: Solo first run
- GIVEN a 1-player game with no profile file
- WHEN the run starts
- THEN the sandbar note shows the default line

#### Scenario: Solo death leaves a line
- GIVEN a 1-player offline run that reached island 2 and then died
- WHEN the player picks "Otra vez"
- THEN the new run's sandbar note shows island 2's line of the run before, in the game's language, within the sign note's 8 lines

#### Scenario: Solo, the twin bars dressed
- GIVEN a 1-player game whose run starts on the twin bars with their dressing
- WHEN the run starts
- THEN the last run's page lies two cells east of the hut note, which is on the north bar

#### Scenario: Solo, a line about another cay
- GIVEN a 1-player offline run whose last line speaks of the watch post on the coast cay
- WHEN the next run starts on the sandbar
- THEN the note says the sea sent the page back, and the line under it is the watch post's
