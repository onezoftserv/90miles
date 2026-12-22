## ADDED Requirements

### Requirement: A choice says what it costs
A set piece's choice that takes an item from the player who picks it, or their Salud, SHALL say so in its label, in both languages, and one that takes time SHALL say how many hours. The radio contest's prompt SHALL say that the call uses up the handheld radio. Solo: the same words, read by the one player who pays.

#### Scenario: Solo at the radio contest
- **GIVEN** one offline player with a handheld radio at El Loco's radio while the station is on
- **WHEN** the prompt offers the call
- **THEN** it says the radio is used up, before they press

#### Scenario: Solo at the queue
- **GIVEN** one offline player at the queue at the well
- **WHEN** they read the choices
- **THEN** cutting in says it costs Salud, and waiting says it takes 5 hours
