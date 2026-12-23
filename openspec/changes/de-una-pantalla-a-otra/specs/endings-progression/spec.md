## ADDED Requirements

### Requirement: The ending's picture lives
While the scene of an ending is read, its picture SHALL move as the game does: each person in it breathes, one whole pixel up for 0.9 s and down for 0.9 s, each 0.37 s after the one before, so no two neighbours rise or fall at the same moment; a palm's crown leans a pixel; where a coast has lamps they burn steady, as the true shore's do at sea; by day a gull crosses with its shadow under it, the first 1.6 s after the picture comes up and then one every 10 s, each the other way; and a place that is all water rides a swell of 1 px. What moves SHALL be found in the picture that was drawn (its people, its palms, its ground, its hour), so a new drawing of it lives the same. A picture kept in the Recuerdos page SHALL be still: it is a photo. Drawing only, on each peer from its own clock; solo it is the same.

#### Scenario: Solo, a lone balsero at the phone
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the scene is read over the *Solo* picture
- **THEN** their figure breathes, the palms lean, and a gull crosses over them

#### Scenario: Four who made it
- **GIVEN** a landing in *Todos* with four figures
- **WHEN** 9 s pass
- **THEN** each was a pixel taller for half of them, and no two side by side moved at the same moment

#### Scenario: The coast's lamps
- **GIVEN** one offline player at an ending whose picture has a coast with lamps
- **WHEN** it is watched
- **THEN** every lamp stays lit: on the last crossing it is the false ones that flicker

#### Scenario: The album's photo
- **GIVEN** a solo player who opens an ending in the Recuerdos page
- **WHEN** they look at its picture
- **THEN** nobody in it moves

### Requirement: The captions arrive one after another
A new line on the ending's caption, or on the libreta's leaves after it, SHALL come in from 4 px under its place, faint in its first two steps, while the caption's paper grows to its new height and the lines before it walk to theirs, all within 0.15 s. When the scene is read the caption SHALL leave downwards as the libreta slides in, and the shade SHALL come down over the picture in 8 even steps. Every line has its final place, its full text and its whole reading time from the frame it is written. Solo and co-op are the same.

#### Scenario: Solo, the third line of a scene
- **GIVEN** a solo landing's scene with two lines on the caption
- **WHEN** the third is written
- **THEN** the first goes, the second walks up to its place, the third rises 4 px into its own, and 0.15 s later nothing moves

#### Scenario: Timings are those they were
- **GIVEN** the same pages read on the card before and after this change
- **WHEN** each has had its reading time
- **THEN** each page turned at the same moment

## MODIFIED Requirements

### Requirement: No skipping the summary
For 0.8 s after the run summary can first be seen, its buttons SHALL take no press from the keyboard, the gamepad or the mouse: the time begins as the dark over the run's end begins to lift, or as a landing's card gives way to the totals. The focus already sits on the first button and stays there: a direction pressed meanwhile SHALL NOT move it, nor the list while it is dark, and presses made meanwhile are dropped, not kept for later. After that, a press made while prizes are still coming out SHALL bring them all out, act on nothing else, and start the 0.8 s again. After that the buttons work as "Restart from the summary" says. The mouse wheel, and a press on the list itself, which holds nothing to press, SHALL move the list at any time: a finger drags it while the prizes come, and that press brings them all out too. Solo and co-op are the same.

#### Scenario: A held A button
- **GIVEN** a solo player, offline, holding the gamepad A button when they die
- **WHEN** the summary shows and they let go of A 0.3 s later
- **THEN** nothing is picked, the summary stays, and "Otra vez" keeps the focus

#### Scenario: After the delay
- **GIVEN** a solo summary shown 1 s ago with every prize out
- **WHEN** the player presses Enter
- **THEN** a fresh solo run starts

#### Scenario: Still in the dark
- **GIVEN** a solo summary that came up 1 s ago under a screen that is still dark
- **WHEN** the player presses Enter, and then pushes the stick to the right as they did when they died
- **THEN** the screen clears, no button is picked, "Otra vez" keeps the focus, and a press made 0.8 s after the dark began to lift works

#### Scenario: Solo, pressing on after the landing card
- **GIVEN** exactly one player offline whose first landing won seven prizes, two of them out so far
- **WHEN** they press A, and A again half a second later
- **THEN** the first press brings the other five out, the second does nothing, and no run starts until they press once more

### Requirement: The landing card
When the party lands at the end of the journey (`IslandTravel.journey_landed`, `landed`), each player who is alive SHALL see the landing card before the run summary: the libreta itself, open on a dark screen, writes that player's days back one entry at a time under their day and mile, down its left leaf and then its right, then, beginning a leaf of its own, a line written on land (the `landing` pool of 4, picked from the run seed; one of them says that arriving was the hard part and that now begins "la otra cola: la de los papeles"), then the answer to that run's promise (the `promise_kept` pool, the same position as the promise). Each entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written; a press (accept, interact or a click) writes the next at once, except in the first 0.5 s. No time SHALL pass on the card, and no press turn an entry, while the fade of the landing still hides it. After the last entry's reading time and 3 s more, or a press, the card ends and, on a page turned (ui-shell "A run begins and ends on a page turned"), the summary shows with the heading "Llegaste: noventa millas", the libreta listed under the rows, and its 0.8 s press gate starting then. When the ending has a picture, a photo cut from it around whoever stands in it SHALL stand over the line written on land, drawn a pixel for a pixel. An entry with no room under the last one SHALL go whole on the next leaf, and when both are full the leaf SHALL turn to a clean pair; the landing SHALL turn it too when the days have reached the right leaf. No entry is cut and nothing stands under the hint at the screen's foot. The words SHALL be as large as the player asked in the settings, here and on the caption. The longest line of every island, with the landing and the answer, SHALL fit one open pair on the 640×360 screen with normal letters. A player who lived to land before, by their profile, SHALL read, right after the ending's scene and before the first libreta entry, one line of their own about landing again: its own line for each landing from the second to the sixth, then another pool in turn; the summary lists it over the libreta. A landing their party made without them, dead by then, is none of theirs. When the player has read this ending's scene in a run before, one press of Esc or a gamepad's B, except in the first 0.5 s, SHALL leave the card for the summary, and the hint SHALL name that button; on a scene not read before it does nothing. A player who is dead when the party lands sees no card: their summary shows their libreta unfinished. A release by capture from the last island is not a landing.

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
