## MODIFIED Requirements

### Requirement: The patrol motor follows the boat in sight
While a patrol boat is in sight (on its lap, alerting, searching or chasing), the `patrol_motor` loop's level SHALL follow the boat's distance from the player's view: loudest within the bank's near distance, fading to its far level at the far distance. In the first `motor_settles_s` of a lap it SHALL be no lower than what goes from the warning's end down to its beginning, steadily in dB, so that the swell of a warning is never cut at its loudest. A boat that is away or docked SHALL be silent. With several boats, the loudest sets the level. On a crossing none of them does.

#### Scenario: The boat leaves
- **GIVEN** a solo run with a patrol boat whose lap ends
- **WHEN** the boat goes away
- **THEN** the `patrol_motor` loop fades to silence

#### Scenario: Solo, a lap that begins far off
- **GIVEN** one offline player, 80 tiles from where a patrol boat begins its lap
- **WHEN** its horizon warning ends, and then 3 s and then `motor_settles_s` of the lap have passed
- **THEN** the motor is at its loudest, then half way down in dB, and then silent

#### Scenario: Solo, a lap that begins near by
- **GIVEN** one offline player within the bank's near distance of the boat
- **WHEN** its lap begins
- **THEN** the motor stays at its loudest
