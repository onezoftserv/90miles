# libreta Specification

## Purpose

TBD - created by archiving change la-travesia. Update Purpose after archive.

## Requirements

### Requirement: The promise
When a run starts, each player SHALL see on their own HUD a cream paper card (the sign note's look, as wide as its words and the sign note's 240 px at most, centred; under the objective row with its top at y 44 ashore, low, its bottom at y 300, while that player rides a crossing) under the header "Día 1 · Milla 0" with that run's promise: three or four short handwritten sentences in the second person saying who the balsero left on the shore and what they promised, ending "Son noventa millas." The promise SHALL be picked from the `promise` pool of `game/resources/dialogue/libreta_lines.tres`: from (run seed + the player's look slot) modulo the pool's size on, the first one this install's player has not read in an earlier finished run, and once all of them were read the one read longest ago. So one seed gives a new profile one promise, the new players of one co-op run each get a different one, and a player's runs never open on the same one twice until all were told. The landing's answer SHALL be that promise's own. A run left for later and gone back to keeps its promise. The pool SHALL hold 18 promises, each with its answer for the landing. The card SHALL never pause, hold or block play: it leaves by itself after its reading time (1 s plus 1 s per 15 characters), an interact press with nothing else to do dismisses it and still reaches the game (a press on what the prompt names, or that a note, a window or the run menu takes, leaves it), and it waits, its time standing still, while a sign's note, the run menu or its map is open, a window lies over it or a danger is called at sea. The promise is not one of the libreta's island lines. A run that is gone on with (one player's, a party's, or a guest's who comes back into it) SHALL open instead on the last page written in that player's libreta, under its own day and mile, once the island they are on has its line; with no page written yet it opens on the promise. "Cómo se juega" waits behind either.

#### Scenario: Solo run opens on the promise
- GIVEN a 1-player offline run with run seed 3
- WHEN the run starts
- THEN the card shows the promise of seed 3 for that player's slot (the profile has read none) under "Día 1 · Milla 0", the tree is not paused and the HUD takes input

#### Scenario: Solo, the same seed again
- GIVEN a 1-player offline run with run seed 11 that is abandoned on its first island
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

### Requirement: Lines that answer the run
An arrival line SHALL answer what the peer already holds, in this order: a teammate who died since the last line (the `mourning` pool; written for each new death, fond and with a laugh in it, as at a Cuban wake, never at the death itself, never a name or a count); else, once a run, the raft that brought them being no more ("The raft that brought them is no more"); else, on a cay none of whose lines this player has read in this run or an earlier one, a line about that cay; else a beached raft under 50 integrity (the `worn` pool, at most once a run); else an arrival at night (the `night` pool, at most once a run); else the line of "A line per island". The `worn` and the `night` line SHALL be written only while the one in turn was read no later than the line "A line per island" would write, a line never read counting as the oldest, so that neither pool comes round sooner than the rest. The `worn` and `night` pools SHALL hold at least 8 lines each.

#### Scenario: Solo never mourns
- GIVEN a 1-player offline run
- WHEN the player arrives on any island
- THEN no `mourning` line is written, and the line is the cay's, the stop's, the worn one, the night one or the one about a raft that is no more

#### Scenario: A teammate died on the last island
- GIVEN a 2-player run in which one player died on island 2
- WHEN the survivor arrives on island 3
- THEN the survivor's line is from the `mourning` pool, and the line on island 4 is not, unless another player died

#### Scenario: Solo, the first time on a cay with a worn raft
- GIVEN a 1-player offline run whose player has never written about the blue hole
- WHEN they arrive there at night on a raft under 50 integrity
- THEN the line is about the blue hole, and the next run that gets there the same way writes a worn raft's line

#### Scenario: Solo, the night lines all read
- GIVEN a 1-player offline run whose player has read every line of the `night` pool and of the cay, and not every one of the stop's
- WHEN they arrive there at night on a sound raft
- THEN the line is one of the stop's they have not read, and the night one waits for a run in which it was read longer ago

### Requirement: The libreta's words
Every libreta text SHALL be handwritten, Spanish first with an English line beside it that keeps key slang, in the Cuban spoken voice (CLAUDE.md "Writing and dialogue"): the promise in the second person, the lines in the balsero's first person. No text names or quotes a real person, laughs at a death, shows a count of the dead, retells a specific incident or names a brand or a song (docs/LORE.md). A line written on reaching an island or land SHALL be true whatever the player came in (a raft, a boat, a board, a turtle, or swimming): only the lines for a worn raft, picked with that raft on the beach, and those for a raft that broke up ("The raft that brought them is no more") name it. Every promise SHALL be at most 180 characters and wrap to at most 7 lines of the card; every other line at most 125 characters and 5 lines. A data test holds all of them to it.

#### Scenario: One player reads any line
- GIVEN any line of `libreta_lines.tres`
- WHEN it is shown on the card or the sandbar note in Spanish or English to a 1-player game
- THEN it is not empty in either language and fits the card without being cut

#### Scenario: Solo, in on the board
- **GIVEN** one offline player who reaches island 4 lying on the board
- **WHEN** the libreta writes any of that stop's lines, a night's, a death's or a landing's
- **THEN** the line names no raft and no oar

### Requirement: Runs talk to each other
When a run ends, by death or by landing, the last line of that player's libreta (the line written on land after a landing) SHALL be saved, in both languages, in `user://perfil.cfg`: a versioned file that holds nothing else and never a name. A run that wrote no line keeps the line before it. A missing, broken or newer-version file reads as empty. On the next run the sandbar, in each of its variants and however it is dressed, SHALL hold a second sign two cells east of the hut note, reading in the sign note "Una hoja de libreta que devolvió la mar, todavía mojá:" and that line in quotation marks, since the line speaks of a cay further on; what the line itself quotes takes the inner marks (“ ” in Spanish, ' in English); before any run has left one it shows a default line. Each peer shows its own profile's line. Tests SHALL use a scratch path (the profile sits beside the settings file the shell is given), never the real file.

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
On a profile's first two runs, the libreta card SHALL show a "Cómo se juega" page ("How to play") after the promise, and after the page of a landing when there is one ("The page after a landing"), naming the keys bound for walking, running, crouching to hide, picking up / opening / working, using the held item, hitting and sleeping, and saying that swimming tires. On a phone's glass it names no button for running and says that one runs past the ring (phone-play "Words for a phone"). Keys come from the input map, by the names the controls page gives them ("Mayús", "Espacio") and as the gamepad names them when a gamepad is plugged in. Each is drawn as a key, as on every sign of a run, and no key is broken in two by the end of a row. The page waits behind the promise, leaves only once its whole reading time has passed on show, whatever is pressed (its time stands still while a sign's note, a window, the run menu, its map or a danger covers it), never pauses, and shows on that peer only. From a profile's third run it no longer shows. With exactly 1 player, offline, it shows the same. The page sits at the foot of the screen, where it covers no speech bubble over the player.

#### Scenario: Solo first run
- **GIVEN** a solo run, offline, with exactly 1 player, on a profile with no runs
- **WHEN** the promise page is dismissed
- **THEN** the card shows "Cómo se juega" with "[W][A][S][D]: caminar." and the run goes on under it

#### Scenario: A third run
- **GIVEN** a profile that has played two runs
- **WHEN** a solo run starts and the promise page is dismissed
- **THEN** no page follows

#### Scenario: Solo, a line said under the page
- **GIVEN** a solo player on their first run with the page showing
- **WHEN** their balsero says a line of two rows
- **THEN** the bubble and the page do not overlap

#### Scenario: Solo, the keys are not lost to the first sign
- **GIVEN** a solo player on their first run with the page showing
- **WHEN** they press interact, read a sign and close its note
- **THEN** the page is still there with the time it had left, and it says "[Espacio]: pegar."

### Requirement: The libreta says how to leave
Ashore, the libreta page SHALL open with "Pa' salir de aquí" ("Ways off the cay"), before the promise. Its first line is the raft's: every input of the whole build as have/need by name, counting what is laid down and what this player carries, or, once nothing is missing, the objective row's line; an island with no raft has none. Under it goes the hint of each other way off found on this island whose carrier has not left for good ("A way off whose carrier has left"), in the order found, for as long as the party is on the island. While the island offers one that has a hint, has not been found and whose carrier has not left for good, a last line says that there is another way and to look, read the signs and ask, naming nothing. At sea the section is absent. A player who joins gets the ways off already found, with no notice shown for them. The page reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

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

#### Scenario: Solo, the boat the storm took
- **GIVEN** one offline player on the storm key whose libreta has the hint of the family's boat
- **WHEN** the hurricane takes the boat and they open the libreta
- **THEN** that hint is gone, and no line says that there is another way on its account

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
Ashore, the libreta page SHALL list, under what people asked, "Pa' armar donde estés" ("To make where you stand") with the ground recipes this peer's player knows, and "Pa' hacer en un banco" ("To make at a workbench") with those the bench's list offers. A recipe is listed when its list order is under 100, or when the bag holds something it uses. Each line names the recipe, what comes out when its name does not say it, have/need of each input, its tools, and what has to be in hand. Under each line of the ground's list, fainter, SHALL stand the recipe's own description (what it is for and what ruins it): no bench ever shows those recipes, so nowhere else says it. What can be made now goes first and is ticked. A recipe tied to a weather is listed only in it. At sea both blocks are absent. The page reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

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

#### Scenario: Solo, what the rack is for
- **GIVEN** one offline player ashore with 2 driftwood in the bag
- **WHEN** they open the libreta
- **THEN** under the rack's line it reads "Dos palos clavaos en el suelo; ármalo con la pesca en la mano. Lo que tiendas se seca con el sol del día; de noche y con lluvia, no."

### Requirement: What is written at sea
An extra line written while the player rides a crossing (a bottle's paper, a creature noted) SHALL go into their libreta under the miles sailed at that moment, the number their HUD shows. On a crossing to or from an off-graph cay that is the mile of the island left. Ashore it is the island's mile. The same with one player.

#### Scenario: Solo, a bottle half way over
- **GIVEN** one offline player half way through the crossing that leaves island 2
- **WHEN** they read the paper in a bottle taken from the sea
- **THEN** the libreta's entry is under the mile half way between islands 2 and 3

### Requirement: First sights take turns
A kind's first-sight line SHALL be up for its whole time (1.5 s plus 1 s per 15 characters) before another kind's is said. With several new kinds in sight, those that can hurt (damage of their own, or the coast guard) go first, then the nearest. Only a kind that can hurt cuts in on a harmless one's line, no sooner than 1 s after it began, and the harmless line is said again afterwards if it had been up for less than half its time (ui-shell "The first sight of a creature gives way"). A harmless kind's line waits while the player says something else or somebody is talking to them, and none is said while the shell's fade covers this peer's picture. A kind whose turn has not come SHALL NOT be kept as seen. Solo: the same.

#### Scenario: Two harmless kinds
- **GIVEN** 1 player with a hutía 2 tiles away and a pelican 4 tiles away, both never seen
- **WHEN** they come into sight together
- **THEN** the hutía's line is up for its whole time and the pelican's follows it

#### Scenario: A warning cuts in
- **GIVEN** 1 player who has just begun to say the hutía's line
- **WHEN** a land crab never seen before comes into sight
- **THEN** the crab's line takes its place, has its whole time, and the hutía's is said again

#### Scenario: Under the dark screen
- **GIVEN** 1 player whose picture is covered by the fade of a landing, with a land crab in sight
- **WHEN** two seconds go by
- **THEN** nothing is said and the crab is not kept as seen, and its line is said once the picture is back

#### Scenario: In a talk
- **GIVEN** 1 player with a talk open and a pelican never seen in sight
- **WHEN** a land crab never seen comes close, and later the talk is closed
- **THEN** the crab's line is said at once, over the talk, and the pelican's once the talk is closed

### Requirement: What somebody who knows shows stays written
When every way off an island is shown at once (from a lookout, or by a companion who knows them), the libreta SHALL keep the hint of each, on every player's screen, exactly as it keeps a way found on foot, and SHALL no longer say that there is another to look for. The hints SHALL not be shown a second time on the notice row. A player who joins later SHALL have them written too. The same holds for exactly 1 player, offline.

#### Scenario: A lone player climbs the lighthouse
- **GIVEN** exactly 1 player, offline, on the lighthouse key, whose libreta says there is another way off
- **WHEN** they climb the tower
- **THEN** the libreta has the hint of every way off, and no longer says to look for another

#### Scenario: A friend, and one who comes later
- **GIVEN** a host and a friend on an island with ways off nobody has found
- **WHEN** Tomás names them all, and then a third player joins
- **THEN** the three libretas read the same

### Requirement: The page and the chart read clean
The libreta's page SHALL show no part of a row that its scrolled list cuts, neither at its head nor at its foot. On the route, the names of islands ahead SHALL be faded and still easy to read, no border of the sea runs through a stop's name, and the water reaches both shores. On the map a bench or a sign that a roof, the raft or another mark would cover SHALL stand beside it, clear of it, and the legend's pictures stand on the line of their words.

#### Scenario: Solo, the page at any place of its list
- **GIVEN** exactly 1 player, offline, with a page longer than its window
- **WHEN** they scroll it to any place
- **THEN** every row on show is whole

#### Scenario: Solo, the first island's map
- **GIVEN** exactly 1 player, offline, on the sandbar, whose bench stands at the hut's door
- **WHEN** they open the map
- **THEN** the bench is drawn beside the hut, and what no other mark covers stands on its own place

### Requirement: What was left promised
When a run ends with this peer's player dead, or is given up (by them, or by their host and they were told), the libreta on the summary SHALL open with a page headed "Pendiente" ("Still owed"), before every page written on the trip: how things stand on the shore with the promise that run opened on. The lines are the `promise_owed` pool of `libreta_lines.tres`, one for each promise in the promises' order, in Spanish and English, of at most 125 characters. Each SHALL laugh at the thing promised, never at the wait or the death. A player who landed, was taken home or stayed with the family has no such page, and neither has a run cut short that may go on; whoever died has it, whatever became of the others. It is not kept as the libreta's last line, so the next run's sandbar never shows it. Each peer reads its own.

#### Scenario: Solo, lost on the second island
- **GIVEN** a 1-player offline run that opened on the brother's roof and reached the coast cay
- **WHEN** its player dies
- **THEN** the summary's libreta opens with "Pendiente" and the line about the roof, and the cay's page comes after

#### Scenario: Solo, given up
- **GIVEN** a 1-player offline run on the second island
- **WHEN** its player gives it up
- **THEN** the summary's libreta opens with "Pendiente"

#### Scenario: Solo, a landing
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** no page is headed "Pendiente", and the last page, headed "Lo prometido" ("The promise"), answers it, with whoever it is about by name or by what they are to the player

#### Scenario: One friend lands, the other died
- **GIVEN** a 2-player run in which the client's player died and the host's landed
- **WHEN** the summaries show
- **THEN** the client's libreta opens with what they left promised, and the host's does not

### Requirement: The guard in the libreta
Each time the coast guard's scene ends and the party is let go, every living player's libreta SHALL gain a line about it, from the `captured` pool: the one this install's player has not read, in this run or an earlier one, the first of them first, and once all were read the one read longest ago. Caught by the American cutter, the line SHALL come from the `captured_us` pool and say that it was the Americans. The line SHALL claim nothing about where the party is taken, nor about a paper, which some of the scene's outcomes say was never written. Its day is the one the scene ends on, and its mile that of the cay the party was caught on, or had left when it was caught at sea, wherever it is set down. A dead player's libreta gains none, and neither does a run that a cutter ends.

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

### Requirement: A note says who it is about
Every line of a person's `*_libreta.tres` pools SHALL say who it is about by itself, in Spanish and in English: by their name, or by words that introduce somebody whose name the player does not know yet. A player reads it on the summary, or on the next run's sandbar, away from the person. `test_cuentas_claras.gd` lists the lines that introduce, with the words that do it.

#### Scenario: Solo, read after the run
- **GIVEN** a 1-player offline run in which the player met Marisol
- **WHEN** the summary shows its libreta
- **THEN** the line about her begins "Marisol no nada"

#### Scenario: A line added without a name
- **GIVEN** a new line in a person's pool that neither names nor introduces them
- **WHEN** the test suite runs
- **THEN** it fails and names the line

### Requirement: The car that brought you is on the page
While the carrier that brought the party floats off this landing, "Pa' salir de aquí" SHALL have a line that says so and what it takes to go on, or, once it wants for nothing, that it is ready: the route's own (`RouteData.beached_line_es`, `beached_ready_es` and their English), after the raft's and before the ways found. It goes when the carrier leaves with other riders. A way off that was granted on this island SHALL NOT keep up the line that says there is another and asks to look for it: whoever gave it said so. With exactly 1 player, offline, the same.

#### Scenario: Solo, the car is still there
- **GIVEN** one offline player whose almendrón brought them whole to an island with no car of its own, and who has found every other way off
- **WHEN** they open the libreta
- **THEN** it reads "El almendrón 'tá flotando en la orilla: con un bidón sigue viaje.", and nothing asks them to look for another way; with the drum in, it says to start it and go on

#### Scenario: Solo, no car
- **GIVEN** one offline player who landed on a raft
- **WHEN** they open the libreta
- **THEN** it says nothing of a car

### Requirement: A sight line for whoever bleeds
A creature kind that goes for blood MAY hold a second sight line, in Spanish and English and shorter than 70 letters. A player who is bleeding when they first see that kind SHALL say it in place of the kind's usual line, and of its night line. A kind that goes for whoever is worn out MAY hold one more, by the same rules, said when the player's energy is under what that kind strikes at and they are not bleeding. It is still said once ever, and the album's row keeps the usual line. The reef shark holds both. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, bleeding
- **GIVEN** 1 player, offline, bleeding, who never saw a reef shark
- **WHEN** one comes within 7 tiles
- **THEN** they say that they are bleeding and to keep out of the water

#### Scenario: Solo, worn out
- **GIVEN** 1 player, offline, not bleeding, with energy 15, who never saw a reef shark
- **WHEN** one comes within 7 tiles
- **THEN** they say that they have no strength left and to keep out of the water, and not that they can be easy

#### Scenario: Solo, whole
- **GIVEN** 1 player, offline, not bleeding and with energy 20 or more, who never saw a reef shark
- **WHEN** one comes within 7 tiles
- **THEN** they say the shark's usual line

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

### Requirement: The raft that brought them is no more
The first time in a run that the party reaches an island and the raft that brought it broke up at sea, or came ashore and the landing took it apart, each living player's libreta SHALL write that as the island's line, from a pool of its own (`wrecked`, at least three lines). Only a new death goes before it. The cay's own line, if it was never read, waits for another visit. Solo the same.

#### Scenario: Solo, ashore without a raft
- **GIVEN** exactly one player, offline, whose raft broke up on the way to a cay they had never seen
- **WHEN** they come ashore
- **THEN** the day's page tells of the raft, and the next island's tells of the island

### Requirement: Whoever was pulled aboard gets off
When the party lands from a crossing on which somebody pulled the castaway aboard, each living player's libreta SHALL note that he got off, once a run, in the way that player has read least of at least two. Not when the raft broke up or the cutter took it. Every peer knows whom a crossing helped from the crossing's result.

#### Scenario: Solo, a castaway brought ashore
- **GIVEN** exactly one player, offline, who pulled the castaway aboard
- **WHEN** the raft lands on the next island
- **THEN** the libreta writes the island's line and, after it, that the castaway went on his way

### Requirement: The book at the end is no list of walls
The first painted slogan a player reads in a run SHALL have a page of its own in the libreta. Every other SHALL be kept in fewer words, where the player can look it up during the run, and be left out of the book at the end and of the page the sea sends back.

#### Scenario: Solo, five slogans and a landing
- **GIVEN** exactly one player, offline, who read five slogans on an island and then landed
- **WHEN** the book at the end is read
- **THEN** one page is about a painted wall

### Requirement: The American deck is for who was on it
The libreta's page about being caught by the American cutter SHALL be written only for the players who were on the crossing it stopped. Whoever Rodríguez's squad had taken ashore keeps the page of that. With exactly 1 player, offline, the page is the one of the way they were caught.

#### Scenario: Yuni was ashore
- **GIVEN** Yuni taken on the island and Papo rammed at sea, and one scene for both
- **WHEN** the scene ends
- **THEN** Papo's libreta has a page about the cutter and Yuni's has none
