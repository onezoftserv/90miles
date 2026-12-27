## ADDED Requirements

### Requirement: Your own head waits its turn
While somebody is talking to this peer's own player, or another bubble is over their head, what they would say of their own that is no danger SHALL wait and be said once that is over: a landing line, the weather, that the hurricane passed, the smoke inland, the red tide's smell, a cave's tide, a harmless animal, a meter above its lowest step, a burn, a sting, the water know-how. A line the wait made old SHALL be dropped. Each peer decides for its own screen. Solo, offline, the same.

#### Scenario: Solo, the landing's line behind a talk
- **GIVEN** one offline player who lands on the shipwreck reef and opens a talk before the island's line
- **WHEN** they close it 10 s later
- **THEN** nothing of their own was said over the talk, and the island's line is said then, for its whole time

#### Scenario: Solo, too late to be news
- **GIVEN** the same player, who talks for two minutes
- **WHEN** they close the talk
- **THEN** the landing line is not said

#### Scenario: Solo, the squall came first
- **GIVEN** one offline player whose talk began before the forecast
- **WHEN** the squall falls before they close it
- **THEN** the forecast's line is not said

### Requirement: A danger does not wait for a talk
A danger SHALL be said over a talk, at once: an animal that can hurt, a meter at its lowest step or draining the health, bleeding, poison, a sunstroke, the king tide, the way out of a flooding cave, the last tide, the hurricane's warning and its start, and a hat a squall takes within 15 s. Sounds and the weather window never wait. Solo, offline, the same.

#### Scenario: Solo, thirsty in a talk
- **GIVEN** one offline player with a talk open
- **WHEN** their thirst falls below 50, and later below 25
- **THEN** nothing is said at the first, and the `thirst_25` line is said at once at the second

### Requirement: Each text at its hour
What a player says of the sun, the moon or the shade SHALL be true at the hour and under the sky it is said: a text that can come at any hour names neither as there now, or has other words for the night. The same with exactly 1 player, offline.

#### Scenario: Solo, the still under a grey sky
- **GIVEN** one offline player, thirsty, with a nailon and a plastic jug, under the norte's closed sky
- **WHEN** a minute passes, and then the sun comes out
- **THEN** they say nothing of the still while the sky is shut, and once the sun is out they say how to make water with it, set up in the open

### Requirement: The visions' notice in other words
The notice of whoever starts to see things (`seeing_things`) SHALL have at least six ways, each of which doubts what is seen, and each player's own game SHALL show the first they have not read. The same with exactly 1 player, offline.

#### Scenario: Solo, six bad mushrooms
- **GIVEN** one offline player who sees things six times
- **WHEN** each time the notice shows
- **THEN** its words were not read before

## MODIFIED Requirements

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and to get to the raft, and at each step the step's line, once (the notice row when they cannot speak). At the last step a player whose raft the water floated off with them aboard SHALL say a line for it instead, on the bank and on the buoy: they are aboard and it is time to row, with no choice between the raft and the water. A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint, or with "Marea" alone where the hint and the time would reach under the teammates' window; the tide mark lights a pip per step to come. A step that comes when this peer's player has already left the island is told to nobody: no line and no wave; the last step, which floats a loose raft off with them, is told. The norte says nothing there. The same with exactly 1 player, offline.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window reads "Sube la marea 3:00" and the tide mark lights two pips

#### Scenario: Four on the bar
- **GIVEN** a host and three clients on a final bar, their windows of teammates on show
- **WHEN** the first step floods ring 1
- **THEN** each of them reads "Marea" with all the numbers of the time that is left, clear of the teammates' window

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said

#### Scenario: Solo knows from the landing
- **GIVEN** one offline player landing on the bar or on the buoy
- **WHEN** the picture clears
- **THEN** they say that the tide (or the swell) is rising and to get to the raft (whatever state it is in: the goal row says what it needs, if anything), and the weather window reads "Marea" with the minutes and seconds left of the six

#### Scenario: A step behind the inventory
- **GIVEN** one offline player with the inventory open when a step comes
- **WHEN** they close it
- **THEN** the splash was heard as the step came, and they say its line now, once

#### Scenario: Solo already at sea
- **GIVEN** a solo player who left the bar on the raft after its first step
- **WHEN** the second step takes more of the sand
- **THEN** the player says nothing about it

#### Scenario: Solo, the raft floats off with them
- **GIVEN** a solo player on a final bar whose raft is not yet launched
- **WHEN** the last step takes the sand and the raft floats off with them aboard
- **THEN** they say that the bank is closed and they are aboard, and to row, and not that it is the raft or the water
