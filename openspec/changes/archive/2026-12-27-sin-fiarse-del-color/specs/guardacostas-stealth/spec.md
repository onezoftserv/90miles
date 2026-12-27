## MODIFIED Requirements

### Requirement: The landing warning is drawn on the horizon band
While a squad rows in, the HUD's horizon band SHALL show the patrol's boat chip (the day or night hull, steady, not blinking) at the bearing of the landing cell from the viewing player, slid clear of the top windows as the horizon chip is, with a row of pips under it in the same small window, one per step of the landing warning; the pips for the steps the row has reached are whole and lit, and the rest are hollow. The mark is gone when the squad is ashore and while a screen is over the run. It has no text.

#### Scenario: Pips count the steps for a solo player
- **GIVEN** one offline player and a squad rowing in 8 tiles east of them
- **WHEN** the row is at 0, 0.36, 0.66 and 0.9
- **THEN** the band shows one more mark, a boat in its right half with four pips under it, and 1, 2, 3 and 4 of them are lit

#### Scenario: Ashore
- **GIVEN** that mark
- **WHEN** the squad steps ashore
- **THEN** the mark is gone
