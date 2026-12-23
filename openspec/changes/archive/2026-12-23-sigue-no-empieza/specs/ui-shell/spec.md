## MODIFIED Requirements

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others in join order, with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says "Otro viaje con el mismo grupo.". Solo never shows the lobby.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (anfitrión), Papo, Libre and Libre, and only Yuni's has "Empezar viaje"

#### Scenario: Host on another port
- **GIVEN** a host that opened UDP port 7780
- **WHEN** its lobby shows
- **THEN** the host's LAN addresses show with ":7780", and the steps under "Desde otra casa" name port 7780

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** the lobby shows
- **THEN** it reads "A bordo (1/4)" with three seats "Libre" and "Empezar viaje" focused

#### Scenario: The rematch lobby
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** both lobbies say "Otro viaje con el mismo grupo." and read "A bordo (2/4)" once the client is listed

#### Scenario: The host closes the lobby
- **GIVEN** a host's lobby with a joined client
- **WHEN** the host picks "Cerrar partida"
- **THEN** "¿Cerrar la partida? Los demás vuelven al inicio." shows with "Cancelar" focused; "Cancelar" keeps the lobby, and "Cerrar" returns the host to the title and the client to the host-lost screen

#### Scenario: A host alone closes at once
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Cerrar partida"
- **THEN** the title shows with no question asked and the game is offline

#### Scenario: One player goes on with the party's run
- **GIVEN** a host alone who left a party's run for later
- **WHEN** they go on with it from the title
- **THEN** the lobby's button reads "Seguir el viaje"
