## ADDED Requirements

### Requirement: The solo run kept in a file
The game SHALL keep the solo run being played in one file beside the profile, at least every 3 seconds of play and at once when health is lost, a last stand begins, the player is caught or an island is reached. The file SHALL go when the run ends or is abandoned. A co-op run is not kept. A run that another copy of the game is playing SHALL be neither offered nor written over.

#### Scenario: The program dies
- **GIVEN** a solo run, offline, with exactly 1 player, on its third island
- **WHEN** the program is killed and opened again
- **THEN** the title offers the run, on its third island

#### Scenario: A death
- **GIVEN** a solo run with exactly 1 player
- **WHEN** the player dies
- **THEN** no run is offered on the title

### Requirement: Going on undoes nothing
A run gone on with SHALL begin its island again from the shore. Of what the player brought to the island, only what they still have SHALL come back; health, thirst, hunger, energy and Ánimo SHALL be the lower of the arrival's and the last ones. Wounds, deaths of companions, a capture, the day and the hour SHALL stay as they were. What was gained on the island SHALL not be kept.

#### Scenario: A bad stay
- **GIVEN** a solo player who landed with 80 health, 2 coconuts and 3 ropes
- **WHEN** they eat a coconut, fall to 30 health, find a rope, close the game and go on
- **THEN** they stand on the same island's shore with 30 health, 1 coconut and 3 ropes, no earlier than when they closed it

#### Scenario: Put down, not lost
- **GIVEN** a solo player who brought 3 ropes and laid them on the ground
- **WHEN** they close the game and go on
- **THEN** the 3 ropes are in the bag

#### Scenario: Caught
- **GIVEN** a solo player whom a patrol has just caught
- **WHEN** they close the game and go on
- **THEN** the capture goes on
