## ADDED Requirements

### Requirement: Back from a call
A phone that was away from a friend's game for 8 s or more SHALL join it again by itself, once, into the same body if it still waits, and SHALL say how it goes. One that was away for less SHALL go on with the same connection. Pulling down the notices SHALL NOT count as leaving.

#### Scenario: A minute away
- **WHEN** a friend's phone comes back after a minute
- **THEN** it is in the run again with nothing pressed

#### Scenario: The host has closed the game meanwhile
- **WHEN** it cannot get in
- **THEN** the join screen says so, with the address written, and nothing is tried again by itself
