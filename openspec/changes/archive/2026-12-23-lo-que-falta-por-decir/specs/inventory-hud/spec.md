## ADDED Requirements

### Requirement: A long use says its seconds
The item line SHALL add the seconds of the use it offers when the use takes 4 seconds or more: "Coco · [F] Beber (6 s)". A shorter use says none.

#### Scenario: Solo, a coconut in hand
- **GIVEN** one offline player with a coconut and something to open it
- **WHEN** they hold it
- **THEN** the line says it takes 6 seconds

### Requirement: Nobody hits from the ground
While the player lies on the ground the item line SHALL NOT offer to hit with a weapon in hand.

#### Scenario: Solo, down with a machete
- **GIVEN** one offline player who falls with a machete in hand
- **WHEN** they read the line
- **THEN** it names the machete and offers no blow
