## ADDED Requirements

### Requirement: Searching the ground is shared
Creatures that look for food on the ground SHALL share one reading of it a tick, read again when a pick-up comes or goes, and SHALL choose what they would choose by looking at every thing on the ground themselves.

#### Scenario: One offline player and a night of crabs
- **GIVEN** one offline player, food and a lit fire on a beach at night
- **WHEN** the land crabs and the raid crabs look for food
- **THEN** each goes for the nearest food its rules allow, never the food in the fire's light

#### Scenario: Another crab took it first
- **GIVEN** two crabs after the same last piece of food
- **WHEN** one takes it
- **THEN** the other, asking in the same tick, no longer finds it
