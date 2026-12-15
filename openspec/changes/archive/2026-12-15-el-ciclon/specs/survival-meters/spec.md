## ADDED Requirements

### Requirement: The hurricane's harm
While the hurricane blows, the host SHALL take health from every exposed living player (player-movement "The hurricane's wind" says who is exposed) at the hurricane's harm rate (0.5 a second), with the cause `hurricane` ("el ciclón"), so a player who stays out the whole storm from full health dies of it. The harm stops the moment the player is sheltered and starts again when they leave shelter. A death from it has its own death lines, one-liners and notice. With exactly 1 player, offline, the lone player is harmed by the same rule.

#### Scenario: Solo out in the storm
- **GIVEN** one offline player on open sand with 100 health when the hurricane comes in
- **WHEN** 60 s of storm pass with them in the open
- **THEN** they have 70 health and the cause of the loss is `hurricane`

#### Scenario: In and out of the house
- **GIVEN** one offline player who spends the first 20 s of the storm in the open and the rest in the family's house
- **WHEN** the storm passes
- **THEN** they lost 10 health, all in the first 20 s
