## MODIFIED Requirements

### Requirement: Arrival scatter
Each route SHALL name an arrival scatter in tiles, a minimum and a maximum (default 0–5). The host SHALL pick each arriving rider's landing cell; every peer lands them there. Default-scatter riders land on the landing cells as before. Each rider of a wider route lands, in the order of their seats, on a reachable, unfurnished beach cell within its range from every rider already placed, rolled from the run seed. With exactly 1 player, the player lands on the first landing cell.

#### Scenario: Three board riders land apart
- **GIVEN** 3 riders who end a board crossing whose route scatters 10–20 tiles
- **WHEN** they arrive
- **THEN** each stands on a beach cell 10–20 tiles from each of the others, the same cell on every peer

#### Scenario: Solo board rider lands on the first landing cell
- **GIVEN** a 1-player run whose rider ends a board crossing
- **WHEN** the player arrives
- **THEN** the player stands on the next island's first landing cell

#### Scenario: Same seed, same landing
- **GIVEN** the same run seed, island and riders
- **WHEN** the host picks the landing twice
- **THEN** both picks hold the same cells

#### Scenario: A raft party and a board rider
- **GIVEN** 2 riders who crossed by raft and 1 who crossed by board, in one landing
- **WHEN** they arrive
- **THEN** the raft riders stand on the landing cells, and the board rider on a beach cell 10–20 tiles from both
