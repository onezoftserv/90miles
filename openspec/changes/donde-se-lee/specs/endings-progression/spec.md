## ADDED Requirements

### Requirement: A lone landing is told as one
The narrator of *Solo* SHALL speak to the one player who landed ("Pisas arena"), its epilogue lines included, and SHALL NOT say "we", in either language. The other landings keep "we" for those who are there.

#### Scenario: Solo landing
- **GIVEN** a 1-player run that lands with no companion
- **WHEN** *Solo* plays
- **THEN** its piling line reads "Pisas arena. Ahora empieza la otra cola: la de los papeles."

#### Scenario: Landing with a companion
- **GIVEN** a 1-player run that lands with El Chino
- **WHEN** *Todos* plays
- **THEN** its piling line reads "Pisamos arena. Ahora empieza la otra cola: la de los papeles."
