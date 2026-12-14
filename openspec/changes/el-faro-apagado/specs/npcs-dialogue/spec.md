# Spec Delta

## ADDED Requirements

### Requirement: An NPC a chain variant leaves out
An NPC that an island's chain variant lists as absent SHALL not stand on that island, whatever its spawn rules say: no peer places it, nobody can talk to it there, and nothing it gives on a talk (its quests, favours, lessons or gifts) starts there. On the chain's standard island it stands by its rules as before, and the variant changes nothing about it on any other island. With exactly 1 player, offline, the same holds.

#### Scenario: Caridad is not at the dark lighthouse
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island's NPCs are placed
- **THEN** Caridad is not placed and no peer shows her

#### Scenario: Caridad keeps the standard lighthouse
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island's NPCs are placed
- **THEN** Caridad stands by the keeper's house as before

#### Scenario: A client sees nobody in the house
- **GIVEN** a host and a client on the dark lighthouse
- **WHEN** the host places the island's NPCs
- **THEN** neither peer shows Caridad
