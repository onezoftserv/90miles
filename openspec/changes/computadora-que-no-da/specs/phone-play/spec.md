## MODIFIED Requirements

### Requirement: An even pace on every phone
A phone SHALL be asked for 60 pictures a second, or for 30: until the game is closed once it has drawn fewer than 50 a second for 8 seconds in a row of play, while "Gastar menos batería" is ticked, and while nobody touches it (`telefono-humilde`). Menus and loads SHALL NOT count. The world SHALL move at the same speed at either. A computer SHALL be asked for as many as it was.

#### Scenario: A phone that cannot, alone
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** it draws 33 pictures a second for 10 seconds of play
- **THEN** it is asked for 30, and for no more in that launch

#### Scenario: One long picture
- **WHEN** a landing takes 0.7 seconds on a phone that holds 60
- **THEN** it goes on being asked for 60

### Requirement: A phone at 30 works half as often
While a phone is asked for 30 pictures a second, its world SHALL take 30 steps a second of twice the length, at the same speed and by the same rules, alone and with friends. While the night runs fast it SHALL take as many as the night needs. What only tells the player something and waits for no button SHALL be brought up to date at least every second picture, with no time lost. A computer SHALL step as it did, and look as it did unless it is slow (`computadora-que-no-da`).

#### Scenario: Alone on a slow phone
- **GIVEN** exactly 1 player in a run on a phone that draws 30, with no network
- **WHEN** they walk east for a second
- **THEN** they are as far as they would be at 60, and the world has taken 30 steps

#### Scenario: Joined to a friend's computer
- **WHEN** a player on a phone that draws 30 walks east for a second
- **THEN** the host is told 60 steps of a sixtieth of a second, as by a computer, and their figure walks as evenly

#### Scenario: A phone that hosts
- **WHEN** a phone that draws 30 hosts a friend on a computer
- **THEN** its animals and its player are drawn there at the pace they walked, by a time that counts 60 steps a second

#### Scenario: Asleep, alone
- **GIVEN** exactly 1 player who sleeps on a phone that draws 30
- **WHEN** the night runs at its fastest
- **THEN** no step of the world is longer than a tenth of a second of its own time
