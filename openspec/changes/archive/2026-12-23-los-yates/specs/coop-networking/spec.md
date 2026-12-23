# Spec Delta

## ADDED Requirements

### Requirement: The yachts on every peer
The keeper of the yachts SHALL stand on every peer at the same path, reading the same yachts from the built island with nothing sent. The host alone counts dives, with the bodies as it has them; when a yacht opens it hands the goods to the diver's inventory and tells every client in the run how the six stand, and each client tells its player which opened and how many are left. A player who joins or comes back SHALL receive how they stand after the world state that loads the island, told as no news. The notes about shut yachts are each peer's own. Solo: nothing is sent.

#### Scenario: A client dives
- **GIVEN** a host and a client on a yacht graveyard
- **WHEN** the client's player dives 3.5 s at the *Segunda Hipoteca* and the host's player at two others
- **THEN** the 8 nails are in the client's bag, and on both peers the same three are open and the other three buried
