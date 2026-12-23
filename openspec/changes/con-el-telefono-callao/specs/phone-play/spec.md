## ADDED Requirements

### Requirement: A phone with its sound off writes what is heard
While a phone's media volume is at zero, a run SHALL write what is heard as "Escribir en pantalla lo que suena" does, with a first row that says why, in Spanish and in English, and SHALL stop when the volume is up. Once a player has ticked or unticked that box, the box alone SHALL decide. In "Sonido" the box SHALL be ticked while sounds are being written, also when the volume changes with that window open. On a computer they SHALL be written only with the box ticked.

#### Scenario: On the bus
- **GIVEN** exactly 1 player on a phone whose volume is at zero, on its first launch
- **WHEN** a dog barks to their left
- **THEN** the screen has "Teléfono callao" and, under it, "Ladrido" with an arrow to the left

#### Scenario: Not wanted
- **GIVEN** that player
- **WHEN** they untick the box in Sonido
- **THEN** no sound is written again until they tick it, whatever the phone's volume

#### Scenario: Volume up
- **WHEN** the phone's volume goes up in a run
- **THEN** within three seconds nothing is written

### Requirement: Written sounds clear of the thumbs
On a phone's glass, what is heard SHALL be written at the edge of the picture on the walking thumb's side, clear of the stick at rest, of every button and of the bag's row, for right and left hands, at any text size. While a list or a talk is open over the run, it SHALL be written at the left under that window, clear of the buttons that are on the glass then. With a gamepad or keys in hand, and on a computer, it SHALL be in the lower left corner.

#### Scenario: No bars, one player
- **GIVEN** exactly 1 player on a 16:9 phone with large letters
- **WHEN** two sounds are written
- **THEN** both can be read with the thumb on the stick

#### Scenario: A patrol while crafting
- **GIVEN** exactly 1 player on a silent 16:9 phone with the crafting list open
- **WHEN** a patrol's motor and a dog are heard
- **THEN** both are written between the list and the bag, for either hand
