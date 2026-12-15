# Spec Delta

## MODIFIED Requirements

### Requirement: Ending selection
When a run ends on land or by `devuelto`, the game SHALL select an ending from flags in priority order: `devuelto` (whole party captured on the final crossing) → `el_nino` (a companion whose NPC names El Niño as its arrival ending, Yunior, arrived) → `solo` (exactly one survivor, any party size) → `todos` (at least one companion met; all met companions and NPC allies alive; no player dead or gone) → `los_que_llegamos` (any other outcome). Survivors are the players and companions who reach land. A player who died or left the party is a loss. Each ending has a handwritten scene with slots filled by who is present, by the vessel the party landed in, and by whether anyone was lost.

#### Scenario: Todos
- GIVEN Ramón came along, Caridad's lamp was lit, Dayana and Papo are alive, Yunior was never met
- WHEN the party reaches land
- THEN the `todos` ending plays with Ramón, Dayana and Papo on the beach and Caridad in the credits

#### Scenario: Lone balsero
- GIVEN a 1-player run in which no companion was met
- WHEN the player reaches land
- THEN there is 1 survivor and the `solo` ending plays

#### Scenario: Solo player brings a companion
- GIVEN a 1-player run in which Dayana was met and is alive
- WHEN the player and Dayana reach land
- THEN there are 2 survivors and the `todos` ending plays with Dayana on the beach

#### Scenario: Solo player loses a companion
- GIVEN a 1-player run in which Dayana and Papo were met and Papo died
- WHEN the player and Dayana reach land
- THEN there are 2 survivors and the `los_que_llegamos` ending plays

#### Scenario: Last survivor of a party
- GIVEN a 4-player run in which 3 players died and no companion is with the last player
- WHEN that player reaches land
- THEN there is 1 survivor and the `solo` ending plays

#### Scenario: Drowned teammates are not "Todos"
- GIVEN a 4-player run in which 3 players drowned and Papo arrived with the last player
- WHEN they reach land
- THEN there are 2 survivors and the `los_que_llegamos` ending plays, with the empty chair

#### Scenario: The kid comes first
- **GIVEN** a 1-player run that lands with Yunior and Papo, after Dayana died
- **WHEN** the ending is picked
- **THEN** it is `el_nino`, not `todos` or `los_que_llegamos`

### Requirement: The ending scene
A run that lands or ends as `devuelto` SHALL get its ending by the design's order (devuelto, el niño, solo for one survivor, todos, los que llegamos). Its handwritten scene, an ENDING dialogue file whose first line is the title, SHALL open the landing card before the libreta. For `devuelto` the scene SHALL be the whole card, under the heading "Devuelto". A player dead at a landing SHALL see no card. A scene line that names conditions SHALL show only when they hold against the run's flags at its end (a flag set, a quest done, all of, any of, each one negated or not); a line with none always shows.

#### Scenario: A lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the card opens on "Solo." before the libreta is read back

#### Scenario: A line that waits for a flag
- **GIVEN** a scene line that shows only while `almendron_a_bordo` is set
- **WHEN** one offline player lands after crossing in the almendrón, and another lands having never used it
- **THEN** the first card shows the line and the second does not

### Requirement: Epilogue lines
Each ending card SHALL carry flag-gated one-liners as data without changing Ending selection: the galleguito line (`galleguito_a_bordo`, all five endings, the *Devuelto* variant for a returned party), the piling line (every landing ending, no condition), the almendrón line (`almendron_a_bordo`; in *Devuelto* only while the car was not sunk) and, in *Devuelto* only, the sunk-car line (`almendron_hundido`). They SHALL come before the pages a companion owns at a scene's end: Yusnavy's inning, El Chino's credits and Marisol's baby in *Todos*, Tania's last wall, and Yunior's own last words in *El Niño*; in *Devuelto* before the last line. Every scene SHALL have a `credits` slot after its epilogue lines and before those pages.

#### Scenario: Solo landing with the gull
- GIVEN a 1-player run that lands with `galleguito_a_bordo` set and no almendrón flag
- WHEN `solo` plays
- THEN its card shows the galleguito line and the piling line, and no almendrón line

#### Scenario: Solo returned after sinking the car
- GIVEN a 1-player run whose earlier capture sank the car (`almendron_a_bordo` and `almendron_hundido` set) and that ends in `devuelto`
- WHEN the card shows
- THEN it shows the galleguito Devuelto line (if `galleguito_a_bordo` is set) and the sunk-car line, and no piling line

#### Scenario: El Chino keeps the last word
- **GIVEN** one offline player who lands with El Chino, with `galleguito_a_bordo` set
- **WHEN** *Todos* plays
- **THEN** the piling and galleguito lines come before his narration, and his "Fin de la transmisión" is still the last page

#### Scenario: Yusnavy's inning still ends the game
- **GIVEN** one offline player who lands with Yusnavy and nobody to narrate the credits
- **WHEN** *Todos* plays
- **THEN** the piling line comes before his two lines, and "Fin del noveno, compadre. Ganamos. Ganamos por una." is the last page

### Requirement: Companions in the ending
At the run's end every peer SHALL know each companion met as arrived, died, left behind, or still with a party that never landed. A companion who reached land counts as a survivor beside the living players. *Todos* SHALL play when there are two or more survivors, at least one companion was met, none was lost and no player died or left. *Solo* still comes first for one survivor. The summary SHALL count arrived companions as saved and every other met companion as lost. A slot line in an ending scene SHALL become the lines of each companion whose ending role fills that slot in that ending for its fate, and nothing when none does: Papo arrived is last off the boat in *Todos*, and Papo lost puts his flask on the empty chair in *Los que llegamos*. A role that names conditions SHALL fill only while they hold against the run's flags. An NPC that never joined the party SHALL fill a role only when the role is for any end state and names conditions that hold (Caridad's lamp); NPCs fill a slot in id order.

#### Scenario: A lone balsero brings Papo ashore
- **GIVEN** one offline player who lands with Papo
- **WHEN** the ending is picked
- **THEN** it is *Todos*, with Papo's line on the beach, and the summary counts one companion saved

#### Scenario: Papo died
- **GIVEN** two players who land after Papo died of thirst
- **WHEN** the ending is picked
- **THEN** it is *Los que llegamos*, and after "Sobra una silla" comes his flask on the empty chair

#### Scenario: Alone after losing him
- **GIVEN** one offline player who lands after Papo died
- **WHEN** the ending is picked
- **THEN** it is *Solo*, and the summary counts one companion lost

#### Scenario: Someone never met, remembered by a flag
- **GIVEN** an NPC who never joined, with a role in the `credits` slot of every ending for any end state that needs the run flag `caridad_lamp`
- **WHEN** one offline player lands with the flag set, and another lands without it
- **THEN** the first card carries the NPC's credit line and the second does not

#### Scenario: A met companion with no role for its fate
- **GIVEN** one offline player who lands with Papo and an NPC role for any end state with no conditions
- **WHEN** the ending is picked
- **THEN** the NPC who never joined adds nothing, and Papo's own line still shows

## ADDED Requirements

### Requirement: El Niño
*El Niño* SHALL be a landing ending with its own handwritten scene in Yunior's voice, read back before the libreta like the other landings, under the landing heading. It SHALL be picked when a companion whose NPC names El Niño as its arrival ending arrives with the party, whoever else lived or died, unless the run ended `devuelto`. An NPC that names no arrival ending changes no pick. With exactly 1 player it plays the same as with four.

#### Scenario: A lone balsero brings the kid ashore
- **GIVEN** one offline player who lands with a companion whose NPC names El Niño as its arrival ending
- **WHEN** the summary shows
- **THEN** the card opens on "El Niño." before the libreta, and the summary counts one companion saved

#### Scenario: The kid did not make it
- **GIVEN** one offline player who lands after that companion died
- **WHEN** the ending is picked
- **THEN** it is *Solo*, not *El Niño*

#### Scenario: Caught with the kid
- **GIVEN** a party with that companion aboard, rammed on the final crossing
- **WHEN** the ending is picked
- **THEN** it is *Devuelto*
