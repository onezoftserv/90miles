## MODIFIED Requirements

### Requirement: The way back into a run
When a client loses the host during a run, the host-lost screen SHALL offer "Volver a entrar", with the focus, above "Volver". To a player who was alive it SHALL say that their body waits up to 90 seconds, or up to 30 when they were still on the island and everybody else alive already waited on the next shore, if the game is still open, and that a host whose game closed can open the run again, which they then start on the shore, without what they did on that island. To one who had died it SHALL say in place of both that, if the run goes on, they go in as they were, to watch, and, if they have not come back yet in that run and there is another island ahead, that they come back to life on the next one. "Volver a entrar" joins the same host again through the join screen, which says how the try goes and keeps the address for another. A run its host left for later or called off says so instead (coop-networking "The host leaves a run for later", "The host calls a run off"), and one called off has no "Volver a entrar". With no host to go back to, or outside a run, the screen has "Volver" alone. Solo never shows it.

#### Scenario: One press back
- **GIVEN** a client that lost its host during a run
- **WHEN** the player presses "Volver a entrar"
- **THEN** the join screen shows the same address, connecting

#### Scenario: Leaving instead
- **WHEN** the player presses "Volver" or Esc
- **THEN** the title shows, after the summary of a run that counted ("A run that goes on without its player")

#### Scenario: Dead when the line fell
- **GIVEN** a client whose player died on the second island and has not come back yet in this run
- **WHEN** the host's line falls
- **THEN** the screen says that they go in to watch and come back to life on the next island, and says nothing of a body that waits

#### Scenario: Called off
- **GIVEN** a host and a client in a run
- **WHEN** the host confirms "Abandonar" and the client is told
- **THEN** the client's screen has "Volver" alone

#### Scenario: The others were already across
- **GIVEN** Papo alone on the island, with Yuni and chela on the next shore
- **WHEN** his line goes
- **THEN** his screen says up to 30 seconds

#### Scenario: The line falls at sea
- **GIVEN** everybody else waiting on the next shore, and Papo on his own crossing
- **WHEN** his line falls
- **THEN** his screen says up to 90 seconds
