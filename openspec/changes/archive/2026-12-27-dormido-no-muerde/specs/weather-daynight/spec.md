## MODIFIED Requirements

### Requirement: What the weather is good for
As a squall starts, each peer's own player ashore SHALL say one line by what is on the island: with a raft on the beach that may leave (one at 30 or more) and a patrol, that the patrol does not go out and now is the time to leave, with its cost; with a patrol and no raft, or one too loose to leave, that fires go out and the patrol is in port; with no patrol, that no fire will last. As the trade wind starts, a player whose raft has a sail and may leave SHALL say that now is the time where the island offers a way out on the raft that needs that wind, unless a launch there must wait for the dark, and not to a player who could ride the Gulf Stream (escape-routes "Ride the Gulf Stream"), whose crossing is shorter and whose place a breeze takes. With no sail, or where no way out needs the wind, nothing is said: the sail pulls the same in any weather. At sea neither is said. It is drawing only and changes nothing in the simulation. With exactly 1 player, offline, it SHALL be the same.

#### Scenario: Solo, a raft and a patrol
- **WHEN** a squall starts on a patrolled island where a lone player has a raft on the beach
- **THEN** the player says the patrol does not go out in this rain and that it is now

#### Scenario: Solo, a raft too loose to leave
- **GIVEN** exactly one offline player on a patrolled island with their raft at 18 on the beach
- **WHEN** a squall starts
- **THEN** the player says that fires go out and the patrol is in port, and nothing of leaving

#### Scenario: No patrol
- **WHEN** a squall starts on an island with no patrol
- **THEN** the player says no fire will last, and nothing about a patrol

#### Scenario: A sail and nobody watching
- **WHEN** the trade wind starts on an island that offers the way out under sail, the raft has a sail and no patrol would see it leave
- **THEN** the player says that with the sail it is now

#### Scenario: A sail under the patrol's eyes
- **WHEN** the trade wind starts by day on a patrolled island
- **THEN** the player does not say to leave

#### Scenario: Solo, a wind that opens nothing
- **GIVEN** exactly one offline player on an island that offers no way out under sail, with a sail on the raft
- **WHEN** the trade wind starts
- **THEN** the player says nothing of leaving

#### Scenario: Solo, one who can ride the Stream
- **GIVEN** exactly one offline Maestro with a compass and charts, on the last bar, with a sail on the raft
- **WHEN** the trade wind starts
- **THEN** the player says nothing of leaving
