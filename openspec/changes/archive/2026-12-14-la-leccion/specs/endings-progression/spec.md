## MODIFIED Requirements

### Requirement: Practice in a run
Each player SHALL have a level in Pesca, Construcción, Medicina and Navegación that grows with use during one run. Levels follow an XP table in `practica_tuning.tres` (10, 30, 60, 100, 150 XP for levels 1 to 5). A skill of the player's background SHALL start at level 1 and stop at 5; any other SHALL start at 0 and stop at 3, unless a lesson made it one of the player's own for the rest of the run ("A skill taught by a lesson"), and XP SHALL NOT pass the cap's XP. Nothing is kept between runs. Solo: the same for one offline player.

#### Scenario: A Mecánico and his cap
- **GIVEN** a player whose background is Mecánico at the start of a run
- **WHEN** their levels are read, and again after far more building and fishing practice than the table holds
- **THEN** Construcción is 1 and Pesca 0 at the start, and Construcción 5 and Pesca 3 at the end

#### Scenario: No background
- **GIVEN** a body with no background set
- **WHEN** its levels are read
- **THEN** all four are 0 and each stops at 3

## ADDED Requirements

### Requirement: A skill taught by a lesson
A lesson (Caridad's, through the ADD_SKILL_LEVEL effect) SHALL raise a player's skill by a number of levels at once, on the host: the XP becomes the table's XP for the new level, never less than the player had and never past the cap. A lesson that makes the skill the player's own SHALL do so first, so the skill stops at 5 from then on, for the rest of the run, as a background's own; a background's own skill stays own. The player reads one level line on their notice row for the level reached ("Le vas cogiendo la vuelta: Navegación 3"), the run menu row shows the new level, and every peer holds it through the practice state it already receives (a joiner with no line). Practice afterwards adds XP as before. A lesson that changes nothing shows no line. Solo: the same for one offline player.

#### Scenario: Solo, the lesson's two levels
- **GIVEN** one offline player who is not a Maestro, with Navegación 1 (14 XP)
- **WHEN** a lesson raises Navegación two levels and makes it their own
- **THEN** they have 60 XP and Navegación 3, the notice row reads "Le vas cogiendo la vuelta: Navegación 3", and more crossings can take it to 5

#### Scenario: A Maestro's own skill
- **GIVEN** a Maestro with Navegación 4
- **WHEN** a lesson raises Navegación two levels
- **THEN** their Navegación is 5, the line reads "Ya eres un bárbaro: Navegación 5", and their XP is 150

#### Scenario: A client hears it
- **GIVEN** a host and a client, the client's player taught Navegación two levels from 0, made their own
- **WHEN** the client reads its copy of its own player
- **THEN** it holds Navegación 2 with a cap of 5, and its notice row shows the level line
