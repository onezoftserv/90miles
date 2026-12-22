## MODIFIED Requirements

### Requirement: Yunior follows his first feeder
A companion whose follow mode is FIRST_FEEDER SHALL walk after the player who fed it first while that player is alive and on the island, and after the nearest player otherwise. A feeder who has launched is off the island from the launch, not from the landing. When its feeder is dead or off the island, the next player to feed it SHALL become its feeder. Solo: the lone player is his feeder.

#### Scenario: Two players
- **GIVEN** a host and a client, and the client's player fed Yunior first
- **WHEN** the host's player stands nearer him than the client's
- **THEN** he walks after the client's player

#### Scenario: The feeder sails first
- **GIVEN** Yunior ashore, the player who fed him at sea on a crossing and a teammate still on the island
- **WHEN** the teammate walks away from him
- **THEN** he walks after the teammate

#### Scenario: The party's run is gone on with
- **GIVEN** a co-op run in which Papo fed Yunior first, left for later by its host
- **WHEN** the host goes on with it and Papo comes back
- **THEN** Yunior walks after Papo, not the host

### Requirement: A broken vessel and a companion who cannot swim
When a companion that cannot swim, or must be carried, lands from a crossing whose vessel broke, the host SHALL count what could hold it up: a broken raft's inner tubes that no rider clung to, and each living rider wearing a float of their own. Companions of that crossing SHALL take them one each in the order they joined; one left with none SHALL drown at sea.

#### Scenario: One tube to spare
- **GIVEN** a lone player and Marisol on a raft that broke with one inner tube left over
- **WHEN** the next island loads
- **THEN** she lands beside the player

#### Scenario: Nothing left
- **GIVEN** a lone player and Marisol on a raft that broke with no tube left over and no float worn
- **WHEN** the next island loads
- **THEN** she is dead, and her ending role is the one for a lost companion

#### Scenario: Somebody left on an earlier island
- **GIVEN** a lone player, Marisol left behind after an earlier crossing, and Dayana, who must be carried, on a raft that broke with one inner tube left over
- **WHEN** the next island loads
- **THEN** Dayana takes the tube and lands beside the player
