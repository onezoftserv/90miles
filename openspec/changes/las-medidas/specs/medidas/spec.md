## ADDED Requirements

### Requirement: What a medida is
A medida SHALL be one file of data: a number of its own that is never given to another, a name, the notice in formal Spanish and what the player answers, a plain line, what it changes, how hard it bites (one of three), which others it does not go with, its stamp, the line the libreta writes, the numbers it changes in the game's data, the recipes it closes and the rules it turns on by name. Adding one that needs no new rule SHALL need no script. A recipe it closes SHALL be closed for everybody, whoever knew it by oficio, was taught it or was lent it, and SHALL not be offered.

A run's medidas SHALL be in force on the host before anything of the run is made, and on each guest before their copy of the island is built from the host's. When the run is over, however it ends (landing, loss, given up, left for later, the host lost, the program's window closed), every number SHALL be what the game's files say again. Putting them in force twice, or taking them off twice, SHALL do nothing the second time. A run with none SHALL be the game as it is.

A medida SHALL change nothing of what a run's number deals but what its own requirement says: the same islands with the same land, people, finds, weather and seas. So none SHALL change what the land is made from, a chance raised to certain SHALL still take its place in the order of the dice, and no two medidas SHALL change the same number. On the secret cay a medida SHALL hold as on any island, and bring there nothing that never goes there (no patrol, no plane). With exactly 1 player, offline, all of it is the same, and that player is the host.

#### Scenario: Solo, and then without
- **GIVEN** one offline player whose run has two medidas and ends on island 3
- **WHEN** they go back to the title and start a run with none
- **THEN** every number of the game's data is what its file says, and that run is like any other

#### Scenario: Solo, a closed recipe
- **GIVEN** one offline player with a medida that closes a recipe a companion can teach
- **WHEN** the companion teaches it
- **THEN** it is still not among what they can make, and in their next run without the medida it is

#### Scenario: Solo, the same islands
- **GIVEN** two offline players on one number, one with a medida that adds patrols and one with none
- **WHEN** both take the same headings
- **THEN** they walk the same land, with the same finds, people, squalls and crossings, and the islands that had a patrol have as many boats as before

#### Scenario: Before the first island
- **GIVEN** a medida that puts something on the first island
- **WHEN** a host's trip starts, or a lone player's
- **THEN** it is there from the first moment, and a guest sees it too when their island appears

#### Scenario: The window closed in the middle
- **GIVEN** a run with a medida that is left through the pause menu, by closing the program's window, or because the host went away
- **WHEN** the title or the desktop is back
- **THEN** no number stays changed

### Requirement: How many, and which together
A run SHALL have at most two medidas. Two SHALL not go together when they undo each other, when together they leave a lone player no way out, when both have the same one answer, or when both take from a lone player the same thing they live on; each says which in its own requirement, and it holds both ways. A set with a third one, with two that clash, or with a name this copy does not know SHALL be cut down to the first ones that can stand together, in the order of their numbers, so a run never starts on a broken set.

#### Scenario: Solo, a set from an old file
- **GIVEN** a kept run whose file names a medida this copy does not know and one it does
- **WHEN** one offline player goes on with it
- **THEN** the run has the one it knows, and says so on the notice row

#### Scenario: Two that clash
- **GIVEN** two medidas that do not go together
- **WHEN** both are asked for at once by any way in (a file, a message, the window)
- **THEN** the run has only the one with the lower number

### Requirement: When the medidas open
The medidas SHALL open for a player when a run of theirs has landed, or when five have ended in a way that counts (a run given up, one left for later, a code and a daily played again are none of those). Whoever only ever joined others opens them the same way, by their own profile. The first summary of a run that counts, once they are open and this player has not been told, SHALL say it once, among what was won, with where they are; so also to a profile from before there were medidas. It has one text for who has landed and one for who has not. Until then no menu SHALL offer them: no button to tick them with, no list of them in Recuerdos. A trip that has one says so all the same to whoever is in it: a host's lobby, a friend's message, the run menu and the summary of that run, a Saturday's trip. A guest who has not opened them can play under the host's, and lands with the stamp like the rest. With no medida in the game none of this SHALL show and nobody SHALL be told.

#### Scenario: Solo, five times and no luck
- **GIVEN** one offline player who has never landed and whose fifth run ends in the water
- **WHEN** the summary shows
- **THEN** it says "Se abrieron las medidas." among what was won, with the words for who has not landed, and the button is there the next time they pick an oficio

#### Scenario: Solo, a profile from v1
- **GIVEN** one offline player whose profile has a landing from before there were medidas
- **WHEN** their next run that counts ends
- **THEN** its summary says "Se abrieron las medidas.", and the one after it does not

#### Scenario: Solo, before that
- **GIVEN** one offline player with four runs ended and none landed, on a day that is not a Saturday, who used nobody's message
- **WHEN** they press "Jugar a solas"
- **THEN** there is no button for them in the window of oficios and no list of them in Recuerdos

### Requirement: The rubber stamp
Landing with a medida SHALL put its stamp in the profile of everybody aboard the party that landed, those who joined halfway and those who died before the shore among them, once for each landing, for as long as the profile lives. A run that does not count (a code, a daily played again) SHALL give none; a counted daily that brings a medida SHALL. A medida whose own requirement asks for something more than landing gives its stamp only when that was done too. The stamp SHALL be the whole prize: no points, no level, no keepsake, no thing to carry, and nothing else in the game opens or becomes easier by it (a logro, which is worth nothing either, may read it). Each stamp SHALL have words of its own. The summary of each landing with a medida SHALL show its stamp among what was won, the first time and every other, and it leaves no "!" on "Recuerdos" ("News on the summary's buttons", of `ui-shell`): it has just been looked at. A run with medidas is otherwise a run like any other: it counts, its mile may be the best, and it goes in the log with their names. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first time
- **GIVEN** one offline player who has never landed with a certain medida
- **WHEN** they land with it
- **THEN** the summary shows its stamp among what was won, with its words, and Recuerdos has it from then on

#### Scenario: Solo, again
- **GIVEN** the same player, who lands with it a second time
- **WHEN** the summary shows
- **THEN** the stamp is among what was won with «Otra vez el cuño: CIRCULE.» and «Con esta has llegado 2 veces.», and Recuerdos says the same

#### Scenario: Somebody who did not see the shore
- **GIVEN** a party of three with a medida, one of whom died on island 5
- **WHEN** the other two land
- **THEN** the three profiles have the stamp, and the one who died reads that the run got it, not that they did

#### Scenario: Solo, on a loss
- **GIVEN** one offline player who drowns at mile 52 with two medidas
- **WHEN** the summary shows
- **THEN** it names both with the totals, and no stamp is given

### Requirement: A medida is said in the run
As a trip with medidas starts, the notice row SHALL say each once, with its name and its plain line («En vigor: El encargo. Lleva la caja de tu tía. No la abras.»), after what it already says of the first landing; and the libreta's card that opens the run SHALL have, right behind the promise (and behind "Cómo se juega", where that comes), one page with the player's line for each, for as long as the promise's takes to read, which then stays under the promise in the book. Whoever joins halfway SHALL read the same rows and the same page as they come in. The run menu of such a run SHALL have a button «Las medidas» at any time, for the host and for guests, that opens the window to read only. A run gone on with SHALL say the rows again and not the page. That page is never the line a run leaves in the sand for the next one. What each medida does is told where it happens, by its own requirement: the first time it bites the player SHALL be able to tell that it was the medida. What a medida says "the first time" in a run SHALL be counted for each player and not for the party: whoever comes in halfway reads the long line the first time it happens to them. What it writes in the libreta "the first time" is each player's own too. With exactly 1 player, offline, the same.

#### Scenario: Solo, on the sand
- **GIVEN** one offline player who sets out with one medida
- **WHEN** the first island is on screen and its opening words have passed
- **THEN** the row has said the medida and what it is, the libreta's second page has its line, and the run menu opens the window with it alone

#### Scenario: Halfway
- **GIVEN** a party on its third island with a medida
- **WHEN** a friend joins who has never heard of any
- **THEN** the row says its name and what it is on their screen, and their run menu opens its words, with what changes and the way out

#### Scenario: Solo, dead on the first island
- **GIVEN** one offline player whose run with a medida ends on island 1 with nothing else in the libreta but the promise
- **WHEN** their next run, with none, starts
- **THEN** the note in the sand is not the medida's line

### Requirement: A code with medidas
A trip with a code ("A trip with a clave") may have medidas too, ticked by whoever starts it or brought by a friend's message. The message to copy ("The words to give a friend") SHALL name the run's medidas after the series, by their names as written, the same in both languages. Reading a text ("What can be typed as a clave") SHALL look for those names after the four words, without minding capitals, accents or signs, and bring them with the number: they take the place of whatever was ticked, whether or not the list is open for that player, and go with their code: «Quitar la clave» SHALL take them off, and what was ticked before SHALL come back. Before "Usar" is pressed, the window of the clave SHALL say what the message brings («Trae La venganza del cangrejo.»). A text copied from the summary of a run that landed SHALL have each one's stamp in brackets behind its name («con El encargo (ENTREGADO)»), and reading passes over them. The names never stand before the four words, because one of their words (cangrejo) is in the list of the 256. Four words read aloud bring none. No such trip gives a stamp, and the window SHALL say so. With exactly 1 player, offline, the same.

#### Scenario: Solo, a friend's whole trip
- **GIVEN** one offline player with nothing ticked who pastes «90 MILLAS · Te paso la clave de mi viaje: guagua mango chancleta bolero · serie 3 · con La venganza del cangrejo · A ver hasta dónde llegas.»
- **WHEN** they press "Usar" and pick an oficio
- **THEN** the trip has that number and that medida, and landing gives no stamp

#### Scenario: Solo, the code dropped
- **GIVEN** one offline player whose list is not open and who used a message with La venganza del cangrejo
- **WHEN** they press «Quitar la clave» and pick an oficio
- **THEN** the trip is a normal one with no medida

#### Scenario: Solo, over the phone
- **GIVEN** the same player, who types only the four words
- **WHEN** the trip starts
- **THEN** it has the medidas they ticked themselves, or none
