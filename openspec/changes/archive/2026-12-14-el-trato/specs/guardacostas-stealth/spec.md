## MODIFIED Requirements

### Requirement: Release at the next island
When the check passes, the party SHALL land on the next island its current island leads to, on the landing cells within 5 tiles of each other, keeping every item and meter, with no vessel beached. Downed players taken along stand at 30 health. That island counts as reached. When no island follows the current one (the journey's last island), the party SHALL instead be set down on the current island's landing cells, keeping every item and meter, with the island's patrol standing off as after any capture, and the run goes on; a second capture on that visit is el-acta's. The same holds for every outcome that releases the party (Marisol's, the letter's). With 1 player, they land alone on the first landing cell.

#### Scenario: A solo player released from the sandbar
- **GIVEN** a solo Médico with morale 65 captured on the sandbar, holding a lighter and 3 rope
- **WHEN** the check passes
- **THEN** they stand on the coast cay's first landing cell holding the lighter and the 3 rope, and the raft build site is empty

#### Scenario: Released from the last island
- **GIVEN** a solo Médico with morale 65 captured on the coast cay, the last island of a two-island journey, holding a lighter
- **WHEN** the check passes
- **THEN** they stand on the coast cay's first landing cell still holding the lighter, the run goes on with no run summary, and the coast cay's patrol is in port

#### Scenario: The letter on the last island
- **GIVEN** a solo player with no background carrying Caridad's letter, captured on the last island of the journey
- **WHEN** Rodríguez lets the party go
- **THEN** the player stands on that island's first landing cell with the letter, and the run goes on
