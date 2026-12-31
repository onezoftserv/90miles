## ADDED Requirements

### Requirement: The party's clave
Only the host SHALL choose or drop a clave, in the lobby, before the trip starts. Doing it SHALL make the lobby again on the connections there are, as a rematch does ("Rematch with the same party"): nobody joins again, each keeps their name, seat, oficio and look, and the new number is the party's.

#### Scenario: A clave with two friends aboard
- **GIVEN** a host, Papo and Dayana in the lobby
- **WHEN** the host uses "guagua mango chancleta bolero"
- **THEN** the three lobbies list the three of them again and read that line, and the trip that starts has that number on the three

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they use a clave and press "Empezar viaje"
- **THEN** the trip has that number and does not count

### Requirement: The lobby says which trip is coming
The host SHALL tell everyone in the lobby, and whoever joins it later, what kind of trip is coming, its date and its number, and every lobby SHALL say it in one line: «Viaje con clave: guagua mango chancleta bolero. No suma, pero se goza.» / "Run with a code: guagua mango chancleta bolero. It doesn't count, but you'll enjoy it." While it shows, «Otro viaje con el mismo grupo.» does not (the one exception to ui-shell "Lobby"). A lone player chooses theirs in the oficio window and nothing is sent.

#### Scenario: Somebody comes in after
- **GIVEN** a lobby with a clave
- **WHEN** Ñico joins
- **THEN** his lobby reads the line before the trip starts

### Requirement: Only the host says which trip it is
A message about which trip is coming SHALL be taken from the host alone, and only when it names a kind, a date and a number a trip can have; any other is ignored.

#### Scenario: Not from a friend
- **GIVEN** a client in the lobby, alone with the host
- **WHEN** a message about the trip comes from anyone but the host
- **THEN** the lobby's line does not change
