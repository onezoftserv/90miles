## ADDED Requirements

### Requirement: The lightning's harm
A bolt that strikes a player (weather-daynight "Stay low") SHALL take the hazard's damage from them at once (20 health), decided by the host, with the cause `lightning` ("el rayo"). A player struck while in a last stand dies of it. A death from it has its own death lines and its own label on the notice row and the summary. With exactly 1 player, offline, the lone player is struck by the same rule.

#### Scenario: Solo struck
- **GIVEN** one offline player with 100 health standing where a bolt falls
- **WHEN** it falls
- **THEN** they have 80 health and the cause of the loss is `lightning`

#### Scenario: Killed by the bolt
- **GIVEN** one offline player with 15 health standing where a bolt falls
- **WHEN** it falls and their last stand ends
- **THEN** they are dead and the cause is `lightning`, labelled "el rayo"

#### Scenario: Lines of its own
- **WHEN** the death one-liners are read
- **THEN** the cause `lightning` has at least two lines of its own, in Spanish and English
