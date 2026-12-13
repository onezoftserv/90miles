## ADDED Requirements

### Requirement: The notice row ranks its lines
Every line the notice row shows SHALL have a rank: a refusal (the answer to the player's own press) above an alert (the raid's warning and its wave, the squall forecast, a found route's hint, the capture's confiscation, a raft the landing took apart, the boatman leaving, a worn hat a squall is about to take or took) above news (a práctica level-up, a recipe learned, the promise, the domino, Ánimo's mark). A line ranked below the one on show SHALL wait in one slot and show, for its own time, when the row comes free; a line ranked at or above it SHALL show at once, and a lower line it covers that is still up SHALL wait in the slot instead. A line of equal rank replaces the one on show, which is dropped. The slot holds one line, the newer of two of the same rank, and a lower line never pushes a higher one out of it. A line that has waited 8 s is dropped. The resting line (the selected item's effect line) shows only when no line is on show. Solo the same.

#### Scenario: News waits behind an alert
- **GIVEN** a solo player's notice row showing the squall forecast
- **WHEN** a práctica level-up arrives
- **THEN** the forecast stays on show, and the level-up shows after it ends, for its own time

#### Scenario: A refusal over an alert
- **GIVEN** a solo player's notice row showing an alert with 3 s left
- **WHEN** a press is refused
- **THEN** the refusal shows at once, and the alert comes back after it for the 3 s it had left

#### Scenario: The raid warning keeps news back
- **GIVEN** a solo player on an island whose raid stands gathered at its nest, the warning on the row
- **WHEN** a level-up arrives and 3 s pass
- **THEN** the warning stays on the row the whole time
