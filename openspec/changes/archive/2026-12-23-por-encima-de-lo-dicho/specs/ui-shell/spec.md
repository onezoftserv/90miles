## MODIFIED Requirements

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and to work on the raft, and at each step the step's line, once (the notice row when they cannot speak). A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint; the tide mark lights a pip per step to come. A step that comes when this peer's player has already left the island is told to nobody: no line and no wave; the last step, which floats a loose raft off with them, is told. The norte says nothing there. The same with exactly 1 player, offline.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window reads "Sube la marea 3:00" and the tide mark lights two pips

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said

#### Scenario: Solo knows from the landing
- **GIVEN** one offline player landing on the bar or on the buoy
- **WHEN** the picture clears
- **THEN** they say that the tide (or the swell) is rising and to get to work on the raft, and the weather window reads "Marea" with the minutes and seconds left of the six

#### Scenario: A step behind the inventory
- **GIVEN** one offline player with the inventory open when a step comes
- **WHEN** they close it
- **THEN** the splash was heard as the step came, and they say its line now, once

#### Scenario: Solo already at sea
- **GIVEN** a solo player who left the bar on the raft after its first step
- **WHEN** the second step takes more of the sand
- **THEN** the player says nothing about it

### Requirement: Fade around travel
This peer's own launch, the end of its own crossing and every island load (the next island, a restart after a capture, a release) SHALL fade to black and back; a crossing's end and the island loaded after it are one fade. The line the libreta writes for the island reached SHALL read on the covered screen under its day and mile header, in rows as even as its words allow, and the libreta card still shows it afterwards; an island that writes no line (island 1, an island restarted) holds only the short time, and a note about someone met is never a loading line. The island is loaded, the players are landed and the clock runs exactly as with no fade: in the same frame, on the same cells, with the same meters.

#### Scenario: Solo travel
- **GIVEN** one offline player whose crossing from the sandbar ends
- **WHEN** the coast cay loads
- **THEN** the fade to black that the crossing's end started is still the one running, it shows the libreta's line for island 2 under "Día 1 · Milla 20", and the screen is clear 0.4 + 1.5 + 0.4 s after it began

#### Scenario: The game does not wait
- **GIVEN** the same solo crossing's end run three times: with the fade stepped by hand, running, and stuck covered
- **WHEN** the island has loaded and 30 ticks pass
- **THEN** the island loaded in the same frame each time, the player stands on the same cell with the same health, energy and thirst, the tree is not paused and the clock ran the same

#### Scenario: Solo launch
- **GIVEN** one offline player at their raft
- **WHEN** the raft launches
- **THEN** the crossing already runs, the screen fades to black with no line and is clear 0.95 s later

#### Scenario: No word alone on the last row
- **GIVEN** a solo landing whose line takes a row and one word more
- **WHEN** it reads on the covered screen
- **THEN** its two rows are about as long as each other
