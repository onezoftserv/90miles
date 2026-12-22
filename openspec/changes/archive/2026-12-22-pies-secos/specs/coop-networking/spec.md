## ADDED Requirements

### Requirement: A sign's exchange on every peer
The host SHALL decide when a sign's exchange starts and with whom, from its own copies of the players, and tell every peer once: the POI, the NPC and the reader's peer. Each peer SHALL show the lines in turn over its own copies of the two, in its own language, and SHALL hold them while its own HUD shows a screen, a note or a panel. A peer drops the lines left when either speaker's body is gone or its own player is off the island. A message that is not from the host, or that names a POI or NPC the content does not pair, SHALL be ignored. With exactly 1 player, offline, the same path runs with nothing sent.

#### Scenario: A client reads the board
- **GIVEN** a host and a client on an island with the board and Ramón, the client having read it
- **WHEN** the client's player comes within 8 tiles of Ramón on the host
- **THEN** both peers show Ramón's two lines over him and the player's line over the client's player, once

#### Scenario: The reader's note is still open
- **GIVEN** a client whose sign note is open as the host starts the exchange
- **WHEN** time passes
- **THEN** that client shows no line until the note closes, while the host's screen goes on
