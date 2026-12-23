## MODIFIED Requirements

### Requirement: The party's run kept by its host
The host's game SHALL keep the co-op run in a file apart from the solo run's, by the rules of the solo one (core-services "Going on undoes nothing"), with each identified player's part under their player id. What the party brought SHALL be counted together: a thing handed to a teammate or laid down is not lost. When the host abandons the run or it ends, the file SHALL go as the solo one does: at once for a run that counts nothing, and else once the end is in the host's profile and the summary is left (core-services "The solo run kept in a file"). Clients keep nothing.

#### Scenario: Handed over
- **GIVEN** Papo brought 3 ropes to the island and gave Yeny one
- **WHEN** the host leaves the run for later and all three go on with it
- **THEN** Papo has 3 ropes and Yeny none

#### Scenario: One player hosting
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Guardar y salir" and later go on with the run
- **THEN** they stand on the same island's shore and the solo run's file was never touched

#### Scenario: Everybody dies
- **GIVEN** a host and a client in a run
- **WHEN** both die
- **THEN** no run is offered for hosting, and the file goes when the host leaves the summary
