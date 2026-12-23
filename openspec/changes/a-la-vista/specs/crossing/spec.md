## ADDED Requirements

### Requirement: The raft in tow is drawn whole
The raft a boat tows SHALL be drawn at the size it has on the beach, the sea coming up to its foot, its front a rope's length behind the stern the boat is drawn with, whichever boat it is, and tied to that stern by the kind of line the fisherman tows with. Drawing only.

#### Scenario: Solo, behind each boat
- **GIVEN** exactly one player, offline, at sea in a boat that tows, with a finished raft
- **WHEN** the crossing is drawn
- **THEN** the raft's hull is as big as on the beach, about 14 px of open water lie between it and the boat, and its deck is above the water
