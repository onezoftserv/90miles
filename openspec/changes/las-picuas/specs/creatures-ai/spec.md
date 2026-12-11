## ADDED Requirements

### Requirement: Pack swarm
A pack-swarm creature SHALL spawn with its school, dart at and bite a player in the water within its sight who carries a SHINY item, prefer a SHINY item lying in the water as a decoy, turn on whoever strikes it, and scatter for good once its data's number of its kind have died on the island.

#### Scenario: Something shiny
- **WHEN** a player wades within 5 tiles of a barracuda school carrying a mirror
- **THEN** the fish dart in and bite, backing off between bites

#### Scenario: Nothing shiny, or on the sand
- **WHEN** the player carries nothing shiny, or stands on the sand
- **THEN** the school keeps milling

#### Scenario: A decoy
- **WHEN** a coin lies in the water within the school's sight
- **THEN** the school mills round it and bites nobody

#### Scenario: The school breaks
- **WHEN** three barracudas have died on the island
- **THEN** the rest scatter and bite no more

#### Scenario: Solo
- **WHEN** one player offline lands on reef island 3 of run seed 1
- **THEN** a school mills together in its water
