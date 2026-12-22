## ADDED Requirements

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the journey's islands reached for the first time (never on an install's first run), and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills whose carried level this run raised, the level and the closest thing to win. After the Recuerdos page closes, the points SHALL be the ones left. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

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

## MODIFIED Requirements

### Requirement: Keepsakes
Keepsakes SHALL be KeepsakeData item files. They SHALL open on this install's lifetime record in `user://perfil.cfg` at a run's end (first run finished, a shark killed, three raft crossings finished alive, getting up after going down, a coast guard capture, a landing, the storm key reached, Yusnavy ashore on a landing, a landing as a Músico), be chosen on the Recuerdos page (at most 2, opened ones only), and ride in the bag from the run's start. A keepsake that opens while fewer than 2 are chosen SHALL be chosen at once; it never takes the place of a chosen one. The run's kills SHALL count before the keepsakes open. In co-op each player brings their own: the client sends its choice and the host keeps keepsake files only, at most 2, no repeats, once a run. Every unlock SHALL be earnable by exactly one player offline.

#### Scenario: Choosing keepsakes
- GIVEN a profile with three opened keepsakes
- WHEN the player presses a third one on the Recuerdos page after choosing two
- THEN it is not chosen and the page says to put one back first

#### Scenario: First run opens the photo
- GIVEN a new profile and exactly one player offline
- WHEN the run ends
- THEN Foto de la familia is opened and the summary names it

#### Scenario: Solo keepsakes ride along
- GIVEN exactly one player offline with Foto de la familia and Medalla de la Caridad chosen
- WHEN the run starts
- THEN both are in the bag, Ánimo falls 30% slower, and the first time health reaches 0 the player stands up instead

#### Scenario: What a landing opens
- **GIVEN** exactly one player offline, a Músico, whose run lands with Yusnavy aboard alive
- **WHEN** the run ends
- **THEN** *Pelota firmada* and *Casete de son* are opened and the summary names them; the same run lost at sea opens neither

#### Scenario: The storm key opens the piece of map
- **GIVEN** a profile without *Pedazo de mapa*
- **WHEN** a run that reached the storm key ends, however it ends
- **THEN** *Pedazo de mapa* is opened

#### Scenario: Solo, a shark killed tonight
- **GIVEN** exactly one player offline without *Cuchillo del abuelo*, whose run killed a reef shark
- **WHEN** the run ends
- **THEN** *Cuchillo del abuelo* is opened that night, the summary names it, and the closest thing to win is something else

#### Scenario: Solo, one place free
- **GIVEN** exactly one player offline with one keepsake chosen, whose run opens two
- **WHEN** the run ends
- **THEN** the first of the two is chosen too and reads "Ya va en tu bulto.", the other reads "Escógelo en Recuerdos.", and the one chosen before stays

### Requirement: Cause of death on the run summary
The run summary SHALL show one row per player: the name and fate, then a Cuban one-liner (for a player who died, the one for their cause, survival-meters "Cause ids" or `removed`; for a survivor, the one for the route they left by, "Survivor one-liners"), then, for a death, one tip line on what to do next time ("What to do next time"), hidden when there is none. Each row's entry SHALL carry the cause as the field `cause`, empty for a survivor, whose row shows the route they left by. Solo shows the one row; co-op shows the reader's own player first, then the others under what the run won: living players in peer order, then removed players in removal order.

#### Scenario: A solo death by thirst
- **GIVEN** a 1-player run with run seed 0
- **WHEN** the player dies of thirst and the summary shows
- **THEN** the one row reads "Balsero: Murió (sed)", its entry's `cause` is `thirst`, its one-liner is line `death_thirst_1` and its tip line reads "Pa' que no te pase otra vez: " and the first tip of `thirst`

#### Scenario: Every player's fate in co-op
- **GIVEN** a run with run seed 0 in which Balsero died of thirst, a reef shark killed Dayana while she was downed, and Papo was removed after a disconnect
- **WHEN** Balsero's summary shows
- **THEN** the rows read "Balsero: Murió (sed)", "Dayana: Murió (Tiburón de arrecife)" and "Papo: Murió (desconexión)", in that order, with the one-liners `death_thirst_1`, `death_reef_shark_1` and `death_removed_1`

#### Scenario: A survivor
- **GIVEN** a 1-player run with run seed 0 whose player left the coast cay by raft
- **WHEN** the summary shows
- **THEN** their row reads "Balsero: Sobrevivió (se fue en: Balsa)", their `cause` is empty and their one-liner is line `arrival_raft_1`

### Requirement: The closest thing to win
The run summary SHALL end "Para el próximo viaje" with one thing to try next: the closed keepsake whose count is furthest along, with that count; with none begun, a closed keepsake or an unread ending, a different one each run; with nothing left, no line. The Recuerdos page SHALL show the count of a closed keepsake that is begun. Looks left to win are never named.

#### Scenario: Two crossings of three
- **GIVEN** exactly one player offline who has crossed twice by raft, with Nudo del pescador closed
- **WHEN** the run ends
- **THEN** the summary's last line under "Para el próximo viaje" names Nudo del pescador and "(2 de 3)"

#### Scenario: Nothing left
- **GIVEN** a profile with every keepsake open and every ending read
- **WHEN** a run ends
- **THEN** the summary has no such line

### Requirement: What to do next time
A death's row on the run summary SHALL say what the death could have been met with, after "Pa' que no te pase otra vez: ". The tip is the cause's own in `game/resources/dialogue/death_tips.tres` (kind DEATH_TIPS, one state per cause, picked by the run seed), else the creature's counter text (`hint_es`, `hint_en`). Every fixed cause except `removed` and `other`, and every creature that takes health, SHALL have one in Spanish and in English, of at most 160 characters. Players who died of the same cause hear it once, on the first of their rows shown. It is text only: it changes no run. The same with exactly 1 player offline.

#### Scenario: Solo, killed by the red crabs
- **GIVEN** a 1-player run whose player was killed by `raid_crab`
- **WHEN** the summary shows
- **THEN** the row says to stand ankle-deep in the water, get on the raft or light a fire

#### Scenario: A creature with no tip of its own
- **GIVEN** a player killed by `raya`
- **WHEN** the summary shows
- **THEN** the tip is the ray's own counter text

#### Scenario: Two players, one cause
- **GIVEN** a run in which two players died of thirst
- **WHEN** the summary shows
- **THEN** the first row has the tip and the second has none
