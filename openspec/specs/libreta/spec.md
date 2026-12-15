# libreta Specification

## Purpose

TBD - created by archiving change la-travesia. Update Purpose after archive.

## Requirements

### Requirement: The promise
When a run starts, each player SHALL see on their own HUD a cream paper card (the sign note's look and width; under the objective row at (200,44) ashore, in the sign note's place while that player rides a crossing) under the header "Día 1 · Milla 0" with that run's promise: three or four short handwritten sentences in the second person saying who the balsero left on the shore and what they promised, ending "Son noventa millas." The promise SHALL be picked from the `promise` pool of `game/resources/dialogue/libreta_lines.tres` as (run seed + the player's look slot) modulo the pool's size, so the same seed gives the same promise and the players of one co-op run each get a different one. The pool SHALL hold 8 promises. The card SHALL never pause, hold or block play: it leaves by itself after its reading time (1 s plus 1 s per 15 characters), an interact press dismisses it and still reaches the game, and it gives way when the player opens a sign note. The promise is not one of the libreta's island lines.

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
Each time the party arrives on an island of index 2 or more, each living player's libreta SHALL gain one line, shown on that player's card for its reading time under the header "Día <day> · Milla <mile>" (the mile from `Journey.mile_at`) and kept in arrival order. The line SHALL come from the island's own pool (`stop_<index>`, at least 4 lines per stop of the journey; the shared `other` pool for a stop with none), picked from the run seed, the slot and the index. An island that already has its line SHALL write nothing more, so an island restarted after a capture, or reached again after being sent back, never writes twice. Island 1 writes none. A dead player's libreta writes no more. The libreta is local: nothing is sent to another peer and nothing in the simulation reads it.

#### Scenario: Solo arrival on the coast cay
- GIVEN a 1-player offline run on the sandbar
- WHEN the player arrives on island 2
- THEN the libreta holds one entry for index 2 at the journey's mile for island 2, and the card shows it

#### Scenario: Solo capture restart
- GIVEN a 1-player run whose libreta holds island 2's line
- WHEN a capture restarts the previous island and the player then reaches island 2 again
- THEN the libreta still holds exactly one line, the same one

### Requirement: Lines that answer the run
An arrival line SHALL answer what the peer already holds, in this order: a teammate who died since the last line (the `mourning` pool; written for each new death, with respect and no joke, never a name or a count); else a beached raft under 50 integrity (the `worn` pool, at most once a run); else an arrival at night (the `night` pool, at most once a run); else the stop's own line.

#### Scenario: Solo never mourns
- GIVEN a 1-player offline run
- WHEN the player arrives on any island
- THEN no `mourning` line is written, and the line is the stop's own, the worn one or the night one

#### Scenario: A teammate died on the last island
- GIVEN a 2-player run in which one player died on island 2
- WHEN the survivor arrives on island 3
- THEN the survivor's line is from the `mourning` pool, and the line on island 4 is not, unless another player died

### Requirement: The libreta's words
Every libreta text SHALL be handwritten, Spanish first with an English line beside it that keeps key slang, in the Cuban spoken voice (CLAUDE.md "Writing and dialogue"): the promise in the second person, the lines in the balsero's first person. No text names or quotes a real person, jokes about the dead or the missing, shows a count of the dead, retells a specific incident or names a brand or a song (docs/LORE.md). Every promise SHALL be at most 180 characters and wrap to at most 8 lines of the card; every other line at most 125 characters and 5 lines. A data test holds all of them to it.

#### Scenario: One player reads any line
- GIVEN any line of `libreta_lines.tres`
- WHEN it is shown on the card or the sandbar note in Spanish or English to a 1-player game
- THEN it is not empty in either language and fits the card without being cut

### Requirement: Runs talk to each other
When a run ends, by death or by landing, the last line of that player's libreta (the line written on land after a landing) SHALL be saved, in both languages, in `user://perfil.cfg`: a versioned file that holds nothing else and never a name. A run that wrote no line keeps the line before it. A missing, broken or newer-version file reads as empty. On the next run the sandbar SHALL hold a second sign two cells east of the hut note, reading in the sign note "Una hoja de libreta bajo una piedra, pa'l que venga detrás:" and that line; before any run has left one it shows a default line. Each peer shows its own profile's line. Tests SHALL use a scratch path (the profile sits beside the settings file the shell is given), never the real file.

#### Scenario: Solo first run
- GIVEN a 1-player game with no profile file
- WHEN the run starts
- THEN the sandbar note shows the default line

#### Scenario: Solo death leaves a line
- GIVEN a 1-player offline run that reached island 2 and then died
- WHEN the player picks "Otra vez"
- THEN the new run's sandbar note shows island 2's line of the run before, in the game's language, within the sign note's 8 lines

### Requirement: The libreta in the run summary
The run summary SHALL show, under the players' rows, this peer's libreta so far under "La libreta": each line under its day and mile, in order. A run that wrote no line shows no libreta.

#### Scenario: Solo death on island 2
- GIVEN a 1-player offline run that reached island 2 and died there
- WHEN the summary shows
- THEN it lists island 2's line under "La libreta", below the player's row

#### Scenario: Solo death on the sandbar
- GIVEN a 1-player offline run that died on island 1
- WHEN the summary shows
- THEN it shows no libreta

### Requirement: A broken pack in the libreta
Breaking a feral dog pack (its second dog killed on an island) SHALL be a feat with a line: every peer writes it in its libreta once a run, as with a barracuda school broken. With exactly 1 player, offline, their own libreta gets it.

#### Scenario: Solo, the second kill
- **GIVEN** one offline player who has killed one feral dog on the resort
- **WHEN** they kill a second
- **THEN** their libreta gets the broken pack's line once, and a pack broken on a later island of the same run writes nothing more
