## MODIFIED Requirements

### Requirement: Whose arrow it is
While two or more living teammates are on the local player's island, the pointer of each one who is out of view and on their feet SHALL carry the start of their name (8 glyphs at most, data, and more only where that is the start of another friend's name too) beside it, in the colour of their square in the crew list lightened to read over the ground; where that would touch a HUD window it carries the first letter instead, and where that would too, nothing. Arrows so near each other that a name of one would touch another's arrow or name SHALL each carry the first letter, so one friend's name never reads as the name of all. Where two friends' first letters are the same, each carries as many as tell them apart, or their number where the names are the same (coop-networking "Names aboard are told apart"); capitals and accents tell nobody apart. Every arrow is placed before any name. With one teammate the pointer carries no name while they stand, unless the site's arrow shows without its picture ("Which arrow is which"). With exactly 1 player, offline, nothing is drawn.

#### Scenario: Three friends the same way
- **GIVEN** four players on one island and three of them far to the east of the host's view
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with its own friend's name in that friend's colour, and no name or arrow touches another

#### Scenario: Three friends side by side
- **GIVEN** the same three far to the south, their arrows in a row at the foot of the view
- **WHEN** the host's HUD refreshes
- **THEN** each arrow has its own friend's first letter in that friend's colour

#### Scenario: Two players
- **GIVEN** a host and one client on the island, the client out of view and standing, and the raft's arrow with its picture
- **WHEN** the host's HUD refreshes
- **THEN** the arrow has no name

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** the raft site is out of view
- **THEN** only the raft's arrow shows, with no name

#### Scenario: Three names with one beginning
- **GIVEN** Yuni, Yoel and Yanet far to the south of the host's view, side by side
- **WHEN** the host's HUD refreshes
- **THEN** their arrows read "Yu", "Yo" and "Ya"

### Requirement: Off-screen teammate pointers
While a living teammate on the local player's island has their centre outside the view, the local player's HUD SHALL draw one small arrow pointing at them, where the line from the view's centre to them crosses the frame (8,96) to (632,300), in one of eight directions, tinted so it is told apart from the raft-site arrow. A downed teammate's arrow SHALL be in the alert colour, blink (steady with reduce flashes on) and carry their name beside it. Each peer draws its own pointers from the positions and states it already has; nothing is sent and the simulation never changes. Solo there is no teammate and no companion with a body in the world, so nothing is shown; the rule for a companion who falls behind is added when companions exist.

#### Scenario: Solo shows nothing
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player walks until the raft site is out of view
- **THEN** no teammate pointer is drawn and the raft-site arrow shows as before

#### Scenario: A teammate walks off
- **GIVEN** a host and a client standing together
- **WHEN** the client's player is moved far to the east of the host's view, with the raft in view
- **THEN** the host's HUD shows one arrow on the frame pointing east at them, with no name, and none for the host's own player

#### Scenario: A downed teammate
- **GIVEN** a teammate out of view
- **WHEN** they go down
- **THEN** their arrow is marked downed and their name is drawn beside it, inside the frame and off the arrow

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host's player is far to the west of the client's view and goes down
- **THEN** the client's HUD shows an arrow pointing west with the host's name

### Requirement: Which arrow is which
The arrow to the raft's site, or to the raft, SHALL carry the raft's small picture beside it, on its inner side and inside the edge the arrows keep to; the arrow to a roof, or to another way off that the goal is about, carries the flag of the goal's row. The arrow that stands over a roof in view carries none. Where a window of the HUD or somebody's words are in the picture's way, the arrow goes without it. While the site's arrow has no picture, for that or because it stands over a roof in view, a lone friend's arrow says the start of their name. The false arrow of somebody who sees things carries what the real one would, and nothing where the real one would have nothing. While a teammate is down, the arrow to them SHALL stay at its large size for as long as they are down when "Reducir destellos" stops its blinking; without it, as before, it blinks. With exactly 1 player, offline, there is only the raft's.

#### Scenario: One friend and the raft, both out of view
- **GIVEN** two players on an island, the raft and the friend out of the first one's view
- **WHEN** the two arrows show
- **THEN** the raft's has the picture of a raft beside it and the friend's has none

#### Scenario: The roof and the friend
- **GIVEN** two players with the hurricane near, the goal's roof and the friend both out of the first one's view
- **WHEN** the two arrows show
- **THEN** the roof's has the goal's flag beside it and the friend's has none

#### Scenario: The roof in view and the friend out of it
- **GIVEN** two players on their feet with the hurricane near, the goal's roof in the first one's view and the friend out of it
- **WHEN** the two arrows show
- **THEN** the roof's has no picture and the friend's says the start of their name

#### Scenario: Words where the picture goes
- **GIVEN** a solo player who sees things, with a bubble where the picture of an arrow would be
- **WHEN** the true arrow or the false one points there
- **THEN** neither has a picture

#### Scenario: Somebody falls, with fewer flashes
- **GIVEN** three players, "Reducir destellos" on for one of them, and both friends out of their view
- **WHEN** one friend has been down for 20 s
- **THEN** that friend's arrow is still twice the size of the other's, and neither blinks

### Requirement: The map is a chart
The map page SHALL be drawn as a chart: a frame marked off, a rose with north up, the coast in ink where the map knows both the land and the water. Each landmark SHALL be a picture of its own, the same on the chart and in the legend, and no two alike. This player is a red pin with its tip on the ground they stand on, drawn over everything. Each living friend on the island SHALL be a shape of their own, by their place in the party (a square, a disc, a diamond, a triangle), in the colour of their clothes, the one of the crew list, with a dark line round it, on the ground they stand on or beside this player's pin or another friend's mark that would cover it; the legend SHALL show each shape with the friend's name, cut short where it has no room and never the same for two. The cells of one roof SHALL be marked once. When the whole island is known the sea reaches the frame; otherwise what the map does not know is blank paper. Brush, trees, cliffs and the water one stands up in SHALL each carry a pattern (dots, little crowns, strokes, short lines that lie down) that anybody can tell from its ground by how light it is, also where only the charts showed them; every clump of them SHALL show at least one stroke, however small it is and however small a cell is drawn.

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a solo player who has just landed
- **WHEN** they open the map
- **THEN** the ground round them shows with a red pin on it, and the rest of the chart is paper inside its frame

#### Scenario: With the charts
- **GIVEN** a solo player who carries the charts
- **WHEN** they open the map
- **THEN** the sea fills the frame, the island keeps inside it, and its hut is one picture

#### Scenario: Three friends on the island
- **GIVEN** a player with three friends on the island, one of them on the same spot
- **WHEN** they open the map
- **THEN** it shows their red pin whole and three marks of three shapes and colours, none over another, and the legend names the three

#### Scenario: Where to hide, without green
- **GIVEN** a solo player, offline, who cannot tell green from brown, on an island with patches of brush among the dunes
- **WHEN** they open the map
- **THEN** the brush they have seen is dotted, a bush of one cell too, and the dunes are plain

#### Scenario: Where to wade, whatever the eyes
- **GIVEN** a solo player, offline, who cannot tell one blue from another, with the charts of an island
- **WHEN** they open the map
- **THEN** the shallows round it have short lines and the water where one swims has none
