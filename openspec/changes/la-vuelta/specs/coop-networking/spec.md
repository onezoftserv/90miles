## ADDED Requirements

### Requirement: A dropped player's time is real time
A player whose connection drops while resting, in a bed or at the dominoes SHALL get up at once on the host, so the faster night stops and their countdown runs in ordinary seconds. A dropped player SHALL NOT be given a seat at the dominoes. Solo is unchanged: the lone player is never dropped.

#### Scenario: Dropped in the night
- **GIVEN** a host and a client both asleep, the night running fast
- **WHEN** the client's connection drops
- **THEN** the client's player is awake, the host's sleeps on at the ordinary pace, and the client has its 90 s to come back

#### Scenario: Solo sleeps on
- **GIVEN** one offline player asleep
- **WHEN** the night passes
- **THEN** it runs at the faster pace as before

### Requirement: A companion's rider who rejoins is the same rider
When a player rejoins under a new peer id, every peer SHALL hold them as the rider of each companion they sail with, so the companion is drawn beside them, lands with them and counts as arrived at the end.

#### Scenario: Rejoined at sea
- **GIVEN** a client alone at sea with Papo
- **WHEN** they drop, rejoin and land
- **THEN** Papo lands beside them, alive
