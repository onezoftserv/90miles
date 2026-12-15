## ADDED Requirements

### Requirement: Nothing is built on tidal ground
The sand the low tide uncovers (the tide band) SHALL refuse every build site and ground craft at every hour. On a run with the king tide, the sandbar's flood ground SHALL refuse them too for the whole run. Other runs SHALL build there freely.

#### Scenario: A lone player at low tide
- **GIVEN** one offline player on the sandbar at low tide, the band uncovered
- **WHEN** they try to make a fire on the band
- **THEN** it is refused, and the dry beach beside the band still takes it

#### Scenario: A king-tide run
- **GIVEN** a solo run with the king tide, on the sandbar before midday
- **WHEN** the player tries to build on ground the flood will cover
- **THEN** it is refused

### Requirement: The king tide on the creatures' grids
The creatures' grids SHALL take the king tide's cells as water while it is in and as the island's ground once it goes out. A creature left on a cell it cannot use SHALL be moved to the nearest one it can, as with the tide band.

#### Scenario: The flood comes in
- **GIVEN** a king-tide run's sandbar with the creatures' grids bound
- **WHEN** the king tide comes in and then goes out at dusk
- **THEN** the grids hold its cells as shallows, then as dry ground again

### Requirement: The king tide stays on its own island
Only an island whose layout the king tide covers SHALL have flood ground, even while the run's king-tide flag is still set.

#### Scenario: The next island
- **GIVEN** a solo run with the king tide, its flag still set as the coast cay is laid out at midday
- **WHEN** the coast cay's tide is made
- **THEN** it has no flood ground and does not flood
