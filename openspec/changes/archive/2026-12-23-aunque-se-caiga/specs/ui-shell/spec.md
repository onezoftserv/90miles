## MODIFIED Requirements

### Requirement: Screen flow
The game SHALL open on the title screen. Solo goes straight to a run, with no lobby and nothing waiting for another player. Hosting opens the lobby; while a slower backend opens the session the lobby says "Abriendo la partida…" and only "Salir" works, which cancels, and asking to host again while it opens does nothing; if hosting fails the title says why. Joining opens the join screen, then the lobby, or the run if one is under way; a join requested from outside the game opens the join screen already connecting, and a join failure always shows on the join screen. When every player still in the run is dead the run summary shows, then the title or a new run; in co-op the host's "Otra vez" opens a new lobby for the host and every connected client, with nobody joining again; a client sees it when they pick "Al bote" on their summary. A disconnected player keeps the run open until they are removed. Losing the host shows the host-lost screen, then the title; from the second island on, or with their own player dead, the client sees the run summary in between, for the run as it stood (endings-progression "A run that goes on without its player").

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
- **GIVEN** a client in a run, alive on the first island
- **WHEN** the host disconnects
- **THEN** the host-lost screen shows, and "Volver" returns to the title

#### Scenario: Host lost far into a run
- **GIVEN** a client in a run on its second island
- **WHEN** the host disconnects and the client picks "Volver"
- **THEN** the run summary shows under "Se cayó la conexión", says that they can go on if the host opens the run again, has no "Otra vez", and "Volver al inicio" returns to the title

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

### Requirement: Abandoning a run
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run with no summary, except for a client whose own player is dead, who sees what the run was worth to them (endings-progression "A run that goes on without its player"), and the line says so. Solo returns to the title, offline. A host closes the game for everyone, and their clients show the host-lost screen. A client leaves as a disconnect does: its player waits 90 s for a rejoin (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

#### Scenario: Solo abandons
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the title shows, no summary was shown, the game is offline, and the simulation is no longer frozen

#### Scenario: Cancel keeps the run
- **GIVEN** a solo run with the confirm showing
- **WHEN** the player presses Enter at once
- **THEN** "Cancelar" was focused, so the menu shows again and the run is kept

#### Scenario: The host abandons
- **GIVEN** a host with a client in a run
- **WHEN** the host confirms "Abandonar"
- **THEN** the host shows the title and the client shows the host-lost screen

#### Scenario: A client abandons
- **GIVEN** a host with a client named Papo in a run
- **WHEN** Papo confirms "Abandonar"
- **THEN** Papo's game shows the title, and the host's HUD lists Papo as "Desconectado" while his player waits

#### Scenario: A dead client abandons
- **GIVEN** a client whose player is dead in a run that goes on
- **WHEN** they pick "Abandonar viaje" and "Abandonar"
- **THEN** the confirm said that what they won so far counts, and the run summary shows with their end and "El viaje sigue sin ti. Si te arrepientes, entra otra vez."
