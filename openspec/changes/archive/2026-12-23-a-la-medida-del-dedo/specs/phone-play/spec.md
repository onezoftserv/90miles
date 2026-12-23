## ADDED Requirements

### Requirement: Menus for a finger
On a phone a menu SHALL be read in the large letters, and whatever is pressed in it SHALL be at least 32 pixels of the picture high and wide, with none over another. Nothing in a menu SHALL be cut or off the picture, in Spanish or in English. On a computer the same windows SHALL stay as their scenes draw them.

#### Scenario: Alone, from the name to the run
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** they write their name, press "Jugar solo", tap an oficio and tap it again
- **THEN** the run starts, and each tap was on something at least 32 pixels high

#### Scenario: A computer
- **WHEN** the oficio window opens on Windows
- **THEN** its place, its size, its letters and its buttons are the ones they were

### Requirement: More than fits scrolls under a finger
A window with more than fits SHALL scroll under a finger, wherever in it the finger starts, and SHALL show that there is more. Its way out SHALL be in sight without scrolling.

#### Scenario: A list longer than the picture
- **GIVEN** a player with every keepsake in Recuerdos
- **WHEN** a finger lands on one and moves up
- **THEN** the list follows it and nothing is chosen, and the points' boosts come into sight

#### Scenario: A row half in sight
- **WHEN** a finger taps the part that shows of a row cut by the list's edge
- **THEN** that row is chosen and the list has not moved

#### Scenario: Stopping the list
- **WHEN** a finger lands on a list that is still gliding
- **THEN** the list stops, and no keepsake is chosen and no point is spent

### Requirement: Back off the menus
On a phone with a bar at each side the glass's back button SHALL be off the picture while a menu is open. On one with no bars it SHALL NOT be shown over a menu, whose own way out and the phone's back gesture do the same.

#### Scenario: A phone with no bars
- **GIVEN** a screen of 1920×1080
- **WHEN** the lobby is open
- **THEN** no button of the glass covers any part of it, and the phone's back gesture leaves it
