## MODIFIED Requirements

### Requirement: The closest thing to win
The run summary SHALL show one thing to try next on a plate of its own between its list and its buttons (on a phone, beside the buttons at its foot), whole and in view whatever the list holds and wherever it is scrolled: the closed keepsake whose count is furthest along, with that count, where a keepsake or an ending that is somebody's counts as half way for three runs, from the one in which the player first met that person; with none begun, whatever is in turn among the closed keepsakes, the unread endings and, from island 3 on, a cay the player has stood on that has a way off they have never used. The turn is kept in the profile and moves by one each run, once all that the run won is known and once however many windows or summaries of this install close that run, so none is skipped when another is won, and it waits while something begun is named; a thing a run named and then won before it closed for good gives its turn to the next, so winning it is never why the next run names again what this one ended on. A way off that does not stand on that cay in every run SHALL be said to be there sometimes. Where it takes no more than two rows (three on a phone's summary), the plate, there and on the title, SHALL say more: after a keepsake's hint what the keepsake does, and of a way off its own hint ("What has been seen") in place of "y no la has probao". The hint of a keepsake or of an ending that names a cay SHALL give its mile. What asks for a loss or comes by itself (the endings *Devuelto* and *Los que llegamos*, and once the player has landed the *Medalla de la Caridad* and the galleguito's feather) SHALL be named only when nothing else is left. With nothing left, no plate. Until an install's first landing it SHALL name only what the player has got far enough to try: each keepsake says from which island (its data), and what asks for a landing waits for one; with nothing in reach, the nearest. A player who has read no ending reads "un final", the others "otro final". The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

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

#### Scenario: Solo, a way off that comes and goes
- **GIVEN** the same player, who has used every way off that always stands
- **WHEN** a run ends
- **THEN** the line says "en el cayo del arrecife hay veces que aparece otra manera de salir", or the same of another cay they know

#### Scenario: A guest paid twice for one run
- **GIVEN** a guest whose run was counted when its host saved it, with the summary naming the feather, and who won it by landing another evening
- **WHEN** that run ends and the next one after it does
- **THEN** the two summaries name two different things

## ADDED Requirements

### Requirement: The words between two runs hold
What the summary and the lobby say of the next run SHALL be so. When a run leaves the Experiencia level where it was (a run given up or cut short, a landing that stays with the family, the last level), the line on it SHALL say that the next one comes just as easy, and never easier; beside how a run moves the level, the Recuerdos page SHALL say that one left halfway does not. A guest whose run waits for its host SHALL read that they start on the shore, on the host-lost screen and on the summary, and that what was done or found on that island does not come back, on the first at least. One whose player had died SHALL read in place of both that they go in only to watch, under the heading of a run that goes on and not "Fin del viaje", and, if they have not come back yet in that run and there is another island ahead ("A dead friend comes back once"), that they come back on the next one. On its way home from such a summary, for a player who was alive or comes back on the next island, the title SHALL have the focus on "Unirse", with whose run waits beside it. One missing friend is named in the singular.

#### Scenario: Solo, a run given up at level 1
- **GIVEN** exactly 1 player, offline, whose level is 1
- **WHEN** they give up a run on the second island
- **THEN** the summary says "Ayuda del mar: 1." and "La próxima viene igual de suave", with its numbers

#### Scenario: Solo, the first loss
- **GIVEN** exactly 1 player, offline, whose level is 0
- **WHEN** they die
- **THEN** the summary says "La próxima viene más suave"

#### Scenario: The friend's evening ends
- **GIVEN** a host and a guest alive on the second island
- **WHEN** the host picks "Guardar y salir" and the guest goes home
- **THEN** the guest reads both times that they start on the shore, and the title has "Unirse" under their hand and beside it whose run it is and on which island

#### Scenario: A friend who had died
- **GIVEN** a host alive and a guest whose player died on the second island and has not come back yet in this run
- **WHEN** the host picks "Guardar y salir" and the guest goes home
- **THEN** the window and the summary say that they go in to watch and come back to life on the next island, neither says that they start on the shore, and the summary is headed "Hasta aquí por hoy"

### Requirement: What is told between runs does not wear out
The sentence after the count of cays seen SHALL change with the count: from the second third of the way on, no two of three counts in a row have the same. Coconuts, which every run has, SHALL have more than one nickname within reach of a short run. In English, the line that offers a name for the raft SHALL say what the name means.

#### Scenario: Solo, one new cay a run
- **GIVEN** exactly 1 player, offline, who has seen 12 of 18 cays
- **WHEN** their next three runs each show them one more
- **THEN** the three summaries say three different things after the count

#### Scenario: Solo, coconuts twice
- **GIVEN** exactly 1 player, offline, called "Susto del Coco" last run for six coconuts
- **WHEN** this run brought down ten and nothing else stands out
- **THEN** they have another nickname
