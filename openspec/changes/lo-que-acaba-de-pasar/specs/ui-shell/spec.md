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
- **THEN** each "(cabían 2)" or "(no cabe)" is whole on its row and neither row starts with "·"

### Requirement: Heat where there is no shade
On an island where no cell gives shade, a player's spoken lines for Calor, a burn and sunstroke SHALL name the water as the way to cool down, and SHALL NOT send them to a roof or to shade, under a norte's grey sky as well. As soon as any cell gives shade the usual lines are said. While the player bleeds their Calor lines name the cut first, and the water only for after it is closed (survival-meters "Heat under a grey sky, and with a wound"). A burn told by night, a plant's burn and one whose cure is in the bag keep their own words (survival-meters "A burn is said"). A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo on the last bar at noon
- **GIVEN** exactly 1 offline player on the last bar, which has no roof
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names the water

#### Scenario: A roof goes up
- **GIVEN** the same player, with a roof now over one cell of the bar
- **WHEN** their Calor rises past 75
- **THEN** one of the usual lines is said

#### Scenario: Solo on the last bar, bleeding
- **GIVEN** exactly 1 offline player on the last bar, which has no roof, with an open cut
- **WHEN** their Calor rises past 50
- **THEN** their character says to see to the cut first, and sends nobody to a roof or to shade

### Requirement: Heat at sea
On a crossing a player's spoken lines for Calor, a burn and sunstroke SHALL NOT send them to a roof, to a tree's shade or into the water, nor ask for anything of the bag, which cannot be used on a crossing; what cures ashore is left for the shore. A burn told by night keeps the night's words ("The body knows where the water is"). Ashore the usual lines are said. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, noon in the middle of a crossing
- **GIVEN** exactly 1 offline player on a raft with no awning, at noon
- **WHEN** their Calor rises past 50
- **THEN** their character says a line of the crossing's own, and none that names a roof, a palm or a coconut

#### Scenario: Solo, burnt at sea
- **GIVEN** the same player, with aloe in the bag or without
- **WHEN** the sun burns them by day
- **THEN** the line asks for nothing out of the bag, and sends them to no shade
