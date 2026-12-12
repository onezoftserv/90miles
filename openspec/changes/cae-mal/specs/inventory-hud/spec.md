# Spec Delta

## ADDED Requirements

### Requirement: Poison and burn rows
The meters panel SHALL show a row "Envenenao" while its player is poisoned and a row "Quemao" while they are burnt, under the other status rows, each with a full bar, and drop it when the status ends. Every peer shows them from the synced status flags. A lone player's panel the same.

#### Scenario: Solo poisoned
- **GIVEN** a solo player's meters panel
- **WHEN** they are poisoned, then cured
- **THEN** "Envenenao" shows, then goes

### Requirement: The card says a status's risk
A use whose effect poisons, burns or cuts SHALL say it on its card's use line: the status's word ("veneno"), or "A veces veneno" when it is a chance. What picking an item up does reads once on its warning row ("Ojo al cogerlo: quemadura").

#### Scenario: Raw fish
- **GIVEN** a raw fish's card
- **WHEN** it shows
- **THEN** its use line says "A veces veneno"
