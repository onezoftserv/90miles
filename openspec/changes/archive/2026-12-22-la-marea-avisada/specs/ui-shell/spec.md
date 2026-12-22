## MODIFIED Requirements

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and to work on the raft, and at each step the step's line, once (the notice row when they cannot speak). A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint; the tide mark lights a pip per step to come. The norte says nothing there. The same with exactly 1 player, offline.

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
