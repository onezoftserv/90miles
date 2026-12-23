## ADDED Requirements

### Requirement: A newcomer goes where the party is
When a new player joins a run under way and every other living, connected player has left the island by a route, the host SHALL put the newcomer with them on every peer before they play: aboard the first vessel under way that is shared, afloat and has fewer than 4 riders, as a rider like the rest; with none, waiting on the next shore, out of play, as a rider whose crossing has ended. In both cases they count as gone from the island, so nothing waits for them there, and they land with the others. The crossing's plan does not change. With a living, connected player still on the island, the newcomer appears on the island as before. A player who takes back their own body is not a newcomer. Solo: nobody joins.

#### Scenario: Joining at sea
- **GIVEN** a host and a client on their raft at sea, and nobody on the island
- **WHEN** a third player joins
- **THEN** on all three screens there are three riders aboard, and the three land on the next island together

#### Scenario: No place aboard
- **GIVEN** the same two in the water beside a broken raft
- **WHEN** a third player joins
- **THEN** they wait ahead out of play, nobody waits for them, and they land with the others

#### Scenario: Somebody stayed
- **GIVEN** the host at sea and a client still on the island
- **WHEN** a third player joins
- **THEN** they appear on the island

### Requirement: A newcomer is announced and brings their share
When a new player joins a run under way, every other player SHALL read one line with their name, by how they came (on the island, aboard, ahead), and the newcomer one line on where they are. From the second island the party has reached they SHALL also carry the units a raft asks for one more player (2 driftwood, 1 rope) and read so; once in a run for each player id, and never a player whose part of a saved run is given back. Solo: no line and nothing given.

#### Scenario: On the third island
- **GIVEN** a party of two on the third island of a run
- **WHEN** a friend joins for the first time
- **THEN** both read who came, and the friend has 2 driftwood and 1 rope and reads it

#### Scenario: In and out
- **GIVEN** a friend who brought their share, left and was removed
- **WHEN** they join again
- **THEN** they bring nothing

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** their run begins
- **THEN** no line is read and nothing is given
