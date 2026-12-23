## MODIFIED Requirements

### Requirement: Screen flow
The game SHALL open on the title screen. Solo goes straight to a run, with no lobby and nothing waiting for another player. Hosting opens the lobby; while a slower backend opens the session the lobby says "Abriendo la partida…" and only "Salir" works, which cancels, and asking to host again while it opens does nothing; if hosting fails the title says why. Joining opens the join screen, then the lobby, or the run if one is under way; a join requested from outside the game opens the join screen already connecting, and a join failure always shows on the join screen. When every player still in the run is dead the run summary shows, then the title or a new run; in co-op the host's "Otra vez" opens a new lobby for the host and every connected client, with nobody joining again; a client sees it when they pick "Al bote" on their summary. A disconnected player keeps the run open until they are removed. Losing the host shows the host-lost screen, then the title.

#### Scenario: Solo from the title
- **GIVEN** the title screen
- **WHEN** the player picks "Jugar solo"
- **THEN** a run starts with their player on the beach, no network port is open and no lobby is shown

#### Scenario: Host and start
- **GIVEN** the title screen
- **WHEN** the player picks "Hospedar partida" and then "Empezar viaje" in the lobby
- **THEN** a co-op run starts with every player in the lobby spawned on the beach

#### Scenario: Join a run under way
- **GIVEN** a host whose run has started
- **WHEN** a player joins from the join screen
- **THEN** the joiner goes straight to the run and spawns on the beach

#### Scenario: End of a solo run
- **GIVEN** a solo run
- **WHEN** the player dies
- **THEN** the run summary shows, and "Volver al inicio" returns to the title

#### Scenario: Host lost
- **GIVEN** a client in a run
- **WHEN** the host disconnects
- **THEN** the host-lost screen shows, and "Volver" returns to the title

#### Scenario: Hosting on a slower backend
- **GIVEN** exactly 1 player and a backend that opens hosting a few frames after the request
- **WHEN** the player picks "Hospedar partida"
- **THEN** the lobby shows "Abriendo la partida…" with only "Salir" until hosting is ready, then lists the host alone with "Empezar viaje", which starts a run with one player

#### Scenario: Salir while the session opens
- **GIVEN** a lobby still showing "Abriendo la partida…"
- **WHEN** the player picks "Salir"
- **THEN** the title shows, the game is offline, and the backend has left its session

#### Scenario: The party again
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** the host's lobby shows at once; the client's summary stays and offers "Al bote", which shows their lobby, listing both players

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others in join order, with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says "Otro viaje con el mismo grupo.". Under the seats stand, in one row, "Tu oficio: <nombre>", "Tu pinta" and "Recuerdos", which opens this install's Recuerdos page over the lobby; what is chosen there counts for the run about to start. The place on the raft of a friend who is still on the summary of the run before stays empty until they come. A client's focus on arrival SHALL be on "Tu oficio", never on the button that leaves. Solo never shows the lobby: a lone player has the same three on the run summary.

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

#### Scenario: Recuerdos in the lobby
- **GIVEN** exactly 1 player hosting, with a keepsake open and not chosen
- **WHEN** they open "Recuerdos" in the lobby, choose it, go back and start the run
- **THEN** the keepsake is in their bag, and "Recuerdos" had the focus when the page closed

#### Scenario: A careless press does not leave
- **GIVEN** a client whose lobby has just shown
- **WHEN** they press the accept button once
- **THEN** their oficio window opens and they are still aboard
