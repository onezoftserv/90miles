## MODIFIED Requirements

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the cream paper card, centred on a dark screen, writes that player's libreta back one entry at a time under its day and mile, then a line written on land (the `landing` pool of 4, picked from the run seed; one of them says that arriving was the hard part and that now begins "la otra cola: la de los papeles"), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. After the last entry's reading time and 3 s more, or a press, the card ends and the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. The longest libreta SHALL fit the card on the 640×360 screen. A player who lived to land before, by their profile, SHALL read, right after the ending's scene and before the first libreta entry, one line of their own about landing again: its own line for each landing from the second to the sixth, then another pool in turn; the summary lists it over the libreta. A landing their party made without them, dead by then, is none of theirs. When the player has read this ending's scene in a run before, one press of Esc or a gamepad's B, except in the first 0.5 s, SHALL leave the card for the summary, and the hint SHALL name that button; on a scene not read before it does nothing. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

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
