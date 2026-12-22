## ADDED Requirements

### Requirement: The needlefish's decoy
When the needlefish begins its leap and a rider aboard or tied holds a lit light more than 1.5 tiles from the stove's fire, the leap SHALL go at that light and hit nobody; with several, the farthest from the fire. Solo: the lone rider may hold it.

#### Scenario: Solo, a torch held away
- **GIVEN** one offline player at night on a raft whose stove burns
- **WHEN** a leap begins while they hold a lit torch 2 tiles from the stove
- **THEN** it leaps at the torch and they lose no health

#### Scenario: A torch beside the fire
- **WHEN** the torch is half a tile from the stove
- **THEN** the leap goes at the fire and hits the rider beside it

### Requirement: Aloe on a sting
Sábila SHALL cure a jellyfish's sting, on its user or a teammate in reach, and SHALL be usable for the sting alone. Solo: on oneself.

#### Scenario: Solo, stung
- **GIVEN** one offline player at full health with the sting
- **WHEN** they use a sábila
- **THEN** the sting is gone
