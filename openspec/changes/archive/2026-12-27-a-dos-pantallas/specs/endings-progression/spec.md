## ADDED Requirements

### Requirement: Whoever is missing, one or several
The lines of an ending about a player or a companion who did not arrive SHALL hold for one and for several. A line of the summary about how somebody died, which every player reads under that player's name, SHALL NOT call them "you". Over the summary of a run in which the guard caught everybody still alive, a player who had died before SHALL read the heading of a run that is over, not that they were sent back. With exactly 1 player, offline, who lost one companion, the lines hold as well.

#### Scenario: Two friends, one arrives
- **GIVEN** a party of two of whom one died on the way
- **WHEN** the other lands and the ending plays
- **THEN** its lines speak of whoever is missing, and not of several

#### Scenario: Dead before the capture
- **GIVEN** a party of two on the last crossing, one of them dead
- **WHEN** the cutter takes the other and the run ends
- **THEN** the dead one's summary is headed "Fin del viaje" and the other's "Devuelto"

#### Scenario: Solo, a companion lost
- **GIVEN** exactly 1 player, offline, who lands without the one companion they had
- **WHEN** the ending plays
- **THEN** the line about whoever is missing holds
