## MODIFIED Requirements

### Requirement: Companions in the ending
At the run's end every peer SHALL know each companion met as arrived, died, left behind, or still with a party that never landed. A companion who reached land counts as a survivor beside the living players. *Todos* SHALL play when there are two or more survivors, at least one companion was met, none was lost and no player died or left. *Solo* still comes first for one survivor. The summary SHALL count arrived companions as saved and every other met companion as lost, but for one who asked to stay and did ("A companion who stayed"). A slot line in an ending scene SHALL become the lines of each companion whose ending role fills that slot in that ending for its fate, and nothing when none does: Papo arrived is last off the boat in *Todos*, and Papo lost puts his flask on the empty chair in *Los que llegamos*. A role that names conditions SHALL fill only while they hold against the run's flags. An NPC that never joined the party SHALL fill a role only when the role is for any end state and names conditions that hold (Caridad's lamp). In a slot whoever never joined SHALL speak before the companions, each group in id order, so that nobody who only waved comes after El Chino's last word.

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

#### Scenario: Solo, the last word
- **GIVEN** one offline player who helped the other balseros and lands with El Chino
- **WHEN** *Todos* plays
- **THEN** the balseros' line comes among the credits before El Chino's, and his "Fin de la transmisión." is the last
