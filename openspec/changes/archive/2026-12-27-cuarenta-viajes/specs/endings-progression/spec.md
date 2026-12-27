## MODIFIED Requirements

### Requirement: What to do next time
A death's row on the run summary SHALL say what the death could have been met with, after "Pa' que no te pase otra vez: " on the reader's own row, or after "Otra vez la misma piedra. A ver si con esto: " when the run before this one, as their log keeps it, ended the same way for them (and, when the tip itself is one they read in an earlier run, "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "), and after "Pa' que no te pase a ti: " on anybody else's. The tip is the cause's own in `game/resources/dialogue/death_tips.tres` (kind DEATH_TIPS, one state per cause, in the order they are to be learned), else the creature's counter text (`hint_es`, `hint_en`). It SHALL be the first of the cause's tips the reader has not read in an earlier run, on their own row and on a friend's, and once all were read the one read longest ago, whatever another copy of the game saves meanwhile; a run cut short whose summary never showed taught nothing. Every fixed cause except `removed` and `other`, and every creature that takes health, SHALL have one in Spanish and in English, of at most 160 characters; `thirst` and `drowning` SHALL have at least 6 and `hunger` at least 3. Players who died of the same cause hear it once, on the first of their rows shown. It is text only: each player's screen has their own, it changes no run, it is sent to nobody, and no number of deaths is written. The same with exactly 1 player offline.

#### Scenario: Solo, killed by the red crabs
- **GIVEN** a 1-player run whose player was killed by `raid_crab`
- **WHEN** the summary shows
- **THEN** the row says to stand ankle-deep in the water, get on the raft or light a fire

#### Scenario: A creature with no tip of its own
- **GIVEN** a player killed by `raya`
- **WHEN** the summary shows
- **THEN** the tip is the ray's own counter text

#### Scenario: Two players, one cause
- **GIVEN** a run in which two players died of thirst
- **WHEN** the summary shows
- **THEN** the first row has the tip and the second has none

#### Scenario: Solo, thirst again and again
- **GIVEN** a 1-player offline profile and six tips for `thirst`
- **WHEN** seven runs in a row end by thirst
- **THEN** the first six summaries give the six tips in the file's order and the seventh the first one again
- **AND** the second to the sixth open with "Otra vez la misma piedra. A ver si con esto: ", and the seventh with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, twice by a creature with one thing to say
- **GIVEN** a 1-player offline profile whose last run ended by `raya`, which has only its own counter text, and showed its summary
- **WHEN** the next one ends the same way
- **THEN** the row says that text again, opening with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, another stone
- **GIVEN** a 1-player offline profile whose last run ended by thirst
- **WHEN** the next one ends by drowning
- **THEN** the tip opens with "Pa' que no te pase otra vez: "

#### Scenario: Solo, with another window open
- **GIVEN** a 1-player offline profile that has read every tip for `thirst`, and another copy of the game that saves it during each run
- **WHEN** two runs in a row end by thirst
- **THEN** the second gives another tip than the first

#### Scenario: A dead guest goes back in
- **GIVEN** a guest on a new profile who died of thirst, whose host is lost and opens the run again
- **WHEN** they go straight back in and the run ends
- **THEN** their row gives the first tip for `thirst`, which no summary had shown them

#### Scenario: What happened to a friend
- **GIVEN** a run in which Papo drowned and Yuni died of thirst
- **WHEN** Yuni reads the summary
- **THEN** her own row's tip opens with "Pa' que no te pase otra vez: " and Papo's with "Pa' que no te pase a ti: "

### Requirement: Taken home from the last crossing
On the summary of a run that a cutter ended (`devuelto`), the row of this peer's living player SHALL say how that could have been met with, as a death's row does ("What to do next time"): after "Pa' que no te pase otra vez: ", or, when their run before this one ended the same way, after "Otra vez la misma piedra. A ver si con esto: " for a tip they have not read in an earlier run and "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: " for one they have; the first tip of the state `devuelto` of `death_tips.tres` they have not read, and once all were read the one read longest ago. The row still has no line about arriving. No other row says it.

#### Scenario: Solo, taken home three times
- **GIVEN** a 1-player offline profile and two tips for being taken home
- **WHEN** three runs in a row end that way
- **THEN** the first says to tie down, the second to paddle for the dark side, and the third to tie down again
- **AND** the second opens with "Otra vez la misma piedra. A ver si con esto: ", and the third with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, arrived
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** their row has no tip

### Requirement: The closest thing to win
The run summary SHALL show one thing to try next on a plate of its own between its list and its buttons (on a phone, beside the buttons at its foot), whole and in view whatever the list holds and wherever it is scrolled: the closed keepsake whose count is furthest along, with that count, where a keepsake or an ending that is somebody's counts as half way for three runs, from the one in which the player first met that person; with none begun, whatever is in turn among the closed keepsakes, the unread endings and, from island 3 on, a cay the player has stood on that has a way off they have never used: any such way off, another one each turn while what is left stays the same, and named on any of the cays it stands on that they know, so that each of them has its day; one the player uses in the run under way gives its place in the libreta to the next, and no other changes what the libreta asks for. The turn is kept in the profile and moves by one each run, once all that the run won is known and once however many windows or summaries of this install close that run, so none is skipped when another is won, and it waits while something begun is named; a thing a run named and then won before it closed for good gives its turn to the next, so winning it is never why the next run names again what this one ended on. A way off that does not stand on that cay in every run SHALL be said to be there sometimes. Where it takes no more than two rows (three on a phone's summary), the plate, there and on the title, SHALL say more: after a keepsake's hint what the keepsake does, and of a way off its own hint ("What has been seen") in place of "y no la has probao". The hint of a keepsake or of an ending that names a cay SHALL give its mile. What asks for a loss or comes by itself (the endings *Devuelto* and *Los que llegamos*, and once the player has landed the *Medalla de la Caridad* and the galleguito's feather) SHALL be named only when nothing else is left. With nothing left, no plate. Until an install's first landing it SHALL name only what the player has got far enough to try: each keepsake says from which island (its data), and what asks for a landing waits for one; with nothing in reach, the nearest. A keepsake is announced as "un recuerdo"; a player who has read no ending reads "un final", the others "otro final". The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the plate over the summary's buttons reads "Pa' la próxima, un recuerdo: Nudo del pescador." and "(2 de 3)"

#### Scenario: Solo, a run that won a lot
- **GIVEN** exactly one player offline whose run won eight prizes
- **WHEN** the summary shows
- **THEN** the plate is whole on the screen, over the buttons, and stays there while the list scrolls

#### Scenario: Nothing left
- **GIVEN** a profile with every keepsake open and every ending read and every way off used
- **WHEN** a run ends
- **THEN** the summary has no such plate

#### Scenario: Solo, a beginner
- **GIVEN** exactly one player offline who never got past island 2, with only *Foto de la familia* open
- **WHEN** their runs end, one after another
- **THEN** the line names three raft crossings, getting up after a fall or the coast guard, and never a shark, the storm key, a landing or an ending

#### Scenario: Solo, all in reach already open
- **GIVEN** the same player with those three open too
- **WHEN** a run ends
- **THEN** the line names *Cuchillo del abuelo*, the nearest of the rest

#### Scenario: Solo, nothing skipped
- **GIVEN** exactly one player offline who has landed once and wins a keepsake or an ending every other run
- **WHEN** their next eight runs end
- **THEN** each thing still left to win that does not ask for a loss has been named, and none twice in a row

#### Scenario: Solo, somebody met
- **GIVEN** exactly one player offline who has landed and has just met Yusnavy for the first time, with nothing begun by count
- **WHEN** the run ends
- **THEN** the line names *Pelota firmada* and says who Yusnavy is, on which cay and by which miles, and what the ball does

#### Scenario: Solo, a winner
- **GIVEN** exactly one player offline who has landed, with endings and keepsakes left
- **WHEN** their next thirty runs end
- **THEN** no line sends them to be caught, to leave somebody behind or to fall

#### Scenario: Three friends who landed together
- **GIVEN** a party of three who have just landed, with the lone landing (*Solo*) in turn
- **WHEN** the run ends
- **THEN** the line says "Llega por tu cuenta: ni socios ni gente de los cayos, sin nadie que te discuta el rumbo.", a run made without friends, and not that the others should be missing

#### Scenario: Solo, another way off
- **GIVEN** exactly one player offline who has reached island 3, with every keepsake open and every ending read, who has only ever left by raft
- **WHEN** a run ends
- **THEN** the line is "Pa' la próxima: en el banco de arena hay otra manera de salir. Con algo pa' mirar lejos y el día claro, hay quien se tira al agua y no espera ni por la balsa.", or the same of another cay they know

#### Scenario: Solo, every way off has its day
- **GIVEN** exactly one player offline who has stood on every cay and only ever left by raft, with nothing else left to win
- **WHEN** their next four hundred runs end
- **THEN** every way off that has a hint and stands on some cay has been named, each on a cay where it stands (the guard's dinghy, which waits on none, never is)
- **AND** no two runs in a row name the same one, none of them being used meanwhile

#### Scenario: Solo, a way off that comes and goes
- **GIVEN** the same player, who has used every way off that always stands
- **WHEN** a run ends
- **THEN** the line says "en el cayo del arrecife hay veces que aparece otra manera de salir", or the same of another cay they know

#### Scenario: A guest paid twice for one run
- **GIVEN** a guest whose run was counted when its host saved it, with the summary naming the feather, and who won it by landing another evening
- **WHEN** that run ends and the next one after it does
- **THEN** the two summaries name two different things

### Requirement: How far the run got
The run summary SHALL say, under its heading, the furthest mile from Cuba the run got to out of the journey's total, with one remark that weighs it, and draw it on a strip to scale with a flag at the furthest mile of the runs this install played before. The mile is that of the furthest island reached or, further out, of the crossing sailed, finished or not; a landing is the whole journey, and a detour off the journey adds none. The remark is the first that fits: landed (for a player who landed before and lived this one: the first time with people picked up on a cay, the shortest trip so far with the one before it, or else the shortest one to beat), stayed with the family, 20 miles or less from land, the first run, further than ever, the same as the best, 10 miles or less short of the best, and otherwise the best. A trip's length is the one the summary shows; only landings the player lived to see are compared, and a run cut short never is. A shortest trip SHALL sound as a further mile does. The profile SHALL keep the furthest mile, and the Recuerdos page SHALL show it. In co-op the mile is the party's and the best is each player's own. The same with exactly 1 player, offline.

#### Scenario: Solo, a first run
- **GIVEN** one offline player with a new profile who reached island 3 (mile 20)
- **WHEN** they die there and the summary shows
- **THEN** it reads "Milla 20 de 90. Primera marca: ya hay a quién ganarle."

#### Scenario: Solo, further than ever
- **GIVEN** one offline player whose best run got to mile 35
- **WHEN** a run ends at mile 52
- **THEN** the summary reads "Milla 52 de 90. ¡Más lejos que nunca! Antes: 35.", the flag moves to mile 52, and the profile keeps 52

#### Scenario: Solo, a death at sea
- **GIVEN** one offline player halfway through the crossing that leaves island 1
- **WHEN** they drown
- **THEN** the run's mile is halfway between those of islands 1 and 2, while "Islas" still reads 1

#### Scenario: Near land
- **GIVEN** a run that ends at mile 84
- **WHEN** the summary shows
- **THEN** it reads "Milla 84 de 90. ¡A 6 millas de la Yuma!"

#### Scenario: Two players, one dead before the landing
- **GIVEN** a party of two whose first player died on island 5 and whose second lands
- **WHEN** the dead player's summary shows
- **THEN** it reads "Milla 90 de 90. Tu gente llegó. Que te guarden café."

#### Scenario: A profile from before the miles were kept
- **GIVEN** a profile whose furthest island is 4 and that never landed
- **WHEN** it is read
- **THEN** its furthest mile is island 4's, so an equal run is no record

#### Scenario: Solo, a shorter trip
- **GIVEN** one offline player whose shortest landing took 32:40
- **WHEN** they land in 30:08 with nobody new
- **THEN** the summary reads "Milla 90 de 90. ¡Tu viaje más rápido! Antes: 32:40."

#### Scenario: Solo, people first
- **GIVEN** one offline player who has landed twice, never with anybody from the cays
- **WHEN** they land with Papo, in more or less time than before
- **THEN** the summary reads "Milla 90 de 90. ¡Primera vez con gente de los cayos!"

#### Scenario: Solo, a longer one
- **GIVEN** one offline player whose shortest landing took 27:11, who has landed with people
- **WHEN** they land in 35:55
- **THEN** the summary reads "Milla 90 de 90. Tu viaje más rápido sigue siendo el de 27:11."

### Requirement: What the next run sets out with
"Para el próximo viaje" on the run summary SHALL open with the oficio the next run plays ("Sales de Pescador.", a lone player only, whose "Otra vez" passes no lobby) and the chosen keepsakes ("En tu bulto: Foto de la familia."), and SHALL follow what the player changes from the summary. Once the install has landed, a player whose oficio has never landed SHALL read that ("Ese todavía no ha visto la Yuma."), and one whose oficio has landed SHALL read a line of its own about another oficio that has not, handwritten for each (what it can do that no other can): the one the goal over the buttons asks for, while that is a keepsake won by landing with an oficio ("The closest thing to win"), and otherwise a different one each run; "Tu oficio" then opens on that one and picks nothing. In a party, whose lobby asks for the oficio again, nobody reads the first of the two, and the second goes by the oficio each player has just played. Before a first landing, and with every oficio landed, there is no such line. The first landing of an install with each oficio SHALL be a prize that says how many oficios have not landed yet ("Primera llegada de Pescador."). A party's landing counts for whoever of it died on the way too, and their prize says "Primer viaje de Pescador que llega." The same with exactly 1 player, offline.

#### Scenario: Solo, another oficio
- **GIVEN** exactly one player offline on the summary of a run played as a Pescador
- **WHEN** they pick Mecánico in "Tu oficio"
- **THEN** the summary reads "Sales de Mecánico." and "Otra vez", which has the focus, starts a Mecánico's run

#### Scenario: Solo, the first landing as a Pescador
- **GIVEN** exactly one player offline who had never landed, playing a Pescador, with seven oficios in the game
- **WHEN** the run lands
- **THEN** the summary has the prize "Primera llegada de Pescador." with "Te quedan 6 oficios por pasar al otro lado.", and the next landing as a Pescador has none

#### Scenario: Dead before the others landed
- **GIVEN** a host who lands and a client who drowned on the way, both on new profiles
- **WHEN** the summaries show
- **THEN** the host's prize reads "Primera llegada de" their oficio and the client's "Primer viaje de" theirs "que llega.", and "Tu oficio" marks both as landed

#### Scenario: Solo, an oficio that has never landed
- **GIVEN** exactly one player offline who has landed, only ever as a Pescador, and keeps that oficio
- **WHEN** the summary shows
- **THEN** a line under "Sales de Pescador." names another oficio and what it can do, "Tu oficio" opens on it, and "Otra vez" still starts a Pescador's run

#### Scenario: Solo, the page asks for one oficio
- **GIVEN** exactly one player offline who has landed, never as a Músico, and whose goal is *Casete de son*
- **WHEN** the summary shows
- **THEN** the line under "Sales de Pescador." names the Músico and "Tu oficio" opens on them

#### Scenario: Solo, every oficio landed
- **GIVEN** exactly one player offline who has landed with all seven
- **WHEN** the summary shows
- **THEN** no line names another oficio

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the libreta itself, open on a dark screen, writes that player's days back one entry at a time under their day and mile, down its left leaf and then its right, then, beginning a leaf of its own, a line written on land (the `landing` pool of 9, one the player has not read first; one of them says that arriving was the hard part and that now begins "la otra cola: la de los papeles"), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. No time SHALL pass on the card, and no press turn an entry, while the fade of the landing still hides it. After the last entry's reading time and 3 s more, or a press, the card ends and, on a page turned (ui-shell "A run begins and ends on a page turned"), the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. When the ending has a picture, a photo cut from it around whoever stands in it SHALL stand over the line written on land, drawn a pixel for a pixel. An entry with no room under the last one SHALL go whole on the next leaf, and when both are full the leaf SHALL turn to a clean pair; the landing SHALL turn it too when the days have reached the right leaf. No entry is cut and nothing stands under the hint at the screen's foot. The words SHALL be as large as the player asked in the settings, here and on the caption. The longest line of every island, with the landing and the answer, SHALL fit one open pair on the 640×360 screen with normal letters. A player who lived to land before, by their profile, SHALL read, right after the ending's scene and before the first libreta entry, one line of their own about landing again: its own line for each landing from the second to the tenth, then another pool in turn, most of whose lines do not open on the same words; the sizes of the pools that turn once a landing SHALL share no factor, so that no two of them come back together; the summary lists it over the libreta. A landing their party made without them, dead by then, is none of theirs. When the player has read this ending's scene in a run before, one press of Esc or a gamepad's B, except in the first 0.5 s, SHALL leave the card for the summary, and the hint SHALL name that button; on a scene not read before it does nothing. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

#### Scenario: Solo landing
- GIVEN a 1-player offline run on the journey's last island with a line for every island reached
- WHEN the player's final crossing ends
- THEN the landing card plays over the hidden summary, no summary button takes a press meanwhile, and when the card ends the summary shows under "Llegaste: noventa millas" with every island's line, the line on land and the promise's answer

#### Scenario: Solo landing leaves the line written on land
- GIVEN a 1-player offline run that lands
- WHEN the next run starts
- THEN the sandbar note shows the line written on land

#### Scenario: Dead teammate at the landing
- GIVEN a 2-player run in which one player died on island 4 and the other lands
- WHEN the run ends
- THEN the survivor sees the landing card, and the dead player's summary shows "Fin del viaje" with their libreta up to island 4 and no card (with 1 player this case cannot arise: a solo death ends the run before any landing)

#### Scenario: Solo, landing again
- **GIVEN** exactly one player, offline, whose profile counts one landing
- **WHEN** they land again
- **THEN** after the scene the card says "Segunda vez que llego. Mami no gritó: me dijo que la llamara después, que empezaba la novela.", then reads the libreta back

#### Scenario: Solo, the tenth landing
- **GIVEN** exactly one player, offline, whose profile counts nine landings
- **WHEN** they land again
- **THEN** the card says "Décima vez. El de la gasolinera me hizo una tarjeta: a las diez llegadas, el café va gratis. Sigue aguao."

#### Scenario: The party landed without them once
- **GIVEN** a player whose profile counts one landing, of a run in which they died and a friend arrived
- **WHEN** they land alive for the first time, alone or with others
- **THEN** no such line is read

#### Scenario: Solo, an ending read before
- **GIVEN** exactly one player, offline, who has read the ending "Solo"
- **WHEN** they land alone again and press Esc on its first page
- **THEN** the summary shows at once, with the whole libreta in it

#### Scenario: A new ending
- **GIVEN** a player whose run ends on a scene they have never read
- **WHEN** they press Esc
- **THEN** the card goes on, and accept, interact or a click still write the next page

#### Scenario: One player lands and sees the photo
- **GIVEN** one offline player who lands after five islands with a line each
- **WHEN** the card writes the line on land
- **THEN** the five days stand on the left leaf, and the right one shows the ending's photo with that player in it, the line under it and then the promise's answer

#### Scenario: More days than a leaf holds
- **GIVEN** a libreta whose days have reached the right leaf
- **WHEN** the line on land is written
- **THEN** the leaf turns, and the photo, the line and the answer stand on a clean pair

#### Scenario: Large letters
- **GIVEN** the large letters chosen in the settings
- **WHEN** a player lands
- **THEN** the caption and the libreta are written large, the caption stays in the lower half of the screen, and every entry on show is whole

#### Scenario: Solo, nothing read in the white
- GIVEN a 1-player offline run that lands, its landing fade still covering the screen
- WHEN time passes, or the player presses a key
- THEN the card still shows its first entry with all its reading time, and the key only clears the fade

### Requirement: Run log
Each install SHALL keep its last 100 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, how the run ended, and the ending its player read, if any. Each entry SHALL also keep, when known, the time it ended (UTC seconds), the game's version, the player's oficio, how many players the summary listed, the Experiencia level it was played at, how many seconds it lasted and the furthest mile the party got to. A run with an ending SHALL be listed by the ending's name, and a landing the player lived to see SHALL say how long it took, but for a row beside the keepsakes that would take a second line for it. The Recuerdos page SHALL show the last 7, or as many of them as fit beside the keepsakes with every line whole (ui-shell "The logbook fills its page"), and always at least the newest. A malformed entry in the file SHALL be dropped, not shown; a malformed detail SHALL be left out and its run kept. Solo and co-op log the same way; nothing is synced between peers.

#### Scenario: Solo run logged
- GIVEN exactly one player offline
- WHEN a run that reached island 3 on day 2 ends with the player drowned
- THEN the Recuerdos page's Bitácora shows that run first, with island 3, day 2 and the cause

#### Scenario: Log bound
- GIVEN a profile with 100 logged runs
- WHEN another run ends
- THEN the profile still holds 100, and the oldest is gone

#### Scenario: A landing is listed by its ending
- **GIVEN** exactly one player offline whose fifth run landed alone on day 4, after 41 minutes and 20 seconds
- **WHEN** the Recuerdos page shows
- **THEN** the Bitácora's first line reads "5 · Solo, día 4 · 41:20"

#### Scenario: What later versions will ask
- **GIVEN** exactly one player offline, a *Pescador* at Experiencia level 2
- **WHEN** their run ends at mile 13 after 12 minutes and 35 seconds
- **THEN** its entry holds the time, the game's version, `pescador`, 1 player, level 2, 755 seconds and mile 13

### Requirement: Experiencia levels (world easing)
Each lost run (every player dead, or returned) SHALL add one Experiencia level (max 8), persisted in the install's profile (`user://perfil.cfg`, section `experiencia`). Per level the world SHALL apply: thirst and hunger drain ×0.97 (compounding, min ×0.76), patrol period +10 s, downed timer and solo last stand +5 s, and on every island of the journey a quarter more of the island's own driftwood and coconuts. The share is of what the island lays of each for this party at its stage: its pick-ups by their own count, its palms by theirs, rounded to the nearest unit. An island that lays none of an item gets none of it, so the late islands stay thinner than the early ones at every level (sin-regalo; it was one driftwood and one coconut per island, flat). Per level the party's shared raft SHALL also lose 5% less of its integrity to every hit (a rock, a waterspout, a squall, a shark, debris; not a leak, and not a board) and 10% less of its lashing wear to every landing, and the run's last island, where it is a bar or a buoy with no palms, SHALL hold a quarter of a rope for each player beside its driftwood, rounded: none at level 1, one at levels 2 to 5, two from level 6 (la-mano-del-mar). At level 0 none of this applies. A landing SHALL subtract 2 levels (min 0). Abandoning a run from the menu moves no level (what it pays: "A run that goes on without its player"). In co-op the host's level applies to the world and to every player's downed timer, because a client's profile is its own file and the host never trusts a client-reported value; the host sends the level to joiners in the world state. The secret cay is not an island for the per-island driftwood and coconuts: its contents never grow with levels, solo or co-op. Every page SHALL call the level by what it is, the sea's help ("Ayuda del mar"), and never "Experiencia" or a level of the player's. The summary SHALL show the new level and the old one, but for a level that was 0 and is 0, as when a player at level 0 lands, which it leaves out (ui-shell, "News on the summary's buttons"). A level gained, or kept above 0, adds the level's line and what it eases next run (thirst and hunger, coconuts and driftwood, the hits to the raft, in the tuning's numbers); a client reads instead that on someone else's boat the owner's help applies. A level lost to a landing says that the party landed: to a player who made it, in a sentence that changes with their landings ("What a landing says of the sea's help"); to one who had died before, that their people arrived and that the sea took it as a challenge. At level 0 a player who has landed SHALL not be called a stranger on the Recuerdos page, nor be told that the sea has not eased anything yet. The Recuerdos page SHALL show, under the level and its line, what the level eases in the tuning's numbers (the drains, the islands' share, the patrol's and the downed seconds, what the raft's hits and landings lose) and how a run moves it (a loss adds one level, a landing takes two). Every number is data (`experiencia_tuning.tres`). (Changes docs/GAME_DESIGN.md §14 "Difficulty and carry-over".)

#### Scenario: Fourth run
- GIVEN three lost runs and no landing
- WHEN a new run starts
- THEN thirst and hunger drain at ×0.913, patrols loop 30 s longer, the downed timer is 15 s longer, and each island of the journey holds 3/4 more of its own driftwood and coconuts, rounded: a lone player's sandbar holds 14 driftwood (8 at level 0) and 12 coconuts (7)

#### Scenario: The late islands stay thin
- GIVEN a 1-player run at Experiencia level 8
- WHEN island 6 is laid with 1 coconut at level 0
- THEN it holds 3 coconuts, three times its own, and fewer than island 3

#### Scenario: A party grows by its own stock
- GIVEN a 4-player run at Experiencia level 8 whose sandbar lays 28 coconuts at level 0
- WHEN the sandbar is laid
- THEN its palms hold 84 coconuts

#### Scenario: The page says what the level does
- GIVEN a profile at Experiencia level 3
- WHEN the Recuerdos page opens
- THEN under "Ayuda del mar: 3 de 8." and its line it reads "Sed y hambre −9%, coco y madera +75% por isla", the patrol's 30 s and the downed 15 s, "La balsa pierde 15% menos con cada golpe y 30% menos al llegar.", and "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles; si lo dejas a medias, igual.", and last "En partida ajena cuenta la ayuda de quien hospeda." (`cada-oficio-cumple`)

#### Scenario: Solo, the raft at the top level
- GIVEN exactly one player offline at Experiencia level 8 on a raft at 100
- WHEN a rock that takes 40 at level 0 hits it, and it then lands from an island of ramp stage 3
- THEN the rock takes 24 and the landing 9 (45 at level 0)

#### Scenario: Solo, rope on the last bar
- GIVEN exactly one player offline who lands on the final bar
- WHEN the player is at Experiencia level 8, and when at level 0
- THEN two ropes lie beside its driftwood at level 8, enough for two mends, and none at level 0

#### Scenario: A landing tightens the world
- GIVEN a profile at level 5
- WHEN the party lands
- THEN the profile is at level 3 and the summary says "Ayuda del mar: 3 (antes 5)"

#### Scenario: No bonus on the cay
- GIVEN a 1-player run at Experiencia level 8
- WHEN the party lands on the secret cay
- THEN it holds its listed coconuts and driftwood, with no extra driftwood or coconut

#### Scenario: Solo
- GIVEN exactly one player offline whose profile is at level 3
- WHEN the run starts
- THEN the run plays at level 3, and a lost run leaves the profile at level 4

#### Scenario: Solo, what a loss gives
- **GIVEN** exactly one player offline at level 2
- **WHEN** the run is lost
- **THEN** the summary reads "Ayuda del mar: 3 (antes 2). Ya sabes dónde 'tá el agua. La próxima viene más suave: sed y hambre −9%, coco y madera +75% por isla, golpes a la balsa −15%."

#### Scenario: Solo, a champion
- **GIVEN** exactly one player offline at level 0 whose run lands
- **WHEN** they open the Recuerdos page
- **THEN** it reads "Ayuda del mar: 0 de 8. El mar ya sabe quién tú eres: por eso no te regala na'." and, under it, only how a run moves it and whose help counts in somebody else's run

#### Scenario: A friend dead before the landing
- **GIVEN** a party of two at level 5 whose first player died on island 5 and whose second lands
- **WHEN** the first player's summary and log are read
- **THEN** the summary reads "Ayuda del mar: 3 (antes 5). Tu gente llegó, y el mar se picó: eso es respeto." and the log "Tu gente llegó", with the day

## ADDED Requirements

### Requirement: The medal that was spent
On the run summary, the reader's own row SHALL say, for a player who died after the Medalla de la Caridad had got them up in that run, that it already had: "La Caridad ya te había levantado una vez en este viaje. Los milagros también van por la libreta: uno por cabeza.", between the joke and the tip. Nobody reads it of anybody else, nor on a run the medal did nothing in, nor when they lived; a guest whose body was made anew after the medal was spent (they dropped out and came back, or the run was opened again another day) may read nothing of it. The same with exactly 1 player, offline.

#### Scenario: Solo, up once and down again
- **GIVEN** exactly one player offline with the medal in the bag, whom it got up on island 2
- **WHEN** they die on island 4 and the summary shows
- **THEN** their row says the medal had already got them up once, over the tip

#### Scenario: Solo, no medal
- **GIVEN** exactly one player offline who died with no medal in the bag
- **WHEN** the summary shows
- **THEN** no row speaks of it

#### Scenario: A friend's medal
- **GIVEN** a party of two in which Papo died after his medal had got him up
- **WHEN** Yuni's summary shows
- **THEN** Papo's row says nothing of the medal

### Requirement: What a landing says of the sea's help
A landing that lowers the Experiencia level SHALL say so, on the summary of a player who lived to see it, in a sentence that goes by how many times they have lived to see land (at least seven, data, in Spanish and in English), and not by the level, which comes back to the same number time and again. Every one SHALL be true at any level and for a guest, so none promises what the next run brings. No percentage follows it. A player who had died before the landing reads that their people arrived ("Experiencia levels (world easing)"). The same with exactly 1 player, offline.

#### Scenario: Solo, the first landing
- **GIVEN** exactly one player offline at level 5 who has never landed
- **WHEN** they land
- **THEN** the summary reads "Ayuda del mar: 3 (antes 5). Llegaste, y el mar se picó: eso es respeto."

#### Scenario: Solo, a loss and a landing, over and over
- **GIVEN** exactly one player offline at level 0
- **WHEN** they lose a run and land the next, five times
- **THEN** the five landings lower the level from 1 to 0 in five different sentences

#### Scenario: Solo, nothing left to lower
- **GIVEN** exactly one player offline at level 0 who lands
- **WHEN** the summary shows
- **THEN** it says nothing of a level that fell

#### Scenario: A guest
- **GIVEN** a guest at level 4 who lands on a friend's boat
- **WHEN** their summary shows
- **THEN** it says that their level went down to 2 and says nothing of what the next run brings
