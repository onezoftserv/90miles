## ADDED Requirements

### Requirement: Two copies of the game share the kept files
Copies of the game open on one computer SHALL not undo each other's saves of the profile and the settings. A save SHALL keep what another copy saved since, with this copy's own changes added: ids joined, counts summed, an option to the copy that changed it. A run that two copies played together SHALL count once. A purchase SHALL be checked against the file as it is. A copy that died while saving SHALL not stop another for more than 300 ms.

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
