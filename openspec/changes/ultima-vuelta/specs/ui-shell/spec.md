## ADDED Requirements

### Requirement: A language changed during a run reaches the screen at once
When the language is changed from a run's pause menu, the HUD's lines, the selected item's line, the objective and every row of the pause menu, the skills' levels included, SHALL be in the new language at once, with no need to move, pick anything, open the menu again or close it: at sea the crossing's strip and its line too, the companions, the storm and a boss by name, the libreta's card with the pages that wait behind it, and the quick-chat wheel. Whatever people, boxes, trades, set pieces and the capture's scene say from then on SHALL be in the new language. What was already said (a notice, a bubble, a note) SHALL keep the words it was said in. The same with exactly 1 player, offline.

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

### Requirement: The logbook fills its page
The logbook of Recuerdos SHALL list the last seven runs, or as many as there are when they are fewer. Beside the keepsakes, where a long cause of death takes two rows, the oldest SHALL be left out so that every line shown is whole; where the page scrolls all seven show. The same with exactly 1 player, offline.

#### Scenario: Solo, ten runs
- **GIVEN** exactly one player with ten runs in their profile, each told in one row
- **WHEN** they open the logbook
- **THEN** the seven newest are listed, newest first, and none is cut

### Requirement: The picture always fits its window
Whatever word of the window's size is lost on the way to the engine, the picture SHALL be at the largest whole scale the window it is in allows within a second, in a paused game too, with no touch of the player's, and a line of it SHALL be left for a fault report. A window that was mended SHALL still not go under 640x360. The same with exactly 1 player, offline.

#### Scenario: The whole screen opens on a busy computer
- **GIVEN** a game kept on the whole screen of 1920x1080, and the last change of size as it opens lost, so the picture is fitted to 1920x1056
- **WHEN** the title has been on the screen for a second
- **THEN** the picture is three times the view and reaches the four edges

#### Scenario: Solo, the whole screen from the pause menu
- **GIVEN** exactly one player offline who switches the whole screen on from the paused game's settings, and the last change of size lost
- **WHEN** a second has gone by, the menu still open
- **THEN** the picture reaches the edges there too

## MODIFIED Requirements

### Requirement: Who sleeps is seen
While this peer's own player rests with their eyes closed, a picture SHALL stand over the lines of "Eyes closed": every member of the party who rests, this player first, sat asleep in their own look and pinta at twice the size they have on the island. By the picture's people SHALL stand the fire when this player sleeps by one, a roof of palm leaves on two posts, over all of them, in a siesta or a wait for the dark in the shade, or the family's bed with its net down, which holds its sleepers, for whoever lies in it. Under them SHALL run the day's strip of the clock, its marker at the hour now. The "z" SHALL rise from this player's head. The fire, the breath and the "z" SHALL keep their own pace however fast the rest makes the world run. Nothing of the island outside SHALL be told by it. Somebody who lies down or gets up SHALL come into it or leave it at once. One offline player sees themselves.

#### Scenario: One player by their fire
- **GIVEN** one offline player who lies down at night by a lit fire
- **WHEN** their eyes are closed
- **THEN** they see their own figure asleep beside a burning fire, and the strip's marker goes along the night

#### Scenario: A friend lies down too
- **GIVEN** three players, one of them asleep by a fire
- **WHEN** a second one lies down
- **THEN** the sleeper sees both, one on each side of the fire, and "2 de 3 durmiendo. Falta" with the third one's name

#### Scenario: Solo, a siesta
- **GIVEN** exactly one offline player who lies down in the shade by day
- **WHEN** their eyes are closed
- **THEN** they see their own figure asleep under a roof, with no fire and no palm
