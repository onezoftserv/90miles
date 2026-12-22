## ADDED Requirements

### Requirement: The waterspout's harm
A swimmer cut where a waterspout comes down in a crossing SHALL lose the same health as on a rock, and the loss SHALL name the fixed cause `waterspout`, labelled "la tromba" (English "the waterspout"), with death lines of its own. It works the same with exactly 1 player, offline.

#### Scenario: A lone swimmer under it
- **GIVEN** a 1-player swim crossing with the swimmer at 10 health in the line of a waterspout
- **WHEN** it passes over them
- **THEN** the swimmer is dead, the cause is `waterspout` and its label is "la tromba"
