## MODIFIED Requirements

### Requirement: A place behind the beach
A run that lands SHALL land in one of the places the game knows: the golf course, the marina, the coffee window, the dog beach, the hotel pool, the line outside the store, the movie shoot and somebody's fifteenth birthday. The run's number SHALL deal three of them, all different, for the left, straight ahead and the right, from dice of their own, so nothing else that number brings moves; the run lands at the one whose light its vessel took (`crossing`, "Three lights on the coast"), and at the one straight ahead when nothing was chosen or it was towed. Each place SHALL have two scenes: the first the first time the host lands there and every other time after, the second in between, by the host's own count ("The places you know"). The first vessel to settle its light with somebody of hers alive, or to touch land so where there were none, decides for the whole party.

The four scenes that land (*Todos*, *Los que llegamos*, *Solo*, *El Niño*) SHALL have a `place` slot, filled with the three pages of `lines.md` for that place: what is behind the sand, and the two of the dealt scene. It SHALL stand, so that the shore is always touched first and no place falls on a loss or on a call home: in *Todos* and *El Niño* after the piling's epilogue line and before Rodríguez's; in *Los que llegamos* after the vessel's page and before the pier's; in *Solo* after the wet sand and before the telephone. No other page of an ending SHALL change, but for the third telling of *Solo*'s wet sand, which stays on the beach, and no page SHALL be lost. A place's pages SHALL name nobody aboard, and their narrator says no number of those who arrived and speaks to nobody, so the same are true for one and for a full raft. With no place known the slot adds no page. Where this player, by their own book, had never landed at the place it tells ("The places you know"), neither Esc nor a gamepad's B SHALL leave the card, nor the hint offer it, before the last of the place's pages is written; from there on, and at a place they know, they do what "The landing card" says (its one exception). *Devuelto* and *Los que se quedan* have no place. A place is no ending: it changes neither which ending is picked, nor its music, nor the count of endings read. A new place SHALL be a dialogue file, a picture file and its name in the list. With exactly 1 player, offline, everything is the same.

#### Scenario: Solo, somebody on the grass
- **GIVEN** one offline player whose number deals the golf course ahead and its first scene
- **WHEN** they land with nobody
- **THEN** *Solo* reads its title, the raft, the loss if there was one, the wet sand, then the grass without a cow, the man in the cart and his answer, and then the telephone, the call home and the rest as before

#### Scenario: Solo, the same place again
- **GIVEN** one offline player who has landed once at the marina, and a number that deals it ahead
- **WHEN** they land there again, and then a third time
- **THEN** the second time they are asked for their port of departure, and the third they are charged by the foot as the first

#### Scenario: Solo, a known ending at a new place
- **GIVEN** one offline player who has read *Solo* and has never landed at the marina
- **WHEN** they land there alone and press Esc on the title
- **THEN** nothing happens and no button is offered to leave, until the last page of the marina is written: then Esc leaves for the summary; and the next time they land there it leaves from the title

#### Scenario: Solo, towed in
- **GIVEN** one offline player whose number deals the dog beach ahead and who called the fisherman on the radio
- **WHEN** he tows them across and they land
- **THEN** the place is the dog beach

#### Scenario: El Niño calls first
- **GIVEN** a party of two who land with Yunior after losing Papo
- **WHEN** *El Niño* plays
- **THEN** Yunior is the first on the sand, saves a place in line for whoever is missing, asks for a telephone and calls his mother; then the place's three pages come, and he closes with his credits as before

#### Scenario: Solo, sent home
- **GIVEN** one offline player whose raft the cutter rams on the last crossing
- **WHEN** *Devuelto* plays
- **THEN** no place is told and none is kept

#### Scenario: Solo, the raft came apart on the reef
- **GIVEN** one offline player who swims the last stretch
- **WHEN** they land alive
- **THEN** they land in the place whose light they had taken, and none of its pages speaks of the one that came apart

#### Scenario: Solo, the light on the left
- **GIVEN** one offline player whose number deals the golf course to the left
- **WHEN** they paddle for that light and land
- **THEN** the three pages are the golf course's, over its picture

#### Scenario: Solo, one of eight
- **GIVEN** 4,000 run numbers
- **WHEN** each deals its three
- **THEN** the three are always different, each of the eight is straight ahead in 11 to 14 of 100, and the same number always deals the same

#### Scenario: Solo, late for class
- **GIVEN** one offline player who has landed once at the hotel pool, and a number that deals it ahead
- **WHEN** they land there again
- **THEN** after the pool full to the brim beside the ocean comes the class with its flowered caps, and the teacher who says they are already warmed up, and nobody asks for a room number

### Requirement: The places you know
Each install SHALL keep the places where its own player has landed alive, as one lifetime count a place (`landed_at_<id>`, "What a run leaves counted"), under the same rules as any other count. It is the exception to "nothing on screen names these counts". The first time in a place SHALL be a prize of the run summary ("What the run won"): its name and how many places this player knows of those there are. The "Finales" side of the Recuerdos page SHALL say which places the player knows and how many there are, by their short names, over the last trips and only once one is known, in the order of the game's own list and with a comma between them; with all eight known it takes three rows of that column in Spanish and four in English, over the last seven trips ("Run log"). The prize of the last place there is to know SHALL sound as the last of any other kind does. It names no place that is not known. Nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a new place
- **GIVEN** one offline player who knows the marina and nothing else
- **WHEN** they land at the coffee window
- **THEN** the summary says "Caíste en la ventanita. Ya conoces 2 de 8 sitios. En ninguno te esperaban.", and "Finales" lists the marina and the coffee window

#### Scenario: Solo, a place that comes again
- **GIVEN** the same player, later
- **WHEN** they land at the marina again
- **THEN** there is no prize for it and the list does not change

#### Scenario: Solo, all of them
- **GIVEN** one offline player who knows seven places
- **WHEN** they land at the eighth and open "Finales"
- **THEN** the eight names are read whole over the last seven trips, in both languages, on Windows and at a finger's size on a phone

#### Scenario: Dead before the landing
- **GIVEN** a party of two of whom the client died on island 5
- **WHEN** the host lands at the dog beach
- **THEN** the host's profile knows it and the client's does not

### Requirement: Run log
Each install SHALL keep its last 100 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, how the run ended, and the ending its player read, if any. Each entry SHALL also keep, when known, the time it ended (UTC seconds), the game's version, the player's oficio, how many players the summary listed, the Experiencia level it was played at, how many seconds it lasted and the furthest mile the party got to. A run with an ending SHALL be listed by the ending's name, and a landing the player lived to see SHALL say how long it took, but for a row beside the keepsakes that would take a second line for it. The Recuerdos page SHALL show the last 7: beside the keepsakes as many of them as fit with every line whole (ui-shell "The logbook fills its page"), and always at least the newest; on "Finales" all of them, under the line of the places ("The places you know") once there is one. A malformed entry in the file SHALL be dropped, not shown; a malformed detail SHALL be left out and its run kept. Solo and co-op log the same way; nothing is synced between peers.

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

#### Scenario: Solo, room for the places
- **GIVEN** one offline player with ten logged runs, each told in one row, who knows one place
- **WHEN** they open "Finales"
- **THEN** it says "Has caído en la marina (1 de 8)." over their last seven trips, none of them cut
