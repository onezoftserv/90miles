## ADDED Requirements

### Requirement: A sign's reading on every peer
A sign whose POI names read effects SHALL tell the host when a peer's sign note opens at it, by an RPC on the sign node, which stands at the same path on every peer; the host checks the sender's own player on its own copy (never a position or a meter the client reports) and lands the effects there. The Ánimo reaches the reader's screen through the meters' sync and the flag through the run record's mirror; nothing else is sent. A teammate's reading stays on the reader's screen. A joiner reads the board like anyone.

#### Scenario: A client reads the board
- **GIVEN** a host and a client with the piling's board standing at the same path on both, the client within reach of it
- **WHEN** the client presses E at it
- **THEN** the host's copy of the client gains 5 Ánimo and the client's own meter shows it, the host's run record has `pilote_leido` and the client's mirror has it too, and the host's HUD shows no note

#### Scenario: A client far from the board claims a read
- **GIVEN** a host and a client whose player stands at the board on its own screen and 3 tiles from it on the host's
- **WHEN** the client's note opens at the board
- **THEN** nothing lands, and the host's own player reading it after gains 5 Ánimo on the host at once while the client's player gains nothing from it
