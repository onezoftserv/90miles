## MODIFIED Requirements

### Requirement: Abandoning a run
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run with no summary, except for a client whose own player is dead, who sees what the run was worth to them (endings-progression "A run that goes on without its player"), and the line says so. Solo returns to the title, offline. A host closes the game for everyone, and their clients show the host-lost screen. For a client the button reads "Salir de la partida", the question "¿Salir de la partida?" and the action "Salir", and the line says that the others play on, that the body waits up to 90 s, that what is theirs then stays with the host's run, and that the host is who saves when everybody stops. A client leaves as a disconnect does (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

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
- **WHEN** Papo picks "Salir de la partida" and confirms "Salir"
- **THEN** Papo's game shows the title, and the host's HUD lists Papo as "Desconectado" while his player waits

#### Scenario: A dead client abandons
- **GIVEN** a client whose player is dead in a run that goes on
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the confirm said that what they won so far counts, and the run summary shows with their end and "El viaje sigue sin ti. Si te arrepientes, entra otra vez."

## ADDED Requirements

### Requirement: What a stop costs
"Guardar y salir" SHALL say first how many whole minutes this island has been played since it was reached or gone back to, or, under 3 minutes, that there is no better moment. A player who has played 25 minutes since they sat down, or since they last read it, SHALL read once, 8 seconds after an island begins, that it is a good moment to stop: the host and a solo player that everything up to there is saved, a guest that the host is who saves.

#### Scenario: Solo, 22 minutes in
- **GIVEN** exactly 1 player, offline, 22 minutes into an island
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Llevas 22 minutos en esta isla."

#### Scenario: Just landed
- **GIVEN** a host whose party landed a minute ago
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Acaban de llegar a esta isla: es el mejor momento."

### Requirement: Whose computer has the run
The title of a player who left a run as a guest SHALL say beside "Unirse" who hosted it and on which island it was, and that the host opens it, for 30 days or until that run ends in front of them. Picking "Hospedar partida" SHALL say so once, with "Cancelar" focused, before a new run is hosted. A party run of their own that waits is asked about instead.

#### Scenario: The wrong one hosts
- **GIVEN** one player whose last run was as Yuni's guest, on island 3
- **WHEN** they pick "Hospedar partida"
- **THEN** a window says that the run they share, if Yuni saved it, is in Yuni's game, and "Viaje nuevo" opens a lobby and is not asked again
