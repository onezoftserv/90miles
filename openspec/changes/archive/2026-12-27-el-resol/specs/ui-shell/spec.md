## ADDED Requirements

### Requirement: The sun's word under a grey sky
While the norte's level covers the sky (`cloud_from_level` in its tuning), the word beside Sed and beside Calor SHALL be "resol" / "glare" wherever it would name the sun: the heat goes on coming through those clouds. A roof ends the word as it ends the sun's. What the meters do SHALL not change. A line about a sunstroke SHALL name the heat and not the sun. Each peer works it out from the sky it knows; with exactly 1 player, offline, the same.

#### Scenario: Solo, noon under the clouds
- **GIVEN** one offline player on open sand at noon, on an island whose norte is at the grey sky's level
- **WHEN** Sed falls at the sun's pace and Calor rises
- **THEN** both rows say "resol", and under a roof neither does

#### Scenario: Solo, a choppy sea and the sun out
- **GIVEN** the same player with the norte at its first level, which brings no clouds
- **WHEN** Calor rises
- **THEN** its row says "al sol"
