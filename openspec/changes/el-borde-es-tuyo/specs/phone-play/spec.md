## ADDED Requirements

### Requirement: The screen's edges are the game's while it is played
On a phone whose "back" is a slide from the edge, the game SHALL ask for both side edges of the screen while a player plays on the glass, and SHALL give them back in a menu, in a window, on the title and with a gamepad or keyboard in hand.

#### Scenario: Alone, walking from the edge
- **GIVEN** exactly 1 player in a run on such a phone, with no network
- **WHEN** they slide a thumb in from the edge by the stick, twice in a row
- **THEN** they walk and no menu opens

#### Scenario: In the menu
- **GIVEN** the pause menu open
- **WHEN** they slide in from the edge until the phone takes it as "back"
- **THEN** the menu closes
