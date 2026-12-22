## ADDED Requirements

### Requirement: The party's run kept by its host
The host's game SHALL keep the co-op run in a file apart from the solo run's, by the rules of the solo one (core-services "Going on undoes nothing"), with each identified player's part under their player id. What the party brought SHALL be counted together: a thing handed to a teammate or laid down is not lost. The file SHALL go when the run ends or the host abandons it. Clients keep nothing.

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
- **THEN** no run is offered for hosting

### Requirement: Coming back to the party's run
A run gone on with SHALL begin with whoever is in the lobby, the host alone included. A player who joins with the id and secret of one of its players, at the start or later, SHALL take back that player's part on the shore of the island the party is on. The dead SHALL come back dead. The part of somebody who has not come SHALL wait in the file, and they are not counted as dead. A host dead in the run SHALL not start it until somebody alive has joined.

#### Scenario: One of two comes back
- **GIVEN** a run kept with Papo and Yeny in it
- **WHEN** the host goes on with Papo, and Yeny joins an hour later
- **THEN** each has the health, bag, oficio and skills they left with

#### Scenario: Dead before the pause
- **GIVEN** a run kept in which Papo had died
- **WHEN** Papo joins it
- **THEN** he watches, dead of the same cause, and the summary lists him once

#### Scenario: Someone else's id
- **GIVEN** a run kept with Papo in it
- **WHEN** somebody joins with Papo's id and another secret
- **THEN** they are a new player and Papo's part still waits

### Requirement: The host leaves a run for later
Before a host who leaves a run for later goes, each client SHALL be told, and its host-lost screen SHALL say that the host saved the run and how to go on with it, instead of a lost connection. The host SHALL wait at most 3 s for the clients to answer.

#### Scenario: The friend's screen
- **GIVEN** a host and a client on an island
- **WHEN** the host confirms "Guardar y salir"
- **THEN** the client reads "El anfitrión guardó el viaje." with "Volver a entrar"

#### Scenario: Nobody to tell
- **GIVEN** exactly 1 player hosting
- **WHEN** they confirm "Guardar y salir"
- **THEN** the title shows at once
