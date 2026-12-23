## MODIFIED Requirements

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the libreta itself, open on a dark screen, writes that player's days back one entry at a time under their day and mile, down its left leaf and then its right, then, beginning a leaf of its own, a line written on land (the `landing` pool of 4, picked from the run seed; one of them says that arriving was the hard part and that now begins "la otra cola: la de los papeles"), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. After the last entry's reading time and 3 s more, or a press, the card ends and the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. When the ending has a picture, a photo cut from it around whoever stands in it SHALL stand over the line written on land, drawn a pixel for a pixel. An entry with no room under the last one SHALL go whole on the next leaf, and when both are full the leaf SHALL turn to a clean pair; the landing SHALL turn it too when the days have reached the right leaf. No entry is cut and nothing stands under the hint at the screen's foot. The words SHALL be as large as the player asked in the settings, here and on the caption. The longest line of every island, with the landing and the answer, SHALL fit one open pair on the 640×360 screen with normal letters. A player who lived to land before, by their profile, SHALL read, right after the ending's scene and before the first libreta entry, one line of their own about landing again: its own line for each landing from the second to the sixth, then another pool in turn; the summary lists it over the libreta. A landing their party made without them, dead by then, is none of theirs. When the player has read this ending's scene in a run before, one press of Esc or a gamepad's B, except in the first 0.5 s, SHALL leave the card for the summary, and the hint SHALL name that button; on a scene not read before it does nothing. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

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
- **THEN** after the scene the card says "Segunda vez que llego. Mami no gritó: preguntó qué se me había quedao pa' tener que volver.", then reads the libreta back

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

### Requirement: The ending's picture
A run whose ending has a picture SHALL show it behind that ending's scene: a drawn place seen from above in the game's own ground art, at the hour the ending names, with the props its data lists. *Todos* SHALL show the party walking up a beach at dawn from the vessel they landed in; *Los que llegamos* the survivors at the root of a pier in the morning beside a row of chairs; *Solo* the lone survivor at a pay phone at dusk with a trail of footprints from the waterline; *Devuelto* the party crouched on the cutter's deck at night, a coast guard standing over them and the coast's lights behind; *El Niño* the kid at the waterline at sunrise with the others behind him. A prop tied to a vessel SHALL show only when the party landed in that vessel, and a prop tied to a run flag only while that flag holds (the galleguito, `galleguito_a_bordo`). The scene's pages SHALL be written on a caption card low on the picture, like subtitles, its first page (the title) as the caption's heading and its last two lines on show, keeping to the lower half of the screen so the people stay in view; after a landing, once the scene's pages are written, the picture SHALL darken under the shade and the libreta SHALL be read back as "The landing card" says. Reading times, presses and the end of the card SHALL be as before. The picture SHALL be drawing only, made on each peer from its own summary and never sent. An ending with no picture SHALL play the card as before. Solo: the picture works with one player and needs no teammate.

#### Scenario: Solo, a lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the *Solo* picture is behind the card with exactly one figure drawn in that player's look, at the pay phone, and the caption's heading is "Solo."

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
