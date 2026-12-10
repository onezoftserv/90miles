# Spec Delta

## ADDED Requirements

### Requirement: A work radio by day
Each peer SHALL ask the audio service for the work radio's loop while, on that peer: the day phase is one the tuning lists (never the night); a tick of work landed within the tuning's camp reach of a camp thing (a fire, a bench, a build site or a raft) no longer ago than the tuning's linger; and its own player is alive, on the island and within the tuning's far distance of that camp thing. The level SHALL be full within the tuning's near distance and fall to 0 at its far distance. Otherwise the loop SHALL be asked down to 0. The loop SHALL be one made by the repository's own sound tool: no existing song, no station name and no voice. One player's work SHALL count, so this works with exactly one player, offline.

#### Scenario: Building at camp, solo
- **GIVEN** one offline player by day whose work lands a tick beside the bench
- **WHEN** the radio reads the tick
- **THEN** the loop is asked for at its level

#### Scenario: Work away from camp
- **GIVEN** a tick of work further than the camp reach from every camp thing
- **WHEN** the radio reads it
- **THEN** the loop stays at 0

#### Scenario: The work stops
- **GIVEN** the radio playing
- **WHEN** no camp work has landed for longer than the linger
- **THEN** the loop is asked down to 0

#### Scenario: Walking away
- **GIVEN** the radio playing for a player at the camp
- **WHEN** the player is beyond the far distance from it
- **THEN** the loop is asked down to 0 on that peer

### Requirement: The radio is silent at night and under threat
The work radio SHALL be asked down to 0 whatever the work while the day phase is not one the tuning lists, while the peer's danger state (danger-music) is on, and, when the tuning says so, while the peer's patrol layer is above 0. The tuning SHALL NOT be able to list the night phase.

#### Scenario: Night work
- **GIVEN** a player working at camp at night
- **WHEN** the radio reads the tick
- **THEN** the loop stays at 0

#### Scenario: A threat engages
- **GIVEN** the radio playing by day
- **WHEN** the danger state turns on
- **THEN** the loop is asked down to 0, and it is asked for again when the danger state turns off while the work goes on

### Requirement: The radio never changes the simulation
The work radio SHALL read only state the peer already holds, SHALL write nothing to the session or its players, SHALL add no synced property and no RPC, and SHALL NOT be heard by any creature, soldier or boat.

#### Scenario: Same run with and without it
- **GIVEN** the same solo run stepped twice with the same intents, once with the radio and once without
- **WHEN** every frame's simulation state is compared
- **THEN** it is equal on every frame
