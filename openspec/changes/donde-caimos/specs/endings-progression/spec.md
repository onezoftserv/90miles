## ADDED Requirements

### Requirement: A place behind the beach
A run that lands SHALL land in one of the places the game knows: at first the golf course, the marina, the coffee window and the dog beach. The run's number SHALL deal three of them, all different, for the left, straight ahead and the right, from dice of their own, so nothing else that number brings moves; the run lands at the one straight ahead, whoever brought it there. Each place SHALL have two scenes: the first the first time the host lands there and every other time after, the second in between, by the host's own count ("The places you know"). The first crossing to touch land with somebody alive decides for the whole party.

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
- **THEN** they land in the same place as with a whole raft, and none of its pages speaks of one

### Requirement: The places you know
Each install SHALL keep the places where its own player has landed alive, as one lifetime count a place (`landed_at_<id>`, "What a run leaves counted"), under the same rules as any other count. It is the exception to "nothing on screen names these counts". The first time in a place SHALL be a prize of the run summary ("What the run won"): its name and how many places this player knows of those there are. The "Finales" side of the Recuerdos page SHALL say in one line which places the player knows and how many there are, over the last trips and only once one is known, in the order of the game's own list and with a comma between them. The prize of the last place there is to know SHALL sound as the last of any other kind does. It names no place that is not known. Nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a new place
- **GIVEN** one offline player who knows the marina and nothing else
- **WHEN** they land at the coffee window
- **THEN** the summary says "Caíste en la ventanita. Ya conoces 2 de 4 sitios. En ninguno te esperaban.", and "Finales" lists the marina and the coffee window

#### Scenario: Solo, a place that comes again
- **GIVEN** the same player, later
- **WHEN** they land at the marina again
- **THEN** there is no prize for it and the list does not change

#### Scenario: Dead before the landing
- **GIVEN** a party of two of whom the client died on island 5
- **WHEN** the host lands at the dog beach
- **THEN** the host's profile knows it and the client's does not

## MODIFIED Requirements

### Requirement: The ending's picture
A run whose ending has a picture SHALL show it behind that ending's scene: a drawn place seen from above in the game's own ground art, at the hour the ending names, with the props its data lists. *Todos* SHALL show the party walking up a beach at dawn from the vessel they landed in; *Los que llegamos* the survivors at the root of a pier in the morning beside a row of chairs; *Solo* the lone survivor at a pay phone at dusk with a trail of footprints from the waterline; *Devuelto* the party crouched on the cutter's deck at night, a coast guard standing over them and the coast's lights behind; *El Niño* the kid at the waterline at sunrise with the others behind him. A run that landed in a place ("A place behind the beach") SHALL show two pictures, one after the other and once each: where the ending's own is the arrival (*Todos*, *El Niño*), that one first, and the place's from its first page to the end of the scene; where it is what comes after (*Los que llegamos*, *Solo*), the scene SHALL open under the full shade, as if before day, the place's picture come out of it with the place's first page and stay until its last is read, and then the ending's own. Each change SHALL go down into the shade and up out of it while the next page is already being written: it takes no reading time and a press skips nothing by it. The photo over the line written on land ("The landing card", whose words on it this narrows) SHALL be cut from the picture that goes last, the place in *Todos* and *El Niño* and the ending's own in *Los que llegamos* and *Solo*, also when the pages were hurried past the change. A prop tied to a vessel SHALL show only when the party landed in that vessel, and a prop tied to a run flag only while that flag holds (the galleguito, `galleguito_a_bordo`). The scene's pages SHALL be written on a caption card low on the picture, like subtitles, its first page (the title) as the caption's heading and its last two lines on show, keeping to the lower half of the screen so the people stay in view; after a landing, once the scene's pages are written, the picture SHALL darken under the shade and the libreta SHALL be read back as "The landing card" says. Reading times, presses and the end of the card SHALL be as before. The picture SHALL be drawing only, made on each peer from its own summary and never sent. An ending with no picture SHALL play the card as before, and a place with no picture its pages over the ending's. Solo: the picture works with one player and needs no teammate.

#### Scenario: Solo, a lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive, with no place known
- **WHEN** the summary shows
- **THEN** the *Solo* picture is behind the card with exactly one figure drawn in that player's look, at the pay phone, and the caption's heading is "Solo."

#### Scenario: Solo, first the grass and then the telephone
- **GIVEN** one offline player who lands at the golf course with nobody
- **WHEN** the scene plays
- **THEN** the title, the raft and the wet sand are read in the dark, the golf course comes up with the grass without a cow and stays until the man's answer, with exactly one figure in that player's look beside him, and the pay phone is behind the rest, under the same heading "Solo."

#### Scenario: Everybody, first the beach and then the marina
- **GIVEN** two players who land at the marina with Papo
- **WHEN** *Todos* plays
- **THEN** the beach at dawn with the raft is behind the pages up to the epilogue's, and from the hundred yachts to the end the three of them stand on the dock

#### Scenario: The libreta after the picture
- **GIVEN** that landing card, with the scene's pages written
- **WHEN** the first libreta entry is written
- **THEN** the caption hides, the shade darkens over the picture and the open libreta shows the entry

#### Scenario: Devuelto
- **GIVEN** one offline player whose raft the cutter rams on the final crossing
- **WHEN** the summary shows
- **THEN** the *Devuelto* picture is behind the caption with that player crouched on the deck, and the card ends after the scene's pages

#### Scenario: The galleguito rode the last crossing
- **GIVEN** a landing in *Todos* with the flag `galleguito_a_bordo` set
- **WHEN** the picture is drawn
- **THEN** the gull stands on the sand ahead of the party; without the flag there is no gull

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
- **THEN** it says "Has caído en la marina (1 de 4)." over their last seven trips, none of them cut

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, a place landed at for the first time ("The places you know"), an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the ways off crossed by for the first time (the raft is never one) and the journey's cays reached for the first time, each variant apart (never on an install's first run), both with how many of how many the player has now, and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills that the next run starts with when this run raised any of them ("What a run leaves is not called all of it"), and the level, but for one that was 0 and is 0 (ui-shell, "News on the summary's buttons"); the closest thing to win has a plate of its own ("The closest thing to win"). After the Recuerdos page closes, the points SHALL be the ones left, and a keepsake just won SHALL say whether it still comes along. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

#### Scenario: Solo, a keepsake won
- **GIVEN** exactly one player offline whose run opens *Pluma de galleguito*
- **WHEN** the summary shows
- **THEN** under "Lo que ganaste" it shows the feather, "Recuerdo nuevo: Pluma de galleguito." and "Las gaviotas no te quitan na' de lo que llevas arriba."

#### Scenario: Solo, a plant for good
- **GIVEN** exactly one player offline whose run named the noni for the first time
- **WHEN** the run ends, landed or not
- **THEN** the summary has the prize "Ya conoces: noni.", and the next run's summary does not

#### Scenario: Four lost at sea
- **GIVEN** a party of four who all died, whose third player opened a keepsake
- **WHEN** that player's summary shows
- **THEN** it lists their own row, "Lo que ganaste", "Para el próximo viaje" and then the other three rows

#### Scenario: Nothing new
- **GIVEN** a profile that carries Construcción 2 and a run that opens nothing and raises no skill
- **WHEN** the summary shows
- **THEN** it has no "Lo que ganaste" and no line about skills

#### Scenario: Solo, points spent on the page
- **GIVEN** a solo player whose summary reads "+3 (tienes 5)"
- **WHEN** they buy Soga for 2 points on the Recuerdos page and come back
- **THEN** the summary reads "Puntos: te quedan 3."

#### Scenario: Solo, a prize left at home
- **GIVEN** a solo player whose summary reads "Recuerdo nuevo: Foto de la familia." and "Ya va en tu bulto."
- **WHEN** they take it out of the bag on the Recuerdos page and come back
- **THEN** the prize reads "Escógelo en Recuerdos."

#### Scenario: Solo, a new way off
- **GIVEN** exactly one player offline who had only left by raft and now rode the turtle
- **WHEN** the summary shows
- **THEN** "Lo que ganaste" reads "Otra manera de salir: la Vieja." and "Van 2 de 15."
