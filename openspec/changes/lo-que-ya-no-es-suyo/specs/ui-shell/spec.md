## MODIFIED Requirements

### Requirement: Sounds in writing
The "Sonido" window SHALL have "Escribir en pantalla lo que suena", off on a fresh install, saved and applied at once, on this computer only. While it is on, a window of the run's HUD, in the lower left corner on a computer, SHALL name each sound that has words as it is heard, with an arrow on the side it comes from when it comes from one, for 2.5 s, or for as long as its danger takes to come ("A bolt's warning goes as the bolt falls"). The same sound heard again SHALL keep its row. A looping warning SHALL stay written while it is heard, and another loop SHALL be written as it starts to be heard, or as soon as a row is free for it. The window SHALL hold three rows, or two of large letters, and on a phone under an open list as many as fit there; a new sound takes the place of the one that would go first, warnings that go on SHALL leave a row for the rest, and what warns of something about to fall SHALL give its row to no other sound. It SHALL stay clear of the strip and the notice row, and hide while a screen covers the run. A sound too far to be heard is not written, and the game's own volume changes nothing. On a phone, where that window stands and when it writes without the box are phone-play's ("A phone with its sound off writes what is heard", "Written sounds clear of the thumbs"). It never changes the simulation.

#### Scenario: A bark to the left
- **GIVEN** exactly 1 player, offline, with the option on and the volume at 0 %
- **WHEN** a dog barks to their left
- **THEN** the corner shows "Ladrido" with an arrow to the left, and it goes after 2.5 s

#### Scenario: A patrol's motor
- **GIVEN** the option on
- **WHEN** a patrol's motor is heard for a minute and fades
- **THEN** "Motor: patrulla" stays for that minute and goes soon after

#### Scenario: Two motors and a clap of thunder
- **GIVEN** two warnings that stay on show, with Normal letters and no list open
- **WHEN** it thunders
- **THEN** all three are written

#### Scenario: Off
- **GIVEN** a fresh install on a computer, or on a phone whose volume is up
- **WHEN** a run is played
- **THEN** no sound is written

#### Scenario: Solo, a bolt in a full window
- **GIVEN** exactly 1 player, offline, with the option on and large letters, so two rows
- **WHEN** a gust is heard, half a second later a bolt is called, and right after it thunders
- **THEN** "Viene un rayo" stays until the bolt falls, and the gust's row is the one that goes
