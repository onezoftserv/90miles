## ADDED Requirements

### Requirement: The libreta is a notebook
The libreta page SHALL be drawn as a notebook open on its wire: the writing on the left page, the route on the right one, both as wide. A section's heading is underlined, and every heading stands in another ink than what it heads. With large text the writing SHALL be large and keep to its page. The route SHALL run between two shores over a sea that darkens with each act, with an island for each stop, dots for the way ahead and a line for the way sailed, and the party's raft where the party is, ashore or between two stops.

#### Scenario: On island 3, exactly 1 player, offline
- **GIVEN** a solo player on island 3
- **WHEN** the libreta opens
- **THEN** the writing ends before the wire and the route begins after it, the raft stands at "Milla 20", the stops behind are joined by a line and the ones ahead by dots

#### Scenario: Large text
- **GIVEN** a solo player with "Texto grande"
- **WHEN** the libreta opens
- **THEN** every line of the writing is in large letters inside the left page, and the route is as it was

### Requirement: The map is a chart
The map page SHALL be drawn as a chart: a frame marked off, a rose with north up, the coast in ink where the map knows both the land and the water. Each landmark SHALL be a picture of its own, the same on the chart and in the legend, and no two alike. This player and their party are pins with their tip on the ground they stand on, this player's in red. The cells of one roof SHALL be marked once. When the whole island is known the sea reaches the frame; otherwise what the map does not know is blank paper.

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a solo player who has just landed
- **WHEN** they open the map
- **THEN** the ground round them shows with a red pin on it, and the rest of the chart is paper inside its frame

#### Scenario: With the charts
- **GIVEN** a solo player who carries the charts
- **WHEN** they open the map
- **THEN** the sea fills the frame, the island keeps inside it, and its hut is one picture

### Requirement: What lies below is seen
Whatever scrolls SHALL show a bar beside it while it does not fit, wide enough to be seen. The libreta SHALL also say "Más abajo" at its foot while more of the writing lies below, and stop saying it at the end.

#### Scenario: A long libreta, exactly 1 player, offline
- **GIVEN** a libreta with more lines than fit
- **WHEN** it opens, and then the player scrolls to its end
- **THEN** the bar and "Más abajo" show at first, and "Más abajo" is gone at the end
