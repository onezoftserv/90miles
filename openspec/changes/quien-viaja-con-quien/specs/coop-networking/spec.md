## MODIFIED Requirements

### Requirement: Names aboard are told apart
When a joining player's cleaned name is one somebody aboard already has, the host SHALL give them that name with the first number from 2 up that nobody aboard has, within the 16 characters (the name's end is cut to fit). The player who already had the name keeps it. A player who takes their own body back keeps the name they had. The name in the player's settings does not change. Solo has one player, whose name is never numbered.

#### Scenario: Two who kept the name offered
- **GIVEN** a host named Balsero
- **WHEN** a client named Balsero joins
- **THEN** both peers list Balsero and Balsero 2

#### Scenario: Solo
- **WHEN** one player named Balsero starts a solo run, offline
- **THEN** they are Balsero

#### Scenario: A removed friend joins again
- **GIVEN** a run in which Papo dropped and was removed
- **WHEN** Papo joins it again
- **THEN** every peer lists them as Papo, with no number

### Requirement: Coming back to the party's run
A run gone on with SHALL begin with whoever is in the lobby, the host alone included. A player who joins with the id and secret of one of its players, at the start or later, SHALL take back that player's part on the shore of the island the party is on. The dead SHALL come back dead, and whether they have already returned once in the run is kept. The part of somebody who has not come SHALL wait in the file, and they are not counted as dead. A host dead in the run SHALL not start it until somebody alive has joined.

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

#### Scenario: A companion who crossed without the host
- **GIVEN** a run kept after Marisol crossed with Papo alone and landed
- **WHEN** the host goes on with it, with or without Papo
- **THEN** Marisol stands alive on the shore with the party
