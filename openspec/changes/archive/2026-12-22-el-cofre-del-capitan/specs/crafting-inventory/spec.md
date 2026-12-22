## ADDED Requirements

### Requirement: The solar charger in the sun
The solar charger SHALL have one use, *Cargar*: 10 seconds, by day (08:00 to 18:00) under a clear sky, which gives +6 morale to every living player within 5 tiles, the user included, once a day each. It is never spent and makes no noise. At any other hour or under any other sky the use SHALL be refused with a line that says it wants the sun. One player offline: the same.

#### Scenario: Solo, a clear morning
- **GIVEN** one offline player with the charger at 50 morale, by day under a clear sky
- **WHEN** they use it twice
- **THEN** their morale is 56 and the charger is still in the bag

#### Scenario: No sun
- **GIVEN** the same player at night, or by day under a squall
- **WHEN** they try to use it
- **THEN** nothing happens and the line says it charges by day under a clear sky
