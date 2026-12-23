# libreta Specification

## Purpose

TBD - created by archiving change la-travesia. Update Purpose after archive.

## Requirements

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

### Requirement: Lines that answer the run
An arrival line SHALL answer what the peer already holds, in this order: a teammate who died since the last line (the `mourning` pool; written for each new death, fond and with a laugh in it, as at a Cuban wake, never at the death itself, never a name or a count); else a beached raft under 50 integrity (the `worn` pool, at most once a run); else an arrival at night (the `night` pool, at most once a run); else the stop's own line.

#### Scenario: Solo never mourns
- GIVEN a 1-player offline run
- WHEN the player arrives on any island
- THEN no `mourning` line is written, and the line is the stop's own, the worn one or the night one

#### Scenario: A teammate died on the last island
- GIVEN a 2-player run in which one player died on island 2
- WHEN the survivor arrives on island 3
- THEN the survivor's line is from the `mourning` pool, and the line on island 4 is not, unless another player died

### Requirement: The libreta's words
Every libreta text SHALL be handwritten, Spanish first with an English line beside it that keeps key slang, in the Cuban spoken voice (CLAUDE.md "Writing and dialogue"): the promise in the second person, the lines in the balsero's first person. No text names or quotes a real person, laughs at a death, shows a count of the dead, retells a specific incident or names a brand or a song (docs/LORE.md). Every promise SHALL be at most 180 characters and wrap to at most 8 lines of the card; every other line at most 125 characters and 5 lines. A data test holds all of them to it.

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

### Requirement: El álbum
The game SHALL keep, per machine and across runs, the creature kinds its players have seen, noted and killed, and SHALL use it to say each kind's sight line once ever and to make a known kind quicker to note.

#### Scenario: First sight
- **WHEN** the local player first comes within 7 tiles of a creature kind never seen on this machine
- **THEN** that player says the kind's sight line in a bubble held 1.5 s plus 1 s per 15 characters, and the kind is kept as seen

#### Scenario: Seen before
- **WHEN** a kind already in the album comes into sight in a later run
- **THEN** no line is said

#### Scenario: A known note
- **WHEN** a kind noted in an earlier run is watched unseen
- **THEN** its apunte is written in half the watch time

#### Scenario: Run end
- **WHEN** a run ends
- **THEN** its kills are kept in the album and the summary screen shows how many kinds have been seen out of all kinds that have a line

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the album fills, lines are said and the count shows exactly as with more players

### Requirement: The album on the libreta page
The libreta page SHALL list, after the notes, every creature kind this install has met with its name and line, killed kinds marked, and then one line with how many kinds are still to be met, naming none.

#### Scenario: A kind met
- **WHEN** the libreta page opens and the album has seen the land crab
- **THEN** the land crab's row shows its name and its sight line, and the heading counts 1 of all kinds

#### Scenario: A kind never met
- **WHEN** some kinds have never been seen on this install
- **THEN** one line says how many, with neither their names nor their lines, and there is none once all have been met

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the album shows on the libreta page as above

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

### Requirement: Album kills in co-op
In a co-op run every peer's album SHALL keep the run's kills when the run ends, whoever struck the blow, as the host's does.

#### Scenario: A client's kill
- **WHEN** a client's player kills a land crab in a co-op run and the run ends
- **THEN** the client's album keeps the land crab as killed, as the host's does

#### Scenario: Not counted twice
- **WHEN** the host shows a client a kill
- **THEN** the host's record counts it once and the client's counts it once

#### Scenario: Back in the run
- **WHEN** a client leaves mid-run after two crabs were killed, joins again, and the run ends
- **THEN** its album keeps the land crab as killed

#### Scenario: Solo
- **WHEN** one player plays offline and kills a land crab
- **THEN** the album keeps it as before (the solo player is the host)

### Requirement: How to play on the first runs
On a profile's first two runs, the libreta card SHALL show a "Cómo se juega" page ("How to play") right after the promise, naming the keys bound for walking, running, crouching to hide, picking up / opening / working and using the held item, and saying that swimming tires. Keys come from the input map, as the gamepad names them when a gamepad is plugged in. The page waits behind the promise, leaves after its reading time or on an interact press, never pauses, and shows on that peer only. From a profile's third run it no longer shows. With exactly 1 player, offline, it shows the same. The page sits at the foot of the screen, where it covers no speech bubble over the player.

#### Scenario: Solo first run
- **GIVEN** a solo run, offline, with exactly 1 player, on a profile with no runs
- **WHEN** the promise page is dismissed
- **THEN** the card shows "Cómo se juega" with "WASD: caminar." and the run goes on under it

#### Scenario: A third run
- **GIVEN** a profile that has played two runs
- **WHEN** a solo run starts and the promise page is dismissed
- **THEN** no page follows

#### Scenario: Solo, a line said under the page
- **GIVEN** a solo player on their first run with the page showing
- **WHEN** their balsero says a line of two rows
- **THEN** the bubble and the page do not overlap

### Requirement: The libreta says how to leave
Ashore, the libreta page SHALL open with "Pa' salir de aquí" ("Ways off the cay"), before the promise. Its first line is the raft's: every input of the whole build as have/need by name, counting what is laid down and what this player carries, or, once nothing is missing, the objective row's line; an island with no raft has none. Under it goes the hint of each other way off found on this island, in the order found, for as long as the party is on the island. While the island offers one that has a hint and has not been found, a last line says that there is another way and to look, read the signs and ask, naming nothing. At sea the section is absent. A player who joins gets the ways off already found, with no notice shown for them. The page reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: What the raft still takes, solo
- **GIVEN** one offline player on the sandbar with 2 inner tubes laid down and 2 driftwood in the bag
- **WHEN** they open the libreta
- **THEN** its first line reads "La balsa: 2/6 Madera de la costa, 2/2 Cámara, 0/3 Soga."

#### Scenario: A hint is kept
- **GIVEN** one offline player who found another way off and let its notice go
- **WHEN** they open the libreta
- **THEN** that way's hint is there

#### Scenario: A joiner reads what the party found
- **GIVEN** a host whose party has found a way off this island
- **WHEN** a friend joins and opens the libreta
- **THEN** the hint is there, and the friend saw no notice for it

### Requirement: Kinds seen from afar and by night
A creature kind marked as seen from afar SHALL count as seen once it is within 18 tiles to either side and 9 tiles up or down of the player, instead of within 7 tiles; the patrol boat is the one kind so marked. A kind that has a night line SHALL have it said, in place of its sight line, when the first sight is at night. Either way the kind is kept as seen and nothing more is said of it. It is local to each player: alone and in co-op it works the same.

#### Scenario: Off the view
- **GIVEN** a solo player, offline, who has never seen the patrol boat
- **WHEN** it is 12 tiles below them
- **THEN** nothing is said, and it is said when the boat is 8 tiles below them

### Requirement: What people asked, in the libreta
Ashore, the libreta page SHALL show "Lo que te pidieron" ("What they asked of you") under the ways off, with one line for each thing this peer's player was asked and can still do here. An open favour whose offer this player heard is listed, in its step's journal text, while the NPC stands on this island or travels with the party and the island has what it asks for; a step that asks for one item ends with have/need. A favour taken by hand (one with no reminding lines) is listed once the player has met the NPC and carries what it wants. A companion's status that things cure is listed with have/need of each. Done favours and those of someone left behind are not listed, and with nothing to list the block is absent. It reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, the wood for the trap
- **GIVEN** one offline player whom Ramón asked for 2 driftwood and who carries 1
- **WHEN** they open the libreta
- **THEN** it reads "Llévale a Ramón 2 de madera de la costa. 1/2."

#### Scenario: Done, and the next one
- **GIVEN** that player after handing him the wood
- **WHEN** they open the libreta
- **THEN** the wood is gone and his four traps are listed, 0/4

#### Scenario: Dayana's ankle
- **GIVEN** one offline player with Dayana limping along and nothing for her ankle
- **WHEN** they open the libreta
- **THEN** it reads "Dayana (tobillo partido): 0/1 Sábila, 0/1 Trapo." until she is splinted

#### Scenario: Only whoever was asked
- **GIVEN** a host and a client whose player Ramón asked for his traps (with 1 player it is that player)
- **WHEN** both open the libreta
- **THEN** the client's lists them and the host's does not

#### Scenario: Solo, left for later
- **GIVEN** one offline player whom Ramón asked for wood, who leaves the run for later
- **WHEN** they go on with it
- **THEN** the libreta still lists what he asked

### Requirement: What can be made, in the libreta
Ashore, the libreta page SHALL list, under what people asked, "Pa' armar donde estés" ("To make where you stand") with the ground recipes this peer's player knows, and "Pa' hacer en un banco" ("To make at a workbench") with those the bench's list offers. A recipe is listed when its list order is under 100, or when the bag holds something it uses. Each line names the recipe, what comes out when its name does not say it, have/need of each input, its tools, and what has to be in hand. What can be made now goes first and is ticked. A recipe tied to a weather is listed only in it. At sea both blocks are absent. The page reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, an empty bag
- **GIVEN** one offline player ashore carrying nothing
- **WHEN** they open the libreta
- **THEN** the ground's list reads "· Fogatica: 0/2 Madera de la costa, 0/1 Yesca." and the bench's names the fire, the rain catcher and the two ropes

#### Scenario: Solo, the bag brings the rest
- **GIVEN** that player with a rope in the bag
- **WHEN** they open the libreta
- **THEN** the nasa is listed with the wood it lacks and "1/1 Soga en la mano", and once the wood is carried it goes first, ticked

#### Scenario: At sea
- **GIVEN** a player on a crossing
- **WHEN** they open the libreta
- **THEN** neither list is there
