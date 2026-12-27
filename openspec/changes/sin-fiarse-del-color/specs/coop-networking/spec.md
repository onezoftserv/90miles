## MODIFIED Requirements

### Requirement: The drone on every peer
The drone's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll. The host SHALL start the pass and send every client in the run the point it comes for, its heading and its turn; each peer flies the same path from that, draws the drone and hears it. A client's wave is its own body's interaction, held on the host, and the host decides it with the drone where the host has it; the host then tells every client that the wave was seen, and every peer's drone stops blinking and keeps its two lamps lit. The flag reaches every peer as a run flag, with its line. A player who joins or comes back during a pass SHALL receive it with the seconds already flown and whether a wave was seen, after the world state that loads its island, and read no line. Solo: nothing is sent.

#### Scenario: A client waves
- **GIVEN** a host and a client on a far island during the drone's pass, the client standing in the open under it
- **WHEN** the client holds interact 1.5 s
- **THEN** the host sets `pescador_dron`, both drones keep two lamps lit, and both players read the flag's line

#### Scenario: A joiner during a pass
- **GIVEN** a pass 10 s along on the host's island
- **WHEN** a client joins
- **THEN** its drone flies on from 10 s along the same path, and it reads no line
