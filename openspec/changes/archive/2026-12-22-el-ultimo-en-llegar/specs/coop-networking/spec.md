## ADDED Requirements

### Requirement: Joining a run that is over
Once the host's summary shows, a player who joins and has no body to take back SHALL wait in the lobby, without a body in the run that ended, and SHALL be in the rematch the host starts. Those waiting hold a place in the party. A dropped player still takes their body back and sees the summary. Solo has nobody to join it.

#### Scenario: A friend arrives at the summary
- **GIVEN** a host and a client on their summaries
- **WHEN** a third player joins
- **THEN** they see the lobby, have no body, and are in the run when the host picks "Otra vez" and "Empezar viaje"

### Requirement: Back to a run that ended without a landing
A player who takes their body back after the run ended as devuelto, or by a release from the last island, SHALL be told how it ended before the crossing's results reach them, so their summary, keepsakes and profile never count a landing.

#### Scenario: Back after the cutter
- **GIVEN** a client who dropped on the final crossing before the cutter took the whole party
- **WHEN** they rejoin within 90 s
- **THEN** their summary says devuelto, as the host's does, and nothing counts as a win
