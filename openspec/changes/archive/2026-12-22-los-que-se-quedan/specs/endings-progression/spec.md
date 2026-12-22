## ADDED Requirements

### Requirement: Los que se quedan
A run whose party stays with the family (island-generation "The chair on the family's porch") SHALL end there, though its island names a next one, with an ending of its own: "Los que se quedan." It is no landing and no loss. The run SHALL be counted, bank its islands' points and open what any run opens, but it SHALL move no Experiencia level, count no landing and carry skills at a lost run's share. The summary's heading SHALL read "Se quedaron" for a living player, and the runs log SHALL say "se quedaron en el cayo". Every living companion of the run SHALL count as arrived, each with one line at the family's table; someone lost, player or companion, SHALL leave one plate that stays full. The scene SHALL play on the card, over a picture of the house at dusk with Rosita on her porch, the living in their own looks, one empty chair for each loss and Florida's lights across the water. The other endings' epilogue lines (the gull, the piling, the car) SHALL not show: they belong to a last crossing nobody made. Solo: one player's stay is the whole ending.

#### Scenario: Solo, the lone player stays
- **GIVEN** one offline player at Experiencia level 3 on the storm key, after the hurricane and a day in the bed
- **WHEN** they hold interact on the chair to the end
- **THEN** the summary reads "Se quedaron", the card opens on "Los que se quedan.", the profile stays at level 3 with one more run and no more landings

#### Scenario: A companion at the table
- **GIVEN** a run that stays with Dayana alive and Papo dead
- **WHEN** the scene plays
- **THEN** Dayana's line at the table shows, and so does the plate that stays full, and Papo has no line

### Requirement: The hosts in an ending's picture
An ending's picture MAY name hosts, NPCs whose place it is, and SHALL draw each in their NPC look on a spot of their own, whoever the party is. They are not survivors and count for nothing. *Los que se quedan* names Rosita.

#### Scenario: Solo, Rosita on her porch
- **GIVEN** a run of one player that ended with them staying
- **WHEN** the picture is drawn
- **THEN** it shows one player and Rosita, and no empty chair

## MODIFIED Requirements

### Requirement: Ending selection
When a run ends on land, by `devuelto` or by the party staying with the family on the storm key, the game SHALL select an ending from flags in priority order: `devuelto` (whole party captured on the final crossing) → `se_quedaron` (the whole living party chose to stay, "Los que se quedan") → `el_nino` (a companion whose NPC names El Niño as its arrival ending, Yunior, arrived) → `solo` (exactly one survivor, any party size) → `todos` (at least one companion met; all met companions and NPC allies alive; no player dead or gone) → `los_que_llegamos` (any other outcome). Survivors are the players and companions who reach land. A player who died or left the party is a loss. Each ending has a handwritten scene with slots filled by who is present, by the vessel the party landed in, and by whether anyone was lost.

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

#### Scenario: Staying comes before the kid
- **GIVEN** a 1-player run with Yunior along whose player sits in the family's chair
- **WHEN** the ending is picked
- **THEN** it is `se_quedaron`, not `el_nino`
