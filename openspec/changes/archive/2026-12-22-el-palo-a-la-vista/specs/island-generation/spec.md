## ADDED Requirements

### Requirement: Nothing to read under the raft
The ground the raft is drawn over SHALL be the four cells from its site toward the land beside it and the four behind them. On a chain whose raft is tied at the water's edge (the buoy), the raft's site SHALL be one from which that ground holds no cell as far from the water as the signature POI asks for, so the mast is never hidden. The domino box and its clue SHALL never be laid on that ground. The same with exactly 1 player, offline.

#### Scenario: Solo on the buoy
- **GIVEN** one offline player on any run's buoy, with their raft tied on the rim
- **WHEN** they look at the deck
- **THEN** the raft lies clear of the mast and the painted channel shows whole

#### Scenario: Solo by the domino box
- **GIVEN** one offline player on an island that holds the domino box
- **WHEN** the box and its clue are laid
- **THEN** neither is under the raft
