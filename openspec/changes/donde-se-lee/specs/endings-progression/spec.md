## ADDED Requirements

### Requirement: A lone landing is told as one
The narrator of *Solo* SHALL speak to the one player who landed ("Pisas arena"), its epilogue lines included, and SHALL NOT say "we", in either language. The other landings keep "we" for those who are there.

#### Scenario: Solo landing
- **GIVEN** a 1-player run that lands with no companion
- **WHEN** *Solo* plays
- **THEN** its piling line begins "Pisas arena" in each of its three ways ("Pisas arena. Ahora faltan los papeles, que nadan más despacio que tú.")

#### Scenario: Landing with a companion
- **GIVEN** a 1-player run that lands with El Chino
- **WHEN** *Todos* plays
- **THEN** its piling line begins "Pisamos arena" in each of its three ways ("Pisamos arena. Ahora faltan los papeles, que nadan más despacio que nosotros.")
