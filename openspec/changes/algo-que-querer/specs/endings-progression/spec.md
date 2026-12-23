## MODIFIED Requirements

### Requirement: The closest thing to win
The run summary SHALL show one thing to try next on a plate of its own between its list and its buttons (on a phone, beside the buttons at its foot), whole and in view whatever the list holds and wherever it is scrolled: the closed keepsake whose count is furthest along, with that count, where a keepsake or an ending that is somebody's counts as half way for three runs, from the one in which the player first met that person; with none begun, whatever is in turn among the closed keepsakes, the unread endings and, from island 3 on, a cay the player has stood on that has a way off they have never used. The turn is kept in the profile and moves by one each run, once all that the run won is known and once however many windows or summaries of this install close that run, so none is skipped when another is won, and it waits while something begun is named. A way off that does not stand on that cay in every run SHALL be said to be there sometimes. What asks for a loss or comes by itself (the endings *Devuelto* and *Los que llegamos*, and once the player has landed the *Medalla de la Caridad* and the galleguito's feather) SHALL be named only when nothing else is left. With nothing left, no plate. Until an install's first landing it SHALL name only what the player has got far enough to try: each keepsake says from which island (its data), and what asks for a landing waits for one; with nothing in reach, the nearest. A player who has read no ending reads "un final", the others "otro final". The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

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
- **THEN** the line names *Pelota firmada* and says who Yusnavy is and on which cay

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
- **THEN** the line is "Pa' la próxima: en el banco de arena hay otra manera de salir, y no la has probao.", or the same of another cay they know

#### Scenario: Solo, a way off that comes and goes
- **GIVEN** the same player, who has used every way off that always stands
- **WHEN** a run ends
- **THEN** the line says "en el cayo del arrecife hay veces que aparece otra manera de salir", or the same of another cay they know

### Requirement: What the next run sets out with
"Para el próximo viaje" on the run summary SHALL open with the oficio the next run plays ("Sales de Pescador.", a lone player only, whose "Otra vez" passes no lobby) and the chosen keepsakes ("En tu bulto: Foto de la familia."), and SHALL follow what the player changes from the summary. Once the install has landed, a player whose oficio has never landed SHALL read that ("Ese todavía no ha visto la Yuma."), and one whose oficio has landed SHALL read a line of its own about another oficio that has not, a different one each run and handwritten for each (what it can do that no other can); "Tu oficio" then opens on that one and picks nothing. In a party, whose lobby asks for the oficio again, nobody reads the first of the two, and the second goes by the oficio each player has just played. Before a first landing, and with every oficio landed, there is no such line. The first landing of an install with each oficio SHALL be a prize that says how many oficios have not landed yet ("Primera llegada de Pescador."). A party's landing counts for whoever of it died on the way too, and their prize says "Primer viaje de Pescador que llega." The same with exactly 1 player, offline.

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

#### Scenario: Solo, every oficio landed
- **GIVEN** exactly one player offline who has landed with all seven
- **WHEN** the summary shows
- **THEN** no line names another oficio
