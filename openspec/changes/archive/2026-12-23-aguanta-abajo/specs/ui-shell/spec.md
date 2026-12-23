## MODIFIED Requirements

### Requirement: Spoken water lines
A player SHALL say, in the meter lines' bubble, a "swimming tires" line the first time in a run that they swim off an island with nothing to stand on, land or shallows, within three tiles (never on a crossing), and a "winded" line when they become winded in the water, again only after they had their breath back. The lines are handwritten data in the meter voices' dialogue (states `swim_first` and `winded`) and are said like the meter lines: not while down, hidden or already speaking. With exactly 1 player, offline, the player says them over themself.

#### Scenario: Solo, the first swim
- **GIVEN** a solo run, offline, with exactly 1 player who has not swum yet
- **WHEN** they swim more than three tiles from the land and its shallows
- **THEN** a "swimming tires" line shows over them, and swimming again later says nothing more

#### Scenario: Solo, beside the beach
- **GIVEN** one offline player who has not said the line yet
- **WHEN** they swim two tiles from the sand, or from water they can stand in
- **THEN** nothing is said until they swim farther out
