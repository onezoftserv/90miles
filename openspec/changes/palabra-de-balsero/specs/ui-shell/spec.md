## MODIFIED Requirements

### Requirement: The way back into a run
When a client loses the host during a run, the host-lost screen SHALL say that the player's body waits up to 90 seconds (30 once the others have crossed) if the game is still open, that a host whose game closed can open the run again with the player's things in it, and that a run the host gave up is over; and it SHALL offer "Volver a entrar", with the focus, above "Volver". It joins the same host again through the join screen, which says how the try goes and keeps the address for another. With no host to go back to, or outside a run, the screen is as before. Solo never shows it.

#### Scenario: One press back
- **GIVEN** a client that lost its host during a run
- **WHEN** the player presses "Volver a entrar"
- **THEN** the join screen shows the same address, connecting

#### Scenario: Leaving instead
- **WHEN** the player presses "Volver" or Esc
- **THEN** the title shows

### Requirement: Abandoning a run
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run with no summary, except for a client whose own player is dead, who sees what the run was worth to them (endings-progression "A run that goes on without its player"), and the line says so. Solo returns to the title, offline. A host closes the game for everyone and loses the run, also for whoever left before, and the line says both and, while the run can be left for later, names "Guardar y salir"; their clients show the host-lost screen. For a client the button reads "Salir de la partida", the question "¿Salir de la partida?" and the action "Salir", and the line says that the others play on, that the body waits up to 90 s (30 once the others have crossed), that what is theirs then stays with the host's run for as long as it lasts, and that the host is who saves when everybody stops; to a client on the ground or with the guard it says instead that what is theirs is lost if they still are when the wait ends. A client leaves as a disconnect does (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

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

#### Scenario: A captive client
- **GIVEN** a client the guard has taken
- **WHEN** they pick "Salir de la partida"
- **THEN** the line says that what is theirs is lost if they are still with the guard when the 90 s end

#### Scenario: A dead client abandons
- **GIVEN** a client whose player is dead in a run that goes on
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the confirm said that what they won so far counts, and the run summary shows with their end and "El viaje sigue sin ti. Si te arrepientes, entra otra vez."
