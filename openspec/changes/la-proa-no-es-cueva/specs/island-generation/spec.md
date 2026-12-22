## ADDED Requirements

### Requirement: A ship's shade is no cave
An island made from a chain with a ship aground SHALL have no low-tide chamber, no crevice and no tide mark: the shade over rock in her bow is her camp, not a cave. At high tide every cell of her SHALL be the ground it is at low tide, and the walk from her catwalk to the raft site SHALL cross no water. Islands without a ship keep the chamber of their cave. The same with exactly 1 player, on every peer.

#### Scenario: Solo, high tide aboard
- **GIVEN** one offline player on the shipwreck reef of run seeds 10, 13 and 38, where the tide used to flood the bow's door, the camp's floor and the cells between the camp and the passage
- **WHEN** the high tide is in
- **THEN** every cell of the ship is what her plan makes it, and there is a dry way from the catwalk to the raft

#### Scenario: A reef's cave keeps its chamber
- **GIVEN** a reef with a limestone cave
- **WHEN** the high tide is in
- **THEN** its chamber is flooded as before, with its crevice in it
