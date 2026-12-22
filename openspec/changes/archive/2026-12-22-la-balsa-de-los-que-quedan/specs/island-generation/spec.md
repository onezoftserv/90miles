## MODIFIED Requirements

### Requirement: The raft's cost per head
The level's raft site SHALL ask, for each living, connected player still on the island past the first, 2 more driftwood and 1 more rope, added to the last build stage that lists them (the rail): 6/2/3 driftwood, inner tubes and rope for 1 player, then 8/2/4, 10/2/5 and 12/2/6. The host sets the party when the site is placed and whenever the count changes, and tells every client; deposits already made stay, and a smaller party simply asks less. A player who left by a route, at sea or waiting on the next shore, or who is held off the island, no longer counts. Every island with a raft site holds the extra units ("Per-head island contents"), so the materials for a party's raft are on the island that held a solo raft's. Mends and fittings cost the same for any party. With exactly 1 player the raft is the recipe as written.

#### Scenario: Solo raft
- **GIVEN** a 1-player run, offline
- **WHEN** the player reads the raft site
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope

#### Scenario: A raft for four
- **GIVEN** a 4-player run
- **WHEN** the raft site is placed
- **THEN** it asks for 12 driftwood, 2 inner tubes and 6 rope, the rail stage asking 8 driftwood and 4 rope, on every peer

#### Scenario: A second player joins mid-build
- **GIVEN** a 1-player raft site with 6 driftwood deposited
- **WHEN** a second player joins
- **THEN** the site asks for 8 driftwood and still holds the 6

#### Scenario: One of four stays behind
- **GIVEN** a 4-player run whose raft left with three of them
- **WHEN** the fourth reads the fresh site
- **THEN** it asks for 6 driftwood, 2 inner tubes and 3 rope, on every peer

## ADDED Requirements

### Requirement: The sea brings what the next raft needs
When a raft leaves an island with living players still on it, the host SHALL lay again, on the cells the island first laid them on, as many of its own raft materials (driftwood, inner tubes, rope) as those players fall short of a raft for them, counting what still lies where the island laid it and what they carry. A dropped player who may come back counts. Each player who stayed SHALL read once, on their own screen, that the raft left and that the sea brought more. An island that never laid all of a raft's materials (the last bar) brings nothing and says nothing. With exactly 1 player nobody stays behind, so nothing is laid and nothing is said.

#### Scenario: Left behind on the lighthouse key
- **GIVEN** two players whose raft took the island's only 2 inner tubes and all its driftwood and rope, one of whom carries 1 rope
- **WHEN** the other leaves on the raft alone
- **THEN** 6 driftwood, 2 inner tubes and 2 rope lie on the island again, and the one who stayed reads so

#### Scenario: Solo leaves nobody
- **GIVEN** a 1-player run, offline
- **WHEN** the player leaves on the raft
- **THEN** nothing is laid and no line shows
