## ADDED Requirements

### Requirement: Bulkheads stop a step
A player's own step, a drag and a current SHALL stop at a bulkhead cell: the body's feet, a box 10 px wide and 6 px deep, never enter one. A step into a wall at a slant SHALL slide along it. A body that somehow stands in a wall SHALL walk out freely. Every other ground SHALL be walked as before. Every peer SHALL compute the same step from the same ground, so a client's prediction holds at a wall. Nothing thrown, dropped or laid SHALL come to rest in a bulkhead.

#### Scenario: Solo walks into a wall
- **GIVEN** a 1-player run, offline, with the player in the galley
- **WHEN** they hold up against the hull's north side for 2 s
- **THEN** they stand still beside the wall, still in the galley

#### Scenario: Sliding along a wall
- **GIVEN** a player beside a bulkhead
- **WHEN** they walk at a slant into it for 1 s
- **THEN** they move along the wall at that direction's share of their speed and never enter it

### Requirement: Rotten deck plates
A rotten plate SHALL hold a player who crouches or crawls for as long as they like. The host SHALL count the time a player spends upright on rotten plates, in a row, whichever plates they are; the count empties when they crouch or step onto anything else. At `hold_s` (0.6 s) the plate underfoot SHALL give: it becomes a hole into the flooded hold (shallows) for the rest of the stay, the player loses `fall_health` (10) with the cause `fall` and starts bleeding, and they read that the deck gave. So one or two plates can be walked over, and three cannot. A player who is downed, dead, captive or gone SHALL break nothing, nor SHALL a companion or a creature. From the moment they stand upright on a rotten plate the player SHALL hear it creak and see it shake. Bulkheads and sound decks never give.

#### Scenario: Solo falls through the passage
- **GIVEN** a 1-player run, offline, at the passage's sound end, with full health
- **WHEN** they walk straight down it, upright
- **THEN** the third rotten plate gives under them, they have lost 10 health with the cause `fall`, they bleed, and that cell is shallows

#### Scenario: Solo goes on all fours
- **GIVEN** a 1-player run, offline, at the same place
- **WHEN** they cross the passage crouching
- **THEN** they reach the far side with no health lost and every plate whole

#### Scenario: A hole is no dead end
- **GIVEN** every rotten plate of the ship broken
- **WHEN** the cells one player can reach are listed
- **THEN** they are the same as before, the holes included

#### Scenario: A step or two holds
- **GIVEN** a player walking upright over two rotten plates in a row onto sound deck
- **WHEN** they have crossed
- **THEN** both plates are whole
