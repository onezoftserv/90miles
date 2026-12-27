## MODIFIED Requirements

### Requirement: The sea brings what the next raft needs
When a raft leaves an island with living players still on it, the host SHALL lay again, on the cells the island first laid them on, as many of its own raft materials (driftwood, inner tubes, rope) as those players fall short of a raft for them, counting what still lies where the island laid it and what they carry. A dropped player who may come back counts. Each player who stayed SHALL read once, on their own screen, who took the raft and that the sea brought more. An island that never laid all of a raft's materials (the last bar) brings nothing and says nothing. With exactly 1 player nobody stays behind, so nothing is laid and nothing is said.

#### Scenario: Left behind on the lighthouse key
- **GIVEN** two players whose raft took the island's only 2 inner tubes and all its driftwood and rope, one of whom carries 1 rope
- **WHEN** the other leaves on the raft alone
- **THEN** 6 driftwood, 2 inner tubes and 2 rope lie on the island again, and the one who stayed reads so

#### Scenario: Solo leaves nobody
- **GIVEN** a 1-player run, offline
- **WHEN** the player leaves on the raft
- **THEN** nothing is laid and no line shows

## ADDED Requirements

### Requirement: What left in a friend's bag
When a player leaves an island with raft materials in their bag and no raft of it goes with them (rowed away by the guard, gone from the run, or off by another route), while living players stay and no raft stands there, the host SHALL lay again as many of those materials as left, and no more than the players who stay fall short of a raft with what the site holds, what they carry and what lies on the island. One rowed away by the guard, who comes back, counts among them. The pieces SHALL lie on the cells the island first laid them on. Everybody on the island SHALL read "La marea trajo de vuelta lo que Papo llevaba pa' la balsa." when something was laid. An island that never laid all of a raft's materials brings nothing. Solo: nobody stays, so nothing is laid and nothing is said.

#### Scenario: Caught with the tubes
- **GIVEN** three friends on the lighthouse key, Papo with 2 inner tubes, chela with 1 and none on the ground
- **WHEN** the guard rows Papo away
- **THEN** 1 inner tube lies on the island again, and Yuni and chela read that the tide brought it back

#### Scenario: Quitting with the tubes
- **GIVEN** the same island, Papo with both tubes
- **WHEN** Papo has left the run
- **THEN** 2 inner tubes lie on the island again

#### Scenario: Solo loses nothing to nobody
- **GIVEN** exactly one player, offline
- **WHEN** their run ends
- **THEN** the island lays nothing
