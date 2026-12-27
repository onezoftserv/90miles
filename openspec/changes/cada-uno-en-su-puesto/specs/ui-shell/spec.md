## ADDED Requirements

### Requirement: Waiting out the hurricane is no daydream
The time that a teammate does nothing at all ("Teammate state word", "En la luna") SHALL NOT run while they are under a roof or in a dry pit and the island's hurricane blows, since the goal tells them to stay there. It SHALL run out in the hurricane, and under the roof before it starts. With exactly 1 player there are no rows, and the run is the same.

#### Scenario: Two friends wait out the hurricane
- **GIVEN** a host and a client under the family's roof while the hurricane blows
- **WHEN** neither touches a key for the four minutes that it lasts
- **THEN** neither row reads "En la luna"

#### Scenario: Solo, the same storm
- **GIVEN** one offline player under the family's roof
- **WHEN** the hurricane blows
- **THEN** there is no row and no state word anywhere
