## ADDED Requirements

### Requirement: A set piece that reports the party
A set piece's `ALERT_PATROL` effect SHALL bring the patrol sooner by the informer's means: every patrol boat of the island that is away comes to the start of its approach now, and an island whose patrol roll left it without a boat gets the boats its own patrol rule names. From there the patrol's own loop, light, triggers and squad do the rest. Every player on the island reads that someone reported them. One player offline: the same.

#### Scenario: Reported on an empty cay
- **GIVEN** a solo run on a village whose patrol roll left it no boat, the dice set so the wall's report fires
- **WHEN** the player knocks the living-room raft's wall down
- **THEN** the island has the boats of its patrol rule at the start of their approach, and the report line shows

#### Scenario: The wall's noise is an ordinary noise
- **GIVEN** a boat in sight 15 tiles from the house
- **WHEN** the wall comes down
- **THEN** the boat raises a noise alert at the house
