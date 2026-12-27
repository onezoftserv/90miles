## MODIFIED Requirements

### Requirement: Toldo at sea
A raft with a toldo SHALL count its deck as shade for every rider aboard: their thirst takes no sun factor and their heat falls as it does in shade (survival-meters "Thirst" and "Heat"). A rider in the water follows the swimming rules. With exactly 1 player the same holds.

#### Scenario: Solo midday crossing under the toldo
- **GIVEN** a 1-player run whose raft has a toldo, launched at 11:00 in calm weather with the player at thirst 80 and heat 0, aboard the whole 75 s crossing
- **WHEN** the crossing ends
- **THEN** the player's heat is 0 and their thirst is 71

#### Scenario: The same crossing without the toldo
- **GIVEN** the same run and crossing with a raft that has no toldo
- **WHEN** the crossing ends
- **THEN** the player's thirst is 62 and their heat reached 100, bringing sunstroke, before the end
