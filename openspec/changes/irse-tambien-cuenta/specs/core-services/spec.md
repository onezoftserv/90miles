## MODIFIED Requirements

### Requirement: The solo run kept in a file
The game SHALL keep the solo run being played in one file beside the profile, at least every 3 seconds of play and at once when health is lost, a last stand begins, the player is caught or an island is reached. A run that is abandoned SHALL take its file with it at once; one that counts all the same (endings-progression "A run that goes on without its player") SHALL be in the profile first, and its file stays if the profile can't be saved. A run that ends SHALL be in the profile before its file goes: the file goes when the summary is left, and stays if the profile can't be saved, until a new run begins here. A profile that could not be saved SHALL be saved once more when the summary is left, for every player, whether or not the run has a file. Nothing is written to it after the end. A kept run whose end the profile's log already has SHALL be neither offered nor gone on with, and its file goes. A co-op run has its own file, by the same rules (coop-networking "The party's run kept by its host"). A run that another copy of the game is playing SHALL be neither offered nor written over.

#### Scenario: The program dies
- **GIVEN** a solo run, offline, with exactly 1 player, on its third island
- **WHEN** the program is killed and opened again
- **THEN** the title offers the run, on its third island

#### Scenario: A death
- **GIVEN** a solo run with exactly 1 player
- **WHEN** the player dies
- **THEN** no run is offered on the title

#### Scenario: The power goes at the summary
- **GIVEN** a solo player, offline, who has just died, with the summary up
- **WHEN** the computer loses power before the profile is on the disk
- **THEN** the title offers the run as it was last kept
- **WHEN** it loses power after the profile is on the disk
- **THEN** no run is offered, and the run is counted once

#### Scenario: No room on the disk
- **GIVEN** a solo player, offline, who dies with a disk so full that the profile can't be saved
- **WHEN** they leave the summary
- **THEN** the title offers the run as it was last kept
- **WHEN** they make room first and then leave it
- **THEN** the run is in the profile, once, also if the disk was full before the run began and it was never kept
