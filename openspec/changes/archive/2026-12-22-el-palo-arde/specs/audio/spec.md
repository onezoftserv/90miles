# audio delta

## ADDED Requirements

### Requirement: The sail is heard
On the crossing it rides, each peer SHALL play, placed from the mast: `sail_cloth` when the sail is set or furled, `sail_rip` when it is torn off its yard, by the blow or by a bolt, and the crackle of a fire about every second while it burns. A bolt that falls in the sea SHALL splash from where it falls. The first sight of a crossing only seeds, so a joiner hears nothing old. `sail_rip` SHALL have words for the written sounds. With exactly 1 player, offline, it is the same, and sound never changes the simulation.

#### Scenario: Solo, the sail is worked
- **GIVEN** one offline player on a raft with its sail set
- **WHEN** they furl it
- **THEN** `sail_cloth` is played once

#### Scenario: Solo, a bolt takes the sail
- **GIVEN** one offline player on a raft whose sail is set when the first bolt falls
- **WHEN** it burns
- **THEN** `sail_rip` is played once, and the crackle again and again until the flames are out
