## ADDED Requirements

### Requirement: The bottle in other words
The line this peer's libreta keeps for a bottle found (`BottleTuning.libreta_found`) SHALL have at least three ways in Spanish and English, each of at most 125 characters and each saying to look for a pole on the next island. The way written SHALL be one this install's player has not read, the first of them first, and once all were read the one read longest ago.

#### Scenario: Solo, three runs with a bottle
- **GIVEN** exactly one offline player who finds a bottle in three runs in a row
- **WHEN** each note is closed
- **THEN** the three libretas tell it in three different ways
