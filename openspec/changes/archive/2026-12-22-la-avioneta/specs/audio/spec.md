## ADDED Requirements

### Requirement: The patrol plane's engine
While the plane flies, each peer SHALL play its engine loop on the effects bus at a level set by the distance from its own player to the point under the plane (data), heard from its side, and silent once it has gone.

#### Scenario: Solo, it grows
- **GIVEN** one offline player as the plane comes in
- **WHEN** it goes from its start to overhead
- **THEN** the engine's level rises from nearly nothing to full
