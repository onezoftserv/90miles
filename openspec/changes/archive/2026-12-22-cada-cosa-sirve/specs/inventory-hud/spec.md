# inventory-hud delta

## ADDED Requirements

### Requirement: A keepsake's card says its effect
The item card of a keepsake that has no description SHALL show the keepsake's effect in the player's language, in the place of the description. Solo the same.

#### Scenario: Solo, a keepsake on the card
- **GIVEN** one offline player with a keepsake in the selected slot
- **WHEN** they hold the card button
- **THEN** the card reads the keepsake's effect
