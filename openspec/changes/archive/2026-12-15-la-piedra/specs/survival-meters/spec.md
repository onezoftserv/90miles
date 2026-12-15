## ADDED Requirements

### Requirement: The fall
`fall` SHALL be a cause of death ("la caída"), with its own death lines, recorded when a cliff fall's harm takes the last of a player's health. The fall's harm is data (`SurvivalTuning.cliff_fall_health`). With exactly 1 player nothing differs.

#### Scenario: A fall that kills names the cliff
- **GIVEN** a player with health 5 on a cliff cell beside deep water
- **WHEN** they walk off the cliff and nobody stands them up before their time runs out
- **THEN** they die, the cause is `fall`, and the death line is one of the fall's
