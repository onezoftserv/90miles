## MODIFIED Requirements

### Requirement: Abandoning a run
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run. From the second island on, or with their own player dead, they SHALL see what it was worth to them before the title (endings-progression "A run that goes on without its player"), and the line SHALL say that it counts; before that a lone player is told that the run is lost, and it goes to the title with no summary. Solo ends offline. A host closes the game for everyone, and their clients show the host-lost screen. For a client the button reads "Salir de la partida", the question "¿Salir de la partida?" and the action "Salir", and the line says that the others play on, that the body waits 90 s, that what is theirs then stays with the host's run, and that the host is who saves when everybody stops. A client leaves as a disconnect does (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

#### Scenario: Solo abandons
- **GIVEN** a solo run, offline, with exactly 1 player, on its first island
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the question said "Este viaje se pierde.", the title shows, no summary was shown, the game is offline, and the simulation is no longer frozen

#### Scenario: Solo abandons further on
- **GIVEN** a solo run, offline, with exactly 1 player, on its second island
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the question said "El viaje se acaba aquí. Se te cuenta lo ganado.", and the summary shows before the title

#### Scenario: Cancel keeps the run
- **GIVEN** a solo run with the confirm showing
- **WHEN** the player presses Enter at once
- **THEN** "Cancelar" was focused, so the menu shows again and the run is kept

#### Scenario: The host abandons
- **GIVEN** a host with a client in a run, on the first island
- **WHEN** the host confirms "Abandonar"
- **THEN** the host shows the title and the client shows the host-lost screen

#### Scenario: A client abandons
- **GIVEN** a host with a client named Papo in a run, on the first island
- **WHEN** Papo picks "Salir de la partida" and confirms "Salir"
- **THEN** Papo's game shows the title, and the host's HUD lists Papo as "Desconectado" while his player waits

#### Scenario: A client abandons further on
- **GIVEN** that client on the second island
- **WHEN** Papo picks "Salir de la partida"
- **THEN** the line says that what he won counts, that his body waits 90 s and that what is his then stays with the host's run, and "Salir" shows the summary with "El viaje sigue sin ti. Si te arrepientes, entra otra vez."

#### Scenario: A dead client abandons
- **GIVEN** a client whose player is dead in a run that goes on
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the confirm said that what they won so far counts, and the run summary shows with their end and "El viaje sigue sin ti. Si te arrepientes, entra otra vez."
