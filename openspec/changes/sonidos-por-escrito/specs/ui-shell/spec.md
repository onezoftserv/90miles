## ADDED Requirements

### Requirement: Sounds in writing
The "Sonido" window SHALL have "Escribir en pantalla lo que suena", off on a fresh install, saved and applied at once, on this computer only. While it is on, a window in the lower left corner of the run's HUD SHALL name each sound that has words as it is heard, with an arrow on the side it comes from when it comes from one, for 2.5 s. The same sound heard again SHALL keep its row. A looping warning SHALL stay written while it is heard, and another loop SHALL be written as it starts to be heard. The window SHALL hold three rows, or two of large letters; a new sound takes the place of the one that would go first, and warnings SHALL leave a row for the rest. It SHALL stay clear of the strip and the notice row, and hide while a screen covers the run. A sound too far to be heard is not written, and the volume changes nothing. It never changes the simulation.

#### Scenario: A bark to the left
- **GIVEN** exactly 1 player, offline, with the option on and the volume at 0 %
- **WHEN** a dog barks to their left
- **THEN** the corner shows "Ladrido" with an arrow to the left, and it goes after 2.5 s

#### Scenario: A patrol's motor
- **GIVEN** the option on
- **WHEN** a patrol's motor is heard for a minute and fades
- **THEN** "Motor: patrulla" stays for that minute and goes soon after

#### Scenario: Two motors and a clap of thunder
- **GIVEN** two warnings that stay on show
- **WHEN** it thunders
- **THEN** all three are written

#### Scenario: Off
- **GIVEN** a fresh install
- **WHEN** a run is played
- **THEN** no sound is written
