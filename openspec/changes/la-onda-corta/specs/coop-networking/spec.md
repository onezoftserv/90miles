## ADDED Requirements

### Requirement: El Loco's radio on every peer
El Loco's radio SHALL stand on every peer of the run at the same path in the session (`Radio_<poi id>`), and the cave's battery at the same index of every peer's heavy finds. A client's tune is its own body's interaction, held on the host, and the host decides it with the battery where the host has it. The host SHALL send a broadcast only to the clients whose players are listeners (on the island, within 8 tiles of the radio), and each of them shows it on its own note label and plays the tuning sound; the Ánimo reaches each listener through the meters the host keeps. A refusal line goes only to the tuner's peer, and El Loco's quip only to the listeners' peers. Each peer draws the radio's dial light from its own copy of the battery's place. A player who joins or comes back during a stay SHALL be sent nothing of the radio: they hear the next broadcast if they are a listener then. Solo: nothing is sent.

#### Scenario: A client tunes
- **GIVEN** a host and a client on the rocky key with the battery at the radio, the client at the radio and the host's player 12 tiles away
- **WHEN** the client holds interact 3 s
- **THEN** the client reads the broadcast and its Ánimo rises by 10, and the host's player reads nothing and gains nothing

#### Scenario: A refusal is the tuner's
- **GIVEN** the same peers, both at the radio, with the battery where it lies
- **WHEN** the client holds interact 3 s
- **THEN** only the client reads that the radio has no power

#### Scenario: Solo sends nothing
- **GIVEN** one offline player who brings the battery and tunes in a broadcast
- **WHEN** the radio plays
- **THEN** no message was sent
