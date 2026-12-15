## ADDED Requirements

### Requirement: The radio contest on every peer
The contest's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll. The host SHALL start the show and send every client in the run that it is on the air with the seconds it has left; each peer counts them down, draws the radio's glow and notes and plays its music. A client's call is its own body's interaction, held on the host, and the host decides it with the client's inventory as the host holds it; the host then tells every client that the show was won, and every peer's radio goes quiet. The flag reaches every peer as a run flag, with its line, and the Ánimo through each player's meters as the host keeps them. When the show runs out with no call, the host tells every client so, and each player on the island reads the closing line. A player who joins or comes back during the show SHALL receive the seconds it has left after the world state that loads its island, and read no line; one who joins after it is over hears nothing of it. Solo: nothing is sent.

#### Scenario: A client calls
- **GIVEN** a host and a client on the rocky key while the show is on the air, the client carrying the VHF at the radio
- **WHEN** the client holds interact 3 s
- **THEN** the host sets `pescador_concurso` and takes the VHF from the client's inventory, the client's Ánimo is 15 higher, both radios go quiet, and both players read the flag's line

#### Scenario: A joiner during the show
- **GIVEN** a show 40 s on the air on the host's island
- **WHEN** a client joins
- **THEN** its radio is on the air with 110 s left, and it reads no line
