## MODIFIED Requirements

### Requirement: The boss bar sits under the HUD's rows
The bar a bodied boss shows near it SHALL be drawn right below the clock, journey and objective rows, so it never covers them; while a card of the libreta, a note or a paper being read is up under those rows, it SHALL stand under that one. It gives way to a card, and to every other piece that comes there, in whole-pixel steps over about a quarter of a second, and goes back up the same way once the card is gone. Its line SHALL fit one line of the small font. Speech bubbles, the interact prompt and the other marks over the world SHALL keep clear of it, and of the hurricane's bar, as they do of the HUD's windows.

#### Scenario: Solo, near el tigre
- **GIVEN** a 1-player run on island 5 within 18 tiles of el tigre, offline
- **WHEN** the boss bar shows
- **THEN** its window starts below the objective row, and "Milla 50 de 90" and the objective stay readable

#### Scenario: A tall card
- **GIVEN** a 1-player run in the hurricane, offline, and a libreta card of four lines on show
- **WHEN** the storm's bar is drawn
- **THEN** its window is under the card, and goes back up under the rows when the card leaves

#### Scenario: Reading under a roof
- **GIVEN** a 1-player run in the hurricane, offline, and a found page open in the player's hands
- **WHEN** the storm's bar is drawn
- **THEN** its window is under the page, none of whose words it covers, and goes back up when the page is put away

#### Scenario: Solo, a card comes and goes
- **GIVEN** a 1-player run, offline, a boss's bar on show under the rows
- **WHEN** a card of the libreta comes, and later leaves
- **THEN** the bar goes down to its place under the card in steps within 0.3 s, and starts back up when nothing of the card is drawn any more
