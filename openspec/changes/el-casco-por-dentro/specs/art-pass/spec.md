## ADDED Requirements

### Requirement: The ship drawn
The freighter SHALL be drawn as one ship over the cells she takes: rusted decks under the players, and her sides and bulkheads standing in rows that players pass behind and before by where their feet are. Her upper decks are gone, so every room is seen from above. Her south side carries the painted-over slogan, and a blue tarp hangs over the camp. A rotten plate SHALL look rusted through before anyone steps on it, and a broken one SHALL show the water under it. Her drawing never changes the simulation and comes from the same plan as her ground, so what looks like a wall is one.

#### Scenario: The drawing follows the ground
- **GIVEN** the shipwreck reef built for a 1-player run
- **WHEN** the ship's look is made
- **THEN** it lies on the plan's first cell, has one wall piece for each row of the plan with a bulkhead, and one rotten plate for each rotten cell

#### Scenario: A plate gives
- **GIVEN** the same ship
- **WHEN** a plate breaks
- **THEN** that plate's piece shows a hole and the others do not change
