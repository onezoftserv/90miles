## MODIFIED Requirements

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") this peer's own player SHALL say on landing that the tide is rising and to get to the raft, and at each step the step's line, once (the notice row when they cannot speak). A step under a screen or in the dark breaks its wave then and is told after it, as the tide then stands. The weather window counts the time the ground has left, with the step's hint; the tide mark lights a pip per step to come. A step that comes when this peer's player has already left the island is told to nobody: no line and no wave; the last step, which floats a loose raft off with them, is told. The norte says nothing there. The same with exactly 1 player, offline.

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
- **THEN** they say that the tide (or the swell) is rising and to get to the raft (whatever state it is in: the goal row says what it needs, if anything), and the weather window reads "Marea" with the minutes and seconds left of the six

#### Scenario: A step behind the inventory
- **GIVEN** one offline player with the inventory open when a step comes
- **WHEN** they close it
- **THEN** the splash was heard as the step came, and they say its line now, once

#### Scenario: Solo already at sea
- **GIVEN** a solo player who left the bar on the raft after its first step
- **WHEN** the second step takes more of the sand
- **THEN** the player says nothing about it

### Requirement: Ánimo mark
The meters window's Ánimo row SHALL keep the label "Ánimo" whatever the shown player's state, adding no row. The shown player's mark is the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, or the mourning word while a death holds Ánimo under its ceiling, and none otherwise; the words come from `animo_tuning.tres` and `duelo_tuning.tres`. When the local player's own mark comes or changes to another word, the notice row SHALL say it once as news ("Ánimo: Bajón"); for forced visions, which the sun, a mushroom or the rum bring with Ánimo as high as it goes, it says what they do instead ("'Tás viendo visiones: no to' lo que ves 'tá ahí."); a mark that lifts says nothing, a language changed during the run is no other mark, and a watched teammate's mark is not said. The row SHALL show while that player is hallucinating even when morale is at rest. A solo player's HUD shows the same.

#### Scenario: Solo label
- **GIVEN** one offline player's HUD
- **WHEN** morale is 40, then 10, then 100
- **THEN** the Ánimo row's label reads "Ánimo" each time, and the mark is "Bajón", "Hundío" and none

#### Scenario: Solo mark on the notice row
- **GIVEN** one offline player's run HUD, the notice row empty
- **WHEN** morale drops to 40
- **THEN** the notice row reads "Ánimo: Bajón" as news, and the Ánimo row still reads "Ánimo"

#### Scenario: Forced visions at rest
- **GIVEN** one offline player at morale 100 whose Ánimo row is hidden
- **WHEN** visions are forced
- **THEN** the row shows reading "Ánimo", the notice row reads "'Tás viendo visiones: no to' lo que ves 'tá ahí.", and the window has gained that row and no other

#### Scenario: Solo, another language in low spirits
- **GIVEN** one offline player at morale 40 whose notice row said "Ánimo: Bajón"
- **WHEN** they pick English in the pause menu and close it
- **THEN** the mark is "Low" and the notice row says nothing of it again

### Requirement: A language changed during a run reaches the screen at once
When the language is changed from a run's pause menu, the HUD's lines, the selected item's line, the objective and every row of the pause menu, the skills' levels included, SHALL be in the new language at once, with no need to move, pick anything, open the menu again or close it: at sea the crossing's strip and its line too, the companions, the storm and a boss by name, the libreta's card with the pages that wait behind it, and the quick-chat wheel. Whatever people, boxes, trades, set pieces and the capture's scene say from then on SHALL be in the new language. What was already said (a notice, a bubble, a note), and a notice that already waits its turn on the row, SHALL keep the words it was written in. The same with exactly 1 player, offline.

#### Scenario: Solo, from Spanish to English
- **GIVEN** exactly one player offline with the pause menu open in Spanish
- **WHEN** they pick English in the settings
- **THEN** the menu's levels, the objective and the line of what is in their hand read in English

#### Scenario: Solo, at sea
- **GIVEN** exactly one player offline on a crossing, with "¡Amárrate, que ahí viene!" on the sea's row and the game paused
- **WHEN** they pick English in the settings
- **THEN** the row reads "Tie down, here it comes!" with the menu still open

#### Scenario: Solo, on the first page
- **GIVEN** exactly one player offline on their first run, with the promise on the libreta's card and "Cómo se juega" waiting behind it
- **WHEN** they pick English in the settings
- **THEN** the promise reads in English at once, and the page after it is "How to play"

#### Scenario: Solo, Ramón afterwards
- **GIVEN** exactly one player offline who changed Spanish for English in the middle of a run
- **WHEN** they talk to Ramón
- **THEN** he answers in English, and what he trades is listed in English
