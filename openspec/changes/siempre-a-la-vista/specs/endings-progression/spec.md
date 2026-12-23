## MODIFIED Requirements

### Requirement: The closest thing to win
The run summary SHALL show one thing to try next on a plate of its own between its list and its buttons (on a phone, beside the buttons at its foot), whole and in view whatever the list holds and wherever it is scrolled: the closed keepsake whose count is furthest along, with that count; with none begun, a closed keepsake, an unread ending or, from island 3 on, a cay the player has stood on that has a way off they have never used, a different one each run; with nothing left, no plate. Until an install's first landing it SHALL name only what the player has got far enough to try: each keepsake says from which island (its data), and what asks for a landing waits for one; with nothing in reach, the nearest. A player who has read no ending reads "un final", the others "otro final". The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the plate over the summary's buttons names Nudo del pescador and "(2 de 3)"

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

#### Scenario: Solo, another way off
- **GIVEN** exactly one player offline who has reached island 3, with every keepsake open and every ending read, who has only ever left by raft
- **WHEN** a run ends
- **THEN** the line is "Pa' la próxima: en el banco de arena hay otra manera de salir, y no la has probao.", or the same of another cay they know

### Requirement: No skipping the summary
For 0.8 s after the run summary shows, and after the fade it shows under has cleared, its buttons SHALL take no press from the keyboard, the gamepad or the mouse. The focus already sits on the first button, and presses made meanwhile are dropped, not kept for later. After that, a press made while prizes are still coming out SHALL bring them all out, act on nothing else, and start the 0.8 s again. After that the buttons work as "Restart from the summary" says. The mouse wheel, and a press on the list itself, which holds nothing to press, SHALL move the list at any time: a finger drags it while the prizes come, and that press brings them all out too. Solo and co-op are the same.

#### Scenario: A held A button
- **GIVEN** a solo player, offline, holding the gamepad A button when they die
- **WHEN** the summary shows and they let go of A 0.3 s later
- **THEN** nothing is picked, the summary stays, and "Otra vez" keeps the focus

#### Scenario: After the delay
- **GIVEN** a solo summary shown 1 s ago with every prize out
- **WHEN** the player presses Enter
- **THEN** a fresh solo run starts

#### Scenario: Solo, pressing on after the landing card
- **GIVEN** exactly one player offline whose first landing won seven prizes, two of them out so far
- **WHEN** they press A, and A again half a second later
- **THEN** the first press brings the other five out, the second does nothing, and no run starts until they press once more

### Requirement: Endings seen
Each install SHALL keep the endings whose scene its player has read, in `user://perfil.cfg`. A player who died before the party landed reads none. The Recuerdos page SHALL list every ending: a read one by its name, any other as "¿?", each with one line on how it is reached, which asks for no more than the ending does: *Todos* asks for the companions who came along, never for people met and left where they were. The run summary SHALL name an ending read for the first time, and how many of them are read; one read before is not named again. An ending's name and hint are read from its dialogue file. Nothing is synced between peers.

#### Scenario: A first landing alone
- **GIVEN** a new profile and exactly one player offline
- **WHEN** the player lands with nobody
- **THEN** the summary reads "Final nuevo: Solo. Llevas 1 de 6."

#### Scenario: A second one the same
- **GIVEN** the same player, who lands alone again
- **WHEN** the summary shows
- **THEN** it does not name *Solo*, and "Finales" still counts 1 of 6

#### Scenario: An ending not read
- **GIVEN** a profile that has read only *Solo*
- **WHEN** the player turns the Recuerdos page to "Finales"
- **THEN** the other five read "¿?", and each says how it is reached when focused

#### Scenario: Dead before the landing
- **GIVEN** a party of 2 in which the client died and the host lands
- **WHEN** the summaries show
- **THEN** the host's profile keeps the ending and the client's does not

#### Scenario: Solo, somebody met and not asked along
- **GIVEN** exactly one player offline who met Papo, brought Dayana and lands with her alive
- **WHEN** the ending is picked
- **THEN** it is *Todos*, as its line says: "Encuentra gente por los cayos y llega con to' los que se montaron contigo, sin perder a nadie."

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the ways off crossed by for the first time (the raft is never one) and the journey's cays reached for the first time, each variant apart (never on an install's first run), both with how many of how many the player has now, and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills whose carried level this run raised, and the level, but for one that was 0 and is 0 (ui-shell, "News on the summary's buttons"); the closest thing to win has a plate of its own ("The closest thing to win"). After the Recuerdos page closes, the points SHALL be the ones left. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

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
- **THEN** the summary reads "Puntos de experiencia: te quedan 3."

#### Scenario: Solo, a new way off
- **GIVEN** exactly one player offline who had only left by raft and now rode the turtle
- **WHEN** the summary shows
- **THEN** "Lo que ganaste" reads "Otra manera de salir: la Vieja." and "Van 2 de 15."
