## ADDED Requirements

### Requirement: The generator on every peer
The host SHALL decide the generator: a start, a stop, a fix, the fuel and the apagón. Every client in the run hears each change of its state (off, running, cut, with its fuel), counts the fuel down itself while it runs, and draws the light from it; a client that joins or rejoins while the island stands hears the state once the world state that loads its island has gone to it. A client's hold is an interaction the host checks as any other (the player can act, stands within reach, carries the jug when one is needed). One player offline: nothing is sent.

#### Scenario: A client starts it and both see the light
- **GIVEN** a host and a client on the resort at night, the client carrying a fuel jug at the generator
- **WHEN** the client holds interact 6 s
- **THEN** the jug leaves the client's bag on the host, and both peers show the generator running and the hotel's light

#### Scenario: A joiner after the apagón
- **GIVEN** a host whose generator was cut by the apagón
- **WHEN** a client joins the run on the resort
- **THEN** its generator is cut and no light stands on its hotel
