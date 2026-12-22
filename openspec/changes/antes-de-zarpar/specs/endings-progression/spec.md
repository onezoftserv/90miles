## ADDED Requirements

### Requirement: What the next run sets out with
"Para el próximo viaje" on the run summary SHALL open with the oficio the next run plays ("Sales de Pescador.", a lone player only, whose "Otra vez" passes no lobby) and the chosen keepsakes ("En tu bulto: Foto de la familia."), and SHALL follow what the player changes from the summary. The first landing of an install with each oficio SHALL be a prize that says how many oficios have not landed yet. The same with exactly 1 player, offline.

#### Scenario: Solo, another oficio
- **GIVEN** exactly one player offline on the summary of a run played as a Pescador
- **WHEN** they pick Mecánico in "Tu oficio"
- **THEN** the summary reads "Sales de Mecánico." and "Otra vez", which has the focus, starts a Mecánico's run

#### Scenario: Solo, the first landing as a Pescador
- **GIVEN** exactly one player offline who had never landed, playing a Pescador, with seven oficios in the game
- **WHEN** the run lands
- **THEN** the summary has the prize "Primera llegada de Pescador." with "Te quedan 6 oficios por pasar al otro lado.", and the next landing as a Pescador has none
