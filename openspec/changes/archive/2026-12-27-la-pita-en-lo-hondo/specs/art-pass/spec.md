## ADDED Requirements

### Requirement: A float falls where its thrower stands
The float of a line thrown SHALL fall on the same water on every peer: it is measured from where the host has the line thrown, never from where the thrower is drawn. Drawing a cast SHALL end whatever the ground under that place is, deep water included. When a line can be thrown, its time and what bites SHALL NOT change. With exactly 1 player, offline, that place is where the player stands.

#### Scenario: One player by the deep
- **GIVEN** exactly 1 player, offline, on the shore by deep water with the line in hand
- **WHEN** they throw it
- **THEN** the float falls on deep water, one to three tiles out

#### Scenario: Read from over the deep
- **GIVEN** exactly 1 player, offline
- **WHEN** the float's place is asked for from a cell that is deep itself
- **THEN** the answer comes at once: deep water beside it, or a tile below when there is none

#### Scenario: A friend just out of the water
- **GIVEN** a host and a client, and the host's player who comes out of the deep
- **WHEN** they throw the line while the client still draws them over the deep
- **THEN** the client's game goes on, with the float where the host has it
