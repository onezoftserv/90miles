## ADDED Requirements

### Requirement: The island index condition
A condition of kind `ISLAND_INDEX_AT_LEAST` SHALL hold when the island of the journey the actor's party is on, or left when it is at sea, is the condition's `amount` or a later one (1-based, never less than 1). With no journey known (no session, or no island keeper) it SHALL NOT hold, and `negate` inverts it as for any condition. Solo: it reads the same with one player.

#### Scenario: Solo on the second island
- **GIVEN** one offline player on the second island of the journey
- **WHEN** `ISLAND_INDEX_AT_LEAST` 2 and `ISLAND_INDEX_AT_LEAST` 3 are checked for them
- **THEN** the first holds and the second does not

#### Scenario: No journey
- **GIVEN** a player outside any session
- **WHEN** `ISLAND_INDEX_AT_LEAST` 1 is checked
- **THEN** it does not hold
