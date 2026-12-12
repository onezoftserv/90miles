# Spec Delta

## ADDED Requirements

### Requirement: Landing grace before a squad
On an island reached by a crossing, for the first `landing_squad_grace_s` seconds after its creatures start (60 for the patrol boat), a sight, water or noise alert SHALL land no squad; the boat still locks and searches with its light. Smoke SHALL land a squad at any time. The first island of a run has no grace. A lone player gets the same grace as a party.

#### Scenario: A lone player seen as they wade ashore
- **GIVEN** a run with exactly 1 player, offline, who has just landed on an island reached by a crossing
- **WHEN** the patrol boat sees them on land within the first 60 seconds
- **THEN** no squad is put ashore, and a sighting after those 60 seconds lands one

#### Scenario: Smoke ignores the grace
- **GIVEN** a party that landed less than 60 seconds ago
- **WHEN** the boat sees the smoke of their fire
- **THEN** it puts a squad ashore

#### Scenario: The first island has none
- **GIVEN** a run on its first island
- **WHEN** the boat sees a player on land at any time
- **THEN** it puts a squad ashore as before
