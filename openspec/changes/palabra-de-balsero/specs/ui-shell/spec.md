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

