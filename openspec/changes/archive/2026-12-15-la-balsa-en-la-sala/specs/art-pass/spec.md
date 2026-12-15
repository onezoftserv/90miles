## ADDED Requirements

### Requirement: The living-room raft's house
The village house that holds the living-room raft SHALL be drawn with the raft's padded end jammed in its door and its tubes in the window while the piece is open, with its front wall down and planks on its floor after the wall, and as drawn after the other two choices, on every peer from the piece's state, by changing the house's own picture only. Both pictures are kitbashed from the fisherman's house in its palette with its outline, 48×48, and pass the art check.

#### Scenario: The house follows the piece
- **GIVEN** the village with the living-room raft open
- **WHEN** the island loads, then the wall is knocked down
- **THEN** the middle house shows the raft in its door, then its wall down

#### Scenario: The pictures pass the art check
- **GIVEN** `casa_pescador_balsa.png` and `casa_pescador_tumbada.png`
- **WHEN** `tools/art/check.py` runs
- **THEN** it reports no problem for either
