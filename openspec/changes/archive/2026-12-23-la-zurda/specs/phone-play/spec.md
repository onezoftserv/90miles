## ADDED Requirements

### Requirement: A glass for the left hand
On a phone Comodidad SHALL have a box, "Para zurdos", kept with the settings. While it is ticked the stick SHALL be under the right thumb and the buttons of play under the left one, on the glass at once, clear of the camera hole, of each other and of the bag's row. "Controles" SHALL show that glass. On a computer the box SHALL NOT be there.

#### Scenario: Walking alone with the right thumb
- **GIVEN** exactly 1 player in a run on a phone, with no network, and the box ticked
- **WHEN** they put the right thumb on the stick and push it to the left
- **THEN** the player walks to the left

#### Scenario: Ticked in the middle of a run
- **WHEN** a player ticks the box from the pause menu and goes back to the run
- **THEN** the buttons have changed sides, and clearing it puts them back

#### Scenario: A phone with no bars
- **GIVEN** a phone of 16:9 with the box ticked
- **WHEN** a window with rows opens at the left of the picture
- **THEN** none of its buttons stands on the rows
