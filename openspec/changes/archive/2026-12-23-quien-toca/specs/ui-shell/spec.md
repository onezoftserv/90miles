## ADDED Requirements

### Requirement: Who knocked at the lobby
The host's lobby SHALL say, on a line of its own, who could not come in: the other version and its own, with who has to download the game again; another copy of the same version; or the name of whoever found it full. The line SHALL go when somebody boards or leaves. A client's lobby shows none.

#### Scenario: A friend with last week's game
- **GIVEN** a host of version 0.1.900 in the lobby
- **WHEN** a friend with 0.1.850 tries to join
- **THEN** the host reads "Alguien quiso entrar con la versión 0.1.850 y la tuya es la 0.1.900. El del número más bajo tiene que bajar el juego nuevo."

#### Scenario: The fifth
- **GIVEN** four players in the lobby
- **WHEN** Quinto tries to join
- **THEN** the host reads "Quinto quiso entrar, pero ya son cuatro." and Quinto reads "La partida está llena: ya van cuatro. Cuando uno se baje, prueba otra vez."

### Requirement: A lobby nobody reaches
After 45 seconds with nobody else aboard, the note of a host on a computer SHALL say where Windows keeps the permission it asks for only once, and that everybody needs the same version. The usual note SHALL come back when somebody boards. The run can start with one player all the while.

#### Scenario: One player waits
- **GIVEN** one player hosting, alone for 45 seconds
- **THEN** the note reads "¿No entra nadie? Busca en Windows «Permitir una aplicación a través del Firewall» y marca 90 Millas. Y tengan todos la misma versión." and "Empezar viaje" still starts the run

### Requirement: A host who has not opened yet
When nobody answers at the game this copy was in when its host left, the join screen SHALL say that the host does not answer, to press "Conectar" again at once if the game is still open (a line that dropped, and a body that waits), and to wait for them if it closed, instead of the advice for an address nobody answers at. For an address outside this house it SHALL add that a game opened again needs "Abrir por internet" pressed again. For a house's address while this device is on no network like it, it SHALL add to check the network first, because it has to be the host's. An answer (another version, a full game) is told as it is.

#### Scenario: Back too soon
- **GIVEN** a friend whose host closed the game
- **WHEN** they press "Volver a entrar" before the host hosts again
- **THEN** the join screen reads "El anfitrión no contesta. Si la partida sigue abierta, dale a «Conectar» otra vez ya. Si se cerró, espera a que la abra."

#### Scenario: On another network
- **GIVEN** a friend who was playing at 192.168.0.20 and whose device is now on no network like it
- **WHEN** they press "Volver a entrar" and nobody answers
- **THEN** the line ends "Antes mira tu red: tiene que ser la misma que la del anfitrión."
