## ADDED Requirements

### Requirement: The American capture
A whole party the American cutter takes SHALL play `beat_captura_us` instead of `la_captura`: Lieutenant Delgado gives water and food, reads the rule and hands the party to Rodríguez. Its outcome SHALL raise every player's thirst and hunger meters, set `captura_previa`, take no fire source and land the party on the island before. No plea is offered. The next capture is Rodríguez's own again.

#### Scenario: Solo, taken and fed
- **GIVEN** one offline player with thirst and hunger at 20, rammed by the American cutter
- **WHEN** the scene ends
- **THEN** both meters are at least 45 and they stand on the island before

#### Scenario: The car
- **GIVEN** a party taken with the almendrón aboard
- **WHEN** the outcome plays
- **THEN** the lieutenant says it was sunk, and `almendron_hundido` is set
