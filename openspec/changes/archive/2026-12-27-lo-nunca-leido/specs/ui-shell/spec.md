## MODIFIED Requirements

### Requirement: Free hands ashore are told a job
While the local player stands on an island, free and awake, and the goal row leaves them nothing to do (the others bring what is missing; another hand mends or works the raft; the launch waits for the dark; or the ready raft waits for a teammate who is away from it), the notice row SHALL name one job after a quiet spell, then another after a pause (both data). In order: a drink for the thirstiest teammate, when the player carries one and they do not; then drinks for the trip, a spare plank and rope once the raft is built, food, and watching the patrol boat, each player beginning one further on by their place in the party; then, with the raft ready, a fire on the shore, far from it, to draw the guard; the fishing line, for whoever has one, and never under a red tide, when what bites makes them sick; and a coconut thrown to a friend to bat. A drink is what gives at least `drink_gain` (10) of thirst once it has taken back what it takes, so neither sea water, rum nor beer is one. A job already covered by what the party carries is skipped. Each is said once an island. Nothing is said over another line, an open paper or a screen, while a raid comes or while soldiers are ashore. It changes nothing in the run. With exactly 1 player, offline, the jobs that take a friend are never named.

#### Scenario: Four friends, the raft in the making
- **GIVEN** four players and a raft site that has everything
- **WHEN** a quiet spell passes
- **THEN** the first reads only the goal row, and each of the others a job

#### Scenario: Somebody has work
- **GIVEN** a player whose goal row asks for wood
- **THEN** no job is named, however long they stand

#### Scenario: A thirsty friend
- **GIVEN** Papo's thirst at 20 with nothing to drink, and Yuni with free hands and a coconut
- **THEN** Yuni's next job is to take Papo something to drink

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, by day with the raft built and a patrol boat out
- **WHEN** they wait on their feet
- **THEN** they read, one after another, of drinks, spares and food, and never of a friend, a lookout or the decoy fire

#### Scenario: Solo, a red tide
- **GIVEN** exactly 1 player, offline, with a fishing line, waiting for the dark on a cay under a red tide
- **WHEN** they wait on their feet
- **THEN** they read of drinks and spares, and nothing sends them to fish

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and that it is time to get off the island, and at each step the step's line, once (the notice row when they cannot speak). At the last step a player whose raft the water floated off with them aboard SHALL say a line for it instead, on the bank and on the buoy: they are aboard and it is time to row, with no choice between the raft and the water. A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint, or with "Marea" alone where the hint and the time would reach under the teammates' window; the tide mark lights a pip per step to come. A step that comes when this peer's player has already left the island (for one who died, when the friend they watch has: "The clocks of the shore on show") is told to nobody: no line and no wave; the last step, which floats a loose raft off with them, is told. The norte says nothing there. The same with exactly 1 player, offline.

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
- **THEN** they say that the tide (or the swell) is rising and that it is time to get off the island, naming no raft (the goal row says what the raft needs, if anything), and the weather window reads "Marea" with the minutes and seconds left of the six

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

## ADDED Requirements

### Requirement: The last island's landing words name no raft
What a player says on landing on the last island, the bar or the buoy, SHALL say that the sea is rising and that it is time to get off it, and SHALL NOT send them to a raft: a run can land there with no raft standing, only the pieces of one. The same with exactly 1 player, offline.

#### Scenario: Solo, on the bar
- **GIVEN** exactly 1 player, offline, landing on the last bar
- **WHEN** the landing line is said
- **THEN** it ends "A salir de aquí, que se lo traga."
