## ADDED Requirements

### Requirement: A kept run keeps its medidas
A run put down SHALL be kept with its medidas, and going on with it SHALL have them in force before the sky, the bag and the island are made from the file. The file of a run with medidas SHALL be one that a copy of the game which does not know them does not open, so nobody goes on with it without its rules and is paid for them; nor SHALL that copy find in its place an older trip that this one took the place of. A run without any SHALL be kept as before. The party's file follows the same rule, and the lobby that waits to go on with it SHALL name them and let nobody change them. The same for a lone player, offline.

#### Scenario: Solo, the next day
- **GIVEN** one offline player who leaves for later, on island 3, a run with a medida
- **WHEN** they go on with it the next day and land
- **THEN** it was in force all along, and they get the stamp

#### Scenario: Solo, an older copy
- **GIVEN** the same kept run
- **WHEN** a copy of the game that knows kinds of trip and not medidas opens the title
- **THEN** it offers no trip to go on with, also when a normal trip was waiting before this one began, and the file is still there for the newer one

#### Scenario: Solo, the program killed
- **GIVEN** a run with a medida cut by a power cut
- **WHEN** the game opens again
- **THEN** its numbers are the usual ones, and going on with the run brings the medida back
