## ADDED Requirements

### Requirement: What was read stays read
A run left for later SHALL keep the lines its player has read or said until then, those of the stay on the island it begins again included, so what is said after going on is what they have not read. This changes words only: what was gained on the island is still not kept ("Going on undoes nothing"). A run kept by an older version goes on with the lines it had on arrival. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, thirsty before and after
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines on an island
- **WHEN** they leave the run for later, go on with it, and get thirsty again
- **THEN** they say the third

## MODIFIED Requirements

### Requirement: Two copies of the game share the kept files
Copies of the game open on one computer SHALL not undo each other's saves of the profile and the settings. A save SHALL keep what another copy saved since, with this copy's own changes added: ids joined (the lines read, in the order they were last read), counts summed, an option to the copy that changed it. A run that two copies played together SHALL count once. A purchase SHALL be checked against the file as it is. A copy that died while saving SHALL not stop another for more than 300 ms.

#### Scenario: Two solo runs at once
- **GIVEN** one player with 4 runs and 5 points, and a solo run going in each of two windows
- **WHEN** one ends on island 2 and the other on island 3
- **THEN** the profile has 6 runs and 10 points, both runs in the log and every creature either saw

#### Scenario: Host and client on one computer
- **GIVEN** the same profile and one co-op run played by two windows
- **WHEN** it ends on island 3 and both save at the same moment
- **THEN** the profile has 5 runs and 8 points, and the log has the run once

#### Scenario: Options changed in two windows
- **GIVEN** two windows open
- **WHEN** one lowers the volume and the other then changes the player's name
- **THEN** the next launch has both

#### Scenario: A line read again in one window
- **GIVEN** a profile that has read lines A and B, open in two windows
- **WHEN** one window reads C and saves, and the other reads A again and saves
- **THEN** the profile has them in the order B, C, A
