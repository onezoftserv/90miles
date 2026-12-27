## ADDED Requirements

### Requirement: The run bot makes room for a raft part
When the raft lacks a part, or is too loose to set out and lacks what mends it, and every pick-up of that that the run bot knows of was left because its bag was full, the bot SHALL put something down, never its knife, a line or a jug, and fetch the nearest. The idle policy SHALL NOT. With exactly 1 player, offline, the same holds.

#### Scenario: Rope left with a full bag
- **GIVEN** a careful bot alone, offline, whose raft lacks rope, with a full bag
- **WHEN** the only rope on the island could not be taken for want of room
- **THEN** the bot puts something down and takes the rope

#### Scenario: A raft too loose to set out
- **GIVEN** a careful bot alone, offline, with a full bag, whose raft the game refuses to launch
- **WHEN** the only rope on the island could not be taken for want of room
- **THEN** the bot puts something down and takes the rope
