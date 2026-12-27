## ADDED Requirements

### Requirement: A cay already told
What a player says of a cay as they land ("Telling a chain variant") SHALL be said once in a run for each island of the journey: whoever the coast guard sets down again on an island they left does not tell it a second time. A new run, and a joiner, start with nothing told. Solo the same.

#### Scenario: Solo, set down again
- **GIVEN** exactly one player, offline, who told the lighthouse key as they landed and was then caught at sea
- **WHEN** the coast guard sets them down on it
- **THEN** they do not tell it again

### Requirement: One smoke at a time
The remark on the smoke inland SHALL wait 20 s when somebody else's signal fire has been lit on the island, whose own notice comes first, and SHALL be left out on an island where whoever keeps a fire has already called out to the player. The smoke itself is drawn as before. Solo the same.

#### Scenario: Solo, called from the camp
- **GIVEN** exactly one player, offline, whom the rafters' camp has hailed from out of view
- **WHEN** the smoke shows at the view's edge
- **THEN** the player does not remark that there must be people there

### Requirement: The first sight of a creature gives way
A first-sight line of the album SHALL NOT take the place of the hurricane's order over the player, not even one that warns: it waits. One that a danger cut short SHALL be said again only if it had been up for less than half its time, and never once the player has been taken by the guard. The guard's people ashore SHALL count as a warning, like their boat. Solo the same.

#### Scenario: Solo, a crab in the hurricane
- **GIVEN** exactly one player, offline, reading over their head that the hurricane is close and to get under a roof
- **WHEN** they see their first red crab
- **THEN** the order stays its whole time, and the crab's line comes after it

#### Scenario: Solo, caught while reading
- **GIVEN** exactly one player, offline, whose first sight of a soldier was cut short
- **WHEN** that soldier catches them
- **THEN** the line does not come back

## MODIFIED Requirements

### Requirement: Rows that break where a thing ends
When a line of the HUD takes more than one row, a short aside in brackets such as "(cabían 6)" SHALL stay on one row, and no row SHALL start with the dot that parts two things.

#### Scenario: A coconut when hardly thirsty
- **GIVEN** exactly 1 player, offline, with large letters, who drinks a coconut that gives several things
- **WHEN** the notice of what it gave takes two rows
- **THEN** each "(cabían 0)" is whole on its row and neither row starts with "·"
