## ADDED Requirements

### Requirement: Someone else's fire on every peer
The signal fire's keeper SHALL stand on every peer of the run, at the same path in the session, from the same roll. The host SHALL light the fire and send every client in the run the point where it stands; the fire itself is a structure the session spawns on every peer, lit, and its burning reaches each peer as any fire's does. The host SHALL tell every client when the guard starts and stops being busy with it, and when it went out before any boat docked for it. Each peer reads the launch rule ("The guard busy at someone else's fire") from that point and that state, so a client's launch prompt and the host's launch check give the same answer. A client puts the fire out with its own body's hold, decided on the host as for any fire. Each player on the island reads each line on their own screen, the compass point from their own place. A player who joins or comes back during the stay SHALL receive the point, whether the guard is busy and whether it went out unseen, after the world state that loads its island, and read no line. Solo: nothing is sent.

#### Scenario: A client in the window
- **GIVEN** a host and a client on the coast cay by day, the signal fire lit and a boat docked for it with its squad ashore
- **WHEN** the client's launch prompt is read beside the raft, more than 12 tiles from the fire, and the client asks to launch
- **THEN** the prompt shows no warning, and the host starts the client's launch

#### Scenario: A client puts it out
- **GIVEN** a host and a client on an island where the fire was lit and no boat has docked for it
- **WHEN** the client holds the fire's put-out
- **THEN** the fire is out on both peers and both players read that it went out before it was seen

#### Scenario: A joiner while the guard is busy
- **GIVEN** a squad out for the fire on the host's island
- **WHEN** a client joins
- **THEN** its keeper has the fire's point and the guard busy, its launch prompt agrees with the host, and it reads no line
