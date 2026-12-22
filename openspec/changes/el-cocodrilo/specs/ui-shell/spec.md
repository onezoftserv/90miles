## ADDED Requirements

### Requirement: The prompt while a creature holds you
While a creature holds the local player, the interact prompt SHALL show over their head the interact key and how to get free ("Zafarte: dale seguido" / "Break free: keep tapping"), in place of any other prompt, and SHALL go as soon as they are free.

#### Scenario: Solo held by a crocodile
- **GIVEN** one offline player grabbed by a crocodile beside a driftwood pick-up
- **WHEN** the drag begins
- **THEN** the prompt shows the key and "Zafarte: dale seguido", not the driftwood
