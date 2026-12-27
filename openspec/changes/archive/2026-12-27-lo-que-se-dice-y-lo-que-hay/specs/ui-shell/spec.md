## ADDED Requirements

### Requirement: No water on the last island
On the journey's last island, the objective row of whoever is to stand a friend up with nothing for it in the bag SHALL say that there is no water there, with the friend's name and seconds, and not send them to look for some. On every other island it reads as before. With exactly 1 player, offline, it never shows.

#### Scenario: A friend down on the last cay
- **GIVEN** two players on the journey's last island, one downed with 40 s left and the other with an empty bag
- **WHEN** the goal row is read
- **THEN** it says that there is no water here for them, and the seconds

#### Scenario: With a cup in the bag
- **GIVEN** the same two with water in the bag of the one standing
- **WHEN** the goal row is read
- **THEN** it says to give it to them

### Requirement: A way shown late
A landing line that names the way to a place, or tells of a far one, and that waited for a talk, a bubble or a screen to end SHALL go unsaid if the player has come to the place meanwhile or, when its words hold one fixed way, has gone 9 tiles from the landing. One that did not wait SHALL be said. Solo, offline, the same.

#### Scenario: Solo, there before the words
- **GIVEN** exactly one player, offline, reading a page as the landing line comes due
- **WHEN** they stand at the place it speaks of as they put the page away
- **THEN** the line is not said

### Requirement: A burn in the rain
What the player says ashore of a sun burn while it rains SHALL not say that the sun is on them, in at least three ways, each of which names the aloe. On an island where no cell gives shade the lines of "Heat where there is no shade" are said instead. Solo, offline, the same.

#### Scenario: Solo, burnt and then soaked
- **GIVEN** exactly one player, offline, with a sun burn on a beach in a squall
- **WHEN** they speak of it
- **THEN** they name the aloe and the rain, and no sun overhead
