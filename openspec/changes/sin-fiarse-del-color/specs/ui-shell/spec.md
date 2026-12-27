## ADDED Requirements

### Requirement: Nothing is said by a colour alone
Whatever a colour says in a run or in a menu, a shape, a word, a number, a place or a movement SHALL say too, so that whoever cannot tell some colours, or any, plays the same game. A place, a step or a pip that is empty SHALL be hollow and one that is full SHALL be whole. There is no setting for it. With exactly 1 player, offline, the same.

#### Scenario: A solo player who sees no red bleeds
- **GIVEN** one offline player with 60 Salud and a wound that will still take 30
- **WHEN** they look at the Salud row
- **THEN** the half of the fill that is going is hollow, with a row of the fill's own colour over it and under it, and reads as neither full nor empty

#### Scenario: A squad rowing in
- **GIVEN** the landing warning at its second step
- **WHEN** it is seen in greys
- **THEN** two of its pips are whole and two are hollow

### Requirement: The chosen button has a dark line round its ring
What has the focus SHALL have the sun-yellow ring round it and a dark line one pixel wide outside the ring, on paper and on the dark windows. A list that scrolls with the focus SHALL keep both in sight. With exactly 1 player, offline, the same.

#### Scenario: On paper, with a controller
- **GIVEN** a solo player in "Ajustes", which lies on sand-coloured paper
- **WHEN** they go down the page with the controller
- **THEN** each button they reach has the yellow ring between two dark lines

### Requirement: Which arrow is which
The arrow to the raft's site, or to the raft, SHALL carry the raft's small picture beside it, inside the edge the arrows keep to; the arrow to a roof carries none. The false arrow of somebody who sees things carries it as the real one does. Where a window of the HUD is in the picture's way, the arrow goes without it. While a teammate is down, the arrow to them SHALL stay at its large size for as long as they are down when "Reducir destellos" stops its blinking; without it, as before, it blinks. With exactly 1 player, offline, there is only the raft's.

#### Scenario: One friend and the raft, both out of view
- **GIVEN** two players on an island, the raft and the friend out of the first one's view
- **WHEN** the two arrows show
- **THEN** the raft's has the picture of a raft beside it and the friend's has none

#### Scenario: Somebody falls, with fewer flashes
- **GIVEN** three players, "Reducir destellos" on for one of them, and both friends out of their view
- **WHEN** one friend has been down for 20 s
- **THEN** that friend's arrow is still twice the size of the other's, and neither blinks

## MODIFIED Requirements

### Requirement: The map is a chart
The map page SHALL be drawn as a chart: a frame marked off, a rose with north up, the coast in ink where the map knows both the land and the water. Each landmark SHALL be a picture of its own, the same on the chart and in the legend, and no two alike. This player is a red pin with its tip on the ground they stand on, drawn over everything. Each living friend on the island SHALL be a shape of their own, by their place in the party (a square, a disc, a diamond, a triangle), in the colour of their clothes, the one of the crew list, with a dark line round it, on the ground they stand on or beside this player's pin or another friend's mark that would cover it; the legend SHALL show each shape with the friend's name, cut short where it has no room and never the same for two. The cells of one roof SHALL be marked once. When the whole island is known the sea reaches the frame; otherwise what the map does not know is blank paper. Brush, trees and cliffs SHALL each carry a pattern (dots, little crowns, strokes) that anybody can tell from its ground by how light it is, also where only the charts showed them.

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
- **THEN** the brush they have seen is dotted and the dunes are plain

### Requirement: The route's forks
The libreta page's route SHALL mark every fork this peer's player knows. Under a fork stop's miles it lists the short name of every island that stop offers this run (its content file's short name, or its name when it has none), one a line, in the order the stop deals them. The island the party stood on at a stop passed or stands on now, and the heading of the next stop (the stop's first offer while nobody has turned it), are in ink with a tick before their name; every other island listed is faded, with a dot before it. This peer knows the fork of every stop passed and of the next stop (each is told on landing), and every stop that the top of a lookout showed this peer's player while they stood on the lookout's island (the lighthouse's top shows every stop left); its libreta keeps what a lookout showed for the rest of the run. A stop that is not a fork shows its miles alone. The marks fit the route's column in both languages. Local and read-only: nothing is sent and the run does not change. With exactly 1 player, offline, the page is the same.

#### Scenario: Solo reads the next fork
- **GIVEN** one offline player on island 3 of a run whose island 4 offers two islands
- **WHEN** they open the libreta
- **THEN** under stop 4's miles both islands are listed by their short names, the heading in ink and the other faded, and stop 5 shows its miles alone

#### Scenario: Solo climbs the lighthouse
- **GIVEN** one offline player on the lighthouse key at island 4
- **WHEN** they climb its lookout, cross to island 5 and open the libreta
- **THEN** stop 5's fork was marked from the climb on, and on island 5 stop 4 lists the lighthouse in ink and the island not taken faded

#### Scenario: A turned heading
- **GIVEN** a libreta page open on an island with a fork ahead
- **WHEN** a player turns the heading to the other island
- **THEN** the ink moves to the new heading

#### Scenario: Only the players on the island see from the top
- **GIVEN** a host and two clients, one client's player away from the lighthouse key
- **WHEN** the host's player climbs the lookout
- **THEN** the host's and the other client's libretas mark every fork left, and the away client's does not
