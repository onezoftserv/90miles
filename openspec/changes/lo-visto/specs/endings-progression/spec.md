## ADDED Requirements

### Requirement: What has been seen
The profile SHALL count the cays a player's party stood on by variant, the opening island included, and the ways off they crossed alive by. What there is to see SHALL come from the journey, its chains, its islands and the routes; routes with one name are one way off. A cay counted only by family, by a version before this, SHALL read as its standard. A cay not seen SHALL say at which miles it may stand, and that it is chosen at a fork when each of its places is one, or that a cay the player knows has another face. A way off not used SHALL name a cay the player knows that offers it, or else the mile of the first that does, or its own words from its data. The secret cay SHALL be on no list, in no total and never named. A guest SHALL count the host's island only. The same with exactly 1 player, offline.

#### Scenario: Solo, the lighthouse's other face
- **GIVEN** exactly one player offline who has been at the lighthouse and never at the dark one
- **WHEN** they read the dark lighthouse's row
- **THEN** it says "Donde viste el cayo del faro hay veces que encuentras otra cosa.", and no name

#### Scenario: Solo, a way off a known cay
- **GIVEN** the same player, who left the lighthouse by raft
- **WHEN** they read the rowboat's row
- **THEN** it says "En el cayo del faro hay otra manera de salir."

#### Scenario: A profile from before
- **GIVEN** a profile that counted three visits to the lighthouse by family alone
- **WHEN** the page opens
- **THEN** *El cayo del faro* reads "Pasaste por ahí 3 veces." and the dark one is not seen

#### Scenario: A guest on the twin bars
- **GIVEN** a host whose run opens on the twin bars and a guest who joins it
- **WHEN** both are in the run
- **THEN** each has counted the twin bars once, and the guest has not counted the crescent it built while waiting

#### Scenario: The secret cay
- **WHEN** a run ends on the secret cay
- **THEN** no list, total or prize mentions it

## MODIFIED Requirements

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the ways off crossed by for the first time (the raft is never one) and the journey's cays reached for the first time, each variant apart (never on an install's first run), both with how many of how many the player has now, and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills whose carried level this run raised, the level and the closest thing to win. After the Recuerdos page closes, the points SHALL be the ones left. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

#### Scenario: Solo, a keepsake won
- **GIVEN** exactly one player offline whose run opens *Pluma de galleguito*
- **WHEN** the summary shows
- **THEN** under "Lo que ganaste" it shows the feather, "Recuerdo nuevo: Pluma de galleguito." and "Las gaviotas no te roban na'."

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

### Requirement: The closest thing to win
The run summary SHALL end "Para el próximo viaje" with one thing to try next: the closed keepsake whose count is furthest along, with that count; with none begun, a closed keepsake, an unread ending or, from island 3 on, a cay the player has stood on that has a way off they have never used, a different one each run; with nothing left, no line. Until an install's first landing it SHALL name only what the player has got far enough to try: each keepsake says from which island (its data), and what asks for a landing waits for one; with nothing in reach, the nearest. A player who has read no ending reads "un final", the others "otro final". The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the summary's last line under "Para el próximo viaje" names Nudo del pescador and "(2 de 3)"

#### Scenario: Nothing left
- **GIVEN** a profile with every keepsake open and every ending read and every way off used
- **WHEN** a run ends
- **THEN** the summary has no such line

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
