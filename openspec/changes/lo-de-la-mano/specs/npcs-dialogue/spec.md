## ADDED Requirements

### Requirement: Met again after a dropped connection
A peer SHALL count an NPC as met from any talk it hears, not only the first, so a player who takes their body back on a new connection gets the trade window, and the prompts that say an item will be handed over, after one more talk.

#### Scenario: Back at Ramón's
- **GIVEN** a client who met Ramón, dropped and took their body back
- **WHEN** they talk to him to the end
- **THEN** the trade window opens
