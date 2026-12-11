## ADDED Requirements

### Requirement: The prompt steps aside while the player works
While the local player holds a timed interaction on a target that is not a player, or builds at a site whose inputs are all in, the interact prompt SHALL show only its first line and, when there is one, its progress bar line, and SHALL sit with its top edge 14 px under its target instead of over it, inside the prompt's usual bounds. On release it returns over the target with all its lines.

#### Scenario: One player climbs a palm
- **GIVEN** one player offline at a palm, the prompt over the palm
- **WHEN** they hold interact
- **THEN** the prompt is one line and lies under the palm's position
- **AND** when they let go it is over the palm again

#### Scenario: Over a player
- **GIVEN** a downed teammate being revived
- **WHEN** the reviver holds interact
- **THEN** the prompt stays above the teammate's head
