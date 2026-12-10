# Spec Delta

## ADDED Requirements

### Requirement: Seen by your own light
In the phases a patrol's searchlight is on, with sight working, a player standing in the pool of a lit light SHALL count as lit for the spot meter, without the beam or a cone, by any of that patrol's boats in sight within the light's `seen_tiles` times the patrol's `light_sight_factor`, and by any of its soldiers ashore within `seen_tiles` times `soldier_light_sight_factor`, from any side. The meter fills and spots by its own rule, on the numbers of the nearest source. A player with a lit light in hand is never hidden. A patrol whose factor is 0 ignores lights; fog blinds the rule; by day it does not apply. A lone player is seen by the same rule.

#### Scenario: Solo carries a lamp past a boat
- **GIVEN** one offline player at night, 8 tiles from a patrol boat on its lap and outside its beam
- **WHEN** 4 s pass in the dark, then they hold a lit chismosa for 2.5 s
- **THEN** the meter stayed at 0 in the dark, and with the lamp it filled and the boat alerts

#### Scenario: Beyond the lamp's reach
- **GIVEN** the same player 12 tiles from the boat with a lit chismosa (seen from 11)
- **WHEN** 1 s passes
- **THEN** the meter does not fill

#### Scenario: Nobody hides with a lit lamp
- **GIVEN** a player in the hidden state holding a lit chismosa within the boat's light reach
- **WHEN** 0.5 s pass
- **THEN** the meter fills by 0.5 s
