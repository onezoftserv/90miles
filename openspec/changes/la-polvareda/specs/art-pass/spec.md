## ADDED Requirements

### Requirement: A running body kicks up dust
A player's drawn body SHALL leave small sand puffs at its heels while its pose is RUN and it moves: two as it sets off, then one every 0.22 s, each rising and fading within 0.4 s where it was kicked up. Any other pose SHALL kick up none. None of it changes the simulation.

#### Scenario: Solo sprint
- **WHEN** one player offline runs along the beach
- **THEN** puffs trail behind the heels, and none remain 0.4 s after the body stops

#### Scenario: A careful walk
- **WHEN** the player walks or crouches
- **THEN** no dust is drawn
