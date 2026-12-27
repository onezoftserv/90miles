## ADDED Requirements

### Requirement: Nothing is said by a colour alone
Whatever a colour says in a run or in a menu, a shape, a word, a number, a place or a movement SHALL say too, so that whoever cannot tell some colours, or any, plays the same game. A place, a step or a cell that is empty SHALL be hollow where a full one is whole, or stand at least 3:1 from it in how light it is. There is no setting for it. With exactly 1 player, offline, the same.

#### Scenario: A solo player who sees no red bleeds
- **GIVEN** one offline player with 60 Salud and a wound that will still take 30
- **WHEN** they look at the Salud row
- **THEN** the half of the fill that is going is hollow, with a row of the fill's own colour over it and under it, and reads as neither full nor empty

#### Scenario: A squad rowing in
- **GIVEN** the landing warning at its second step
- **WHEN** it is seen in greys
- **THEN** two of its pips are whole and two are hollow

### Requirement: The chosen button has a dark line round its ring
What has the focus, a note of the libreta too, SHALL have the sun-yellow ring round it and a dark line one pixel wide outside the ring, on paper and on the dark windows. A list that scrolls with the focus SHALL keep both in sight. With exactly 1 player, offline, the same.

#### Scenario: The last row of a list
- **GIVEN** a solo player in "Lo visto", whose list is longer than its window
- **WHEN** they go down to its last row
- **THEN** the ring and its dark line are whole on every side of it

#### Scenario: On paper, with a controller
- **GIVEN** a solo player in "Ajustes", which lies on sand-coloured paper
- **WHEN** they go down the page with the controller
- **THEN** each button they reach has the yellow ring with a dark line round it

### Requirement: Which arrow is which
The arrow to the raft's site, or to the raft, SHALL carry the raft's small picture beside it, on its inner side and inside the edge the arrows keep to; the arrow to a roof, or to another way off that the goal is about, carries the flag of the goal's row. The arrow that stands over a roof in view carries none. Where a window of the HUD or somebody's words are in the picture's way, the arrow goes without it, and a lone friend's arrow then says the start of their name. The false arrow of somebody who sees things carries what the real one would, and nothing where the real one would have nothing. While a teammate is down, the arrow to them SHALL stay at its large size for as long as they are down when "Reducir destellos" stops its blinking; without it, as before, it blinks. With exactly 1 player, offline, there is only the raft's.

#### Scenario: One friend and the raft, both out of view
- **GIVEN** two players on an island, the raft and the friend out of the first one's view
- **WHEN** the two arrows show
- **THEN** the raft's has the picture of a raft beside it and the friend's has none

#### Scenario: The roof and the friend
- **GIVEN** two players with the hurricane near, the goal's roof and the friend both out of the first one's view
- **WHEN** the two arrows show
- **THEN** the roof's has the goal's flag beside it and the friend's has none

#### Scenario: Words where the picture goes
- **GIVEN** a solo player who sees things, with a bubble where the picture of an arrow would be
- **WHEN** the true arrow or the false one points there
- **THEN** neither has a picture

#### Scenario: Somebody falls, with fewer flashes
- **GIVEN** three players, "Reducir destellos" on for one of them, and both friends out of their view
- **WHEN** one friend has been down for 20 s
- **THEN** that friend's arrow is still twice the size of the other's, and neither blinks

## MODIFIED Requirements

### Requirement: The map is a chart
The map page SHALL be drawn as a chart: a frame marked off, a rose with north up, the coast in ink where the map knows both the land and the water. Each landmark SHALL be a picture of its own, the same on the chart and in the legend, and no two alike. This player is a red pin with its tip on the ground they stand on, drawn over everything. Each living friend on the island SHALL be a shape of their own, by their place in the party (a square, a disc, a diamond, a triangle), in the colour of their clothes, the one of the crew list, with a dark line round it, on the ground they stand on or beside this player's pin or another friend's mark that would cover it; the legend SHALL show each shape with the friend's name, cut short where it has no room and never the same for two. The cells of one roof SHALL be marked once. When the whole island is known the sea reaches the frame; otherwise what the map does not know is blank paper. Brush, trees and cliffs SHALL each carry a pattern (dots, little crowns, strokes) that anybody can tell from its ground by how light it is, also where only the charts showed them; every clump of them SHALL show at least one stroke, however small it is and however small a cell is drawn.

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

### Requirement: Death moment
When a player goes down or dies in front of a peer, that peer SHALL lower its Efectos, Ambiente and Música buses, under the levels the player gave them, by the tuning's amount for the fall and the hold and then bring them back; the Master bus (the volume setting) is not touched, and the buses are put back when the run's HUD goes. For a teammate who went down, a "go get them" cue SHALL run for the tuning's time: their off-screen pointer is drawn larger, through the teammate pointers' own emphasis (with "Reducir destellos" on, for as long as they are down: "Which arrow is which"), and while they are in view a chevron in the alert colour is drawn over them (bobbing; steady with reduce flashes on), over whatever is written there (a speech bubble, the interact prompt, a window of the HUD) and never on it while there is room above. The cue ends when they stand or die. In co-op the local player's view SHALL rest on their own body for the tuning's time after they die before they watch a teammate; a body that died while its player was away is watched from at once. The moment has no word, no count and no joke (what a player on the ground reads to get up is the goal row's, "A player on the ground is told what gets them up"). Solo there is no teammate: the duck is the same, no cue is drawn, and the death goes to the run summary as before.

#### Scenario: A solo death ducks the mix
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player dies
- **THEN** the Efectos bus drops to the duck level, holds, and is back at 0 dB after the hold and the fade, and no cue is drawn

#### Scenario: Go get them
- **GIVEN** two players, one of them the local player
- **WHEN** the other goes down
- **THEN** the cue runs for them, their pointer is emphasised while they are out of view, and the local view is not held

#### Scenario: The cue ends
- **GIVEN** a cue running for a downed teammate
- **WHEN** they stand up, or the cue's time passes
- **THEN** the cue is over and their pointer is drawn at its own size, unless they are still down and "Reducir destellos" is on

#### Scenario: The view rests first
- **GIVEN** two players in co-op
- **WHEN** the local player dies
- **THEN** the view stays on their own body for the hold, and then follows the teammate

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host player goes down on the host
- **THEN** the client's buses duck and the client's HUD runs the cue for the host player

#### Scenario: The mark keeps off the words
- **GIVEN** a downed teammate in view beside the local player, whose speech bubble stands where the chevron would
- **WHEN** the cue runs
- **THEN** the chevron is drawn over the bubble and touches no word of it
