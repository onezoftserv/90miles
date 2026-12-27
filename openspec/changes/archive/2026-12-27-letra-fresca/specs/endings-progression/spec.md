## MODIFIED Requirements

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the libreta itself, open on a dark screen, writes that player's days back one entry at a time under their day and mile, down its left leaf and then its right, then, beginning a leaf of its own, a line written on land (the `landing` pool of 9, one the player has not read first; none speaks of the papers, which the ending's own scene has just named), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. No time SHALL pass on the card, and no press turn an entry, while the fade of the landing still hides it. After the last entry's reading time and 3 s more, or a press, the card ends and, on a page turned (ui-shell "A run begins and ends on a page turned"), the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. When the ending has a picture, a photo cut from it around whoever stands in it SHALL stand over the line written on land, drawn a pixel for a pixel. An entry with no room under the last one SHALL go whole on the next leaf, and when both are full the leaf SHALL turn to a clean pair; the landing SHALL turn it too when the days have reached the right leaf. No entry is cut and nothing stands under the hint at the screen's foot. The words SHALL be as large as the player asked in the settings, here and on the caption. The longest line of every island, with the landing and the answer, SHALL fit one open pair on the 640×360 screen with normal letters. A player who lived to land before, by their profile, SHALL read, right after the ending's scene and before the first libreta entry, one line of their own about landing again: its own line for each landing from the second to the tenth, then another pool in turn, most of whose lines do not open on the same words; the sizes of the pools that turn once a landing SHALL share no factor, so that no two of them come back together; the summary lists it over the libreta. A landing their party made without them, dead by then, is none of theirs. When the player has read this ending's scene in a run before, one press of Esc or a gamepad's B, except in the first 0.5 s, SHALL leave the card for the summary, and the hint SHALL name that button; on a scene not read before it does nothing. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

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
- **THEN** after the scene the card says "Segunda vez que llego. Saludé a la playa como a una socia de años, y me viró la cara, como quien te debe dinero.", then reads the libreta back

#### Scenario: Solo, the tenth landing
- **GIVEN** exactly one player, offline, whose profile counts nine landings
- **WHEN** they land again
- **THEN** the card says "Décima vez. El de la gasolinera me hizo una tarjeta: a las diez llegadas, el café va gratis. Sigue aguao."

#### Scenario: Solo, nothing read in the white
- GIVEN a 1-player offline run that lands, its landing fade still covering the screen
- WHEN time passes, or the player presses a key
- THEN the card still shows its first entry with all its reading time, and the key only clears the fade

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

### Requirement: Keepsakes that say they helped
A keepsake whose work nothing else on the screen shows (the Pluma de galleguito, the Nudo del pescador, the Pedazo de mapa) SHALL say one line of its own on the notice row, as news, the first time in a run it does that work, to the player who carries it and to nobody else. The feather does it when a gull would have gone for its holder's food, the knot when a rock or debris hits the raft and the raft is still whole, the map when it shows a way off, after that way's own hint. The words are the keepsake's data in Spanish and English, and a keepsake without them says nothing. Each of the three SHALL have three ways of saying it, and its holder reads the first they never read in any run, then the one read longest ago. The knot's SHALL say what the knot does, that it took part of the hit, and not that the raft held. A dead player's keepsake does no work and says nothing. A run left for later remembers which have spoken, on the island it was left on too. It works the same with exactly one player offline.

#### Scenario: Solo, a gull
- **GIVEN** exactly one player, offline, with the feather and a coconut, near a gull
- **WHEN** the gull looks for food twice
- **THEN** the coconut is still there and the feather's line showed once

#### Scenario: Solo, a rock
- **GIVEN** exactly one player, offline, on a raft with the knot
- **WHEN** a rock hits the raft and it holds
- **THEN** the knot's line shows; had the raft broken, nothing would

#### Scenario: Two players
- **GIVEN** a host and a client who carries the knot
- **WHEN** debris hits their raft
- **THEN** the client reads the line and the host does not

#### Scenario: Solo, the knot in the next run
- **GIVEN** exactly one player, offline, whose knot spoke in the last run
- **WHEN** it speaks in this one
- **THEN** it says it in other words
