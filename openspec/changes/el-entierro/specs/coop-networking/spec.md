## ADDED Requirements

### Requirement: The funeral on every peer
A companion's grave SHALL be an entity the host spawns through the session's entity spawner, so every peer has it at the same path and a joiner gets it, with the work dug, the gulls and whether it is closed, with its first sync; the host frees it with the island when the party travels. Only the host digs: a client's hold is the host's to complete, and its spadeful, energy and the tool's use are the host's. The cross on a closed grave is the luto's (`AnimoPlaces.raise_cross`), which a joiner receives with the island's other crosses. The burial, gulls and departure lines reach every player on the island, each with the companion's name in that peer's own locale; the first sight of a washed-up body is each peer's own, with no message. Solo has no client: nothing is sent.

#### Scenario: A client digs
- **GIVEN** a host and a client at Marisol's open grave, the client holding interact
- **WHEN** the client's hold completes
- **THEN** the grave holds one spadeful more on both peers and the client's energy is 1.5 lower on both

#### Scenario: Both read the burial
- **GIVEN** a host and a client, the grave one spadeful from closed
- **WHEN** the host digs it
- **THEN** both peers have it closed with a cross on it and both read «Marisol ya descansa bajo la arena.»

#### Scenario: A joiner finds the gulls
- **GIVEN** a host whose open grave has the gulls over it and 4 spadefuls dug
- **WHEN** a client joins and its island loads
- **THEN** the client has the grave with the figure, 4 spadefuls and the gulls
