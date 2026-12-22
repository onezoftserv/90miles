## ADDED Requirements

### Requirement: A place is told
The first time ever that a player on their feet comes within 6 tiles of a place that stands on the island and has words of its own, the libreta's card SHALL show that player the place's name over those words, in the player's language. The place told SHALL be kept in that install's profile and never told again, on that run or a later one. It SHALL wait while another page is on the card, and SHALL NOT be told on an island whose variant has broken that place. Every standing place SHALL have a name and words that fit the card whole in Spanish and in English. It SHALL be local to each player: nothing is sent and nothing in the simulation reads it. With exactly 1 player, offline, it SHALL be the same.

#### Scenario: Solo, the quarry the first time
- **WHEN** a player alone comes near the rocky key's quarry for the first time ever
- **THEN** the card shows "La cantera" and its words, and the profile keeps it

#### Scenario: Told already
- **WHEN** that player comes near a quarry again, on this run or another
- **THEN** nothing is shown for it

#### Scenario: A page is being read
- **WHEN** the island's own line is on the card as the player comes near
- **THEN** the place waits until the card is free

#### Scenario: The well without a rope
- **WHEN** a player comes near the well of the dark lighthouse
- **THEN** the well is not told there
