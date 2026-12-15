## ADDED Requirements

### Requirement: Drift trap
A drift-trap creature SHALL drift through water only, within its leash of where it spawned, sting a player in the water who touches it, then rest for its retreat time; a strike SHALL push it away and a bare-handed strike SHALL sting the striker.

#### Scenario: A touch in the water
- **WHEN** a player standing in the shallows comes within 0.6 tiles of a man o' war
- **THEN** the player takes its damage and is stung, and it rests 6 s without stinging again

#### Scenario: From the sand
- **WHEN** a player stands on the beach beside it
- **THEN** it does not sting

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand strikes it
- **THEN** it is pushed away and the striker is stung

#### Scenario: Solo
- **WHEN** one player offline lands on reef island 3 of run seed 1
- **THEN** men o' war drift in its shallows
