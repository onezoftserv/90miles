## ADDED Requirements

### Requirement: Who is at sea is asked of the crossings
Asking which crossing a player rides, or which are under way, SHALL go through the crossings alone and never through the other nodes of the session. The answer SHALL be the same: the session's own crossings, with a plan, not ended, oldest first.

#### Scenario: Alone at sea (1 player)
- **WHEN** the only player rides a crossing under way
- **THEN** that crossing is the answer for them, and for no other peer or session

#### Scenario: The crossing is over (1 player)
- **WHEN** the crossing ends or is freed
- **THEN** nobody rides it any more
