## MODIFIED Requirements

### Requirement: Patrol cues
Every peer SHALL show three cues. During each boat's 20 s horizon warning, a 17×10 outlined boat in a small window of its own blinks along the top of the HUD, its bow to the view's middle, clear of the screen's edges and of every top window: a lit hull at night, a grey hull by day. While a player's spot meter is above 0, an 11×7 open-eye mark on a dark plate shows over them, drawn by the HUD like the hidden mark, with a bar under it filling with the meter. When an alert starts and ends, the loudhailer's line shows in a call window over the boat, in formal Spanish when the language is Spanish.

#### Scenario: A solo player sees the warning
- **GIVEN** a solo player on the sandbar at night
- **WHEN** the boat starts its horizon warning
- **THEN** a lit boat chip blinks on the HUD horizon band for 20 s and goes when the lap starts

#### Scenario: The chip by day
- **GIVEN** a solo player on the sandbar by day
- **WHEN** the boat starts its horizon warning
- **THEN** the chip is a grey hull 17 px wide and 10 px tall with its outline, and it blinks faster in the last 5 s of the warning

#### Scenario: Solo, between two windows with no room
- **GIVEN** a solo player with the tide's window and the clock's 6 px apart
- **WHEN** the boat's bearing falls on either
- **THEN** its window stands to one side of both and overlaps neither

#### Scenario: The eye opens while lit
- **GIVEN** a host and a client at night
- **WHEN** the client's player has been lit for 1 s
- **THEN** both peers show the plated open eye over that player with its bar half filled, and neither shows it once the meter is back at 0

#### Scenario: A solo player reads the meter
- **GIVEN** a solo player lit by the searchlight
- **WHEN** their spot meter passes three quarters
- **THEN** the bar under their eye is more than three quarters full and has turned to the alarm colour

#### Scenario: The loudhailer speaks
- **GIVEN** a solo player whose language is Spanish
- **WHEN** a boat starts an alert
- **THEN** one of the boat's Spanish alert lines shows in a call window over the boat

### Requirement: The landing warning is drawn on the horizon band
While a squad rows in, the HUD's horizon band SHALL show the patrol's boat chip (the day or night hull, steady, not blinking) at the bearing of the landing cell from the viewing player, slid clear of the top windows as the horizon chip is, with a row of pips under it in the same small window, one per step of the landing warning; the pips for the steps the row has reached are lit and the rest are dim. The mark is gone when the squad is ashore and while a screen is over the run. It has no text.

#### Scenario: Pips count the steps for a solo player
- **GIVEN** one offline player and a squad rowing in 8 tiles east of them
- **WHEN** the row is at 0, 0.36, 0.66 and 0.9
- **THEN** the band shows one more mark, a boat in its right half with four pips under it, and 1, 2, 3 and 4 of them are lit

#### Scenario: Ashore
- **GIVEN** that mark
- **WHEN** the squad steps ashore
- **THEN** the mark is gone
