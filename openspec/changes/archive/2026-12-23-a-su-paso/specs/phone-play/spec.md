## ADDED Requirements

### Requirement: An even pace on every phone
A phone SHALL be asked for 60 pictures a second, or for 30: until the game is closed once it has drawn fewer than 50 a second for 8 seconds in a row of play, while "Gastar menos batería" is ticked, and while nobody touches it (`telefono-humilde`). Menus and loads SHALL NOT count. The world SHALL move at the same speed at either. A computer SHALL draw as it did.

#### Scenario: A phone that cannot, alone
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** it draws 33 pictures a second for 10 seconds of play
- **THEN** it is asked for 30, and for no more in that launch

#### Scenario: One long picture
- **WHEN** a landing takes 0.7 seconds on a phone that holds 60
- **THEN** it goes on being asked for 60

### Requirement: A phone that spends less battery
On a phone Comodidad SHALL have a box, "Gastar menos batería", kept with the settings, that asks for 30 pictures a second at once and from every start. On a computer the box SHALL NOT be there.

#### Scenario: Turned on and off
- **WHEN** a player ticks the box and later clears it
- **THEN** the phone is asked for 30 at once, and then for 60 again

### Requirement: Every tap counts on a slow phone
However few pictures a phone draws, two taps on a button of the glass SHALL be two presses for the game: the second one waits until the game has had a whole picture with the button up. A press that is still waiting when its button leaves the glass SHALL do nothing.

#### Scenario: Two quick taps
- **GIVEN** exactly 1 player on a phone that draws 15 pictures a second
- **WHEN** they tap the card's button twice in a third of a second
- **THEN** the card opens and closes
