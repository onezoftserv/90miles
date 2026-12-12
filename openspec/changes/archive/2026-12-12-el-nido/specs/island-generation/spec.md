# Spec Delta

## ADDED Requirements

### Requirement: A rolled route's carrier chance
When an island's route roll picks a non-guaranteed row of its chain whose `chance` is under 1, the generator SHALL roll that chance with dice of its own, seeded by the island's route seed and the route id, so the picks themselves never move; when it fails the route SHALL NOT be offered and the roll SHALL go on among the rows left until the island's rolled count. A row with a chance of 1 is always offered when picked. Solo alternative: none needed; the raft row stays guaranteed.

#### Scenario: The ghost net is there 70% of the time
- **GIVEN** a chain of the raft (guaranteed), the turtle (chance 0.7) and the swim, rolling two routes, with the turtle picked first
- **WHEN** 400 islands are rolled
- **THEN** about 70% offer the raft and the turtle, and every other one offers the raft and the swim
