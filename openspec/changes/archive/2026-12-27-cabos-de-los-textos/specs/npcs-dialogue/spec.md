## ADDED Requirements

### Requirement: A kept run remembers what is still to be called out
A hunger that a companion kept to itself because the guard was ashore SHALL come back with a kept run as still to be called out, and SHALL be called out once, if it is still there. A run kept before this SHALL go on as it did.

#### Scenario: Solo, put away before the shout
- **GIVEN** exactly one player, offline, whose companion got hungry with a squad on the beach, and who left for the next island before it could say so
- **WHEN** the run is left for later and gone on with
- **THEN** the companion calls out its hunger, once
