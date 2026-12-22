## MODIFIED Requirements

### Requirement: Kept files outlive a crash
The profile and the settings SHALL be saved so that a save cut short at any moment leaves either the file before it or the new one readable. A file that is there and can't be read SHALL give way to the newest copy that can. A file that can't be read, or that a newer build wrote, SHALL be set aside whole before a save takes its place. A missing file is a fresh start.

#### Scenario: One player's game dies while saving
- **GIVEN** one offline player with points banked
- **WHEN** the game dies while the profile is being written, and is started again
- **THEN** the points are there, from that save or the one before it

#### Scenario: An older build opens a newer profile
- **GIVEN** a profile written by a newer build
- **WHEN** an older build saves its own
- **THEN** the newer profile is kept whole beside it

## ADDED Requirements

### Requirement: A kept file is whole or known as broken
A saved file SHALL be marked at its start and its end, and one that lost its end is not read; a file from before the marks reads as it is. A save SHALL be read back before it takes the file's place, and one that can't be written leaves the file as it was. The file the launch found SHALL be kept apart from the later saves' backup. What this build does not know in a file SHALL be saved back.

#### Scenario: A solo player's profile is cut short
- **GIVEN** one offline player whose profile was saved with 3 points and then with 5
- **WHEN** the file is cut at any byte before its closing mark, or its end reads as zeros
- **THEN** the game opens with the 3 points and everything else of that save

#### Scenario: The disk is full
- **GIVEN** one offline player with 3 points saved and no room on the disk
- **WHEN** a run ends and its profile can't be written
- **THEN** the summary says it was not saved, and the next launch has the 3 points

#### Scenario: A power cut loses the last seconds
- **GIVEN** a profile from an earlier session, saved twice in this one
- **WHEN** the file and its backup are both unreadable at the next launch
- **THEN** the earlier session's profile is read

#### Scenario: A newer build's section
- **GIVEN** a profile of this version with a section a newer build added
- **WHEN** this build saves it
- **THEN** the section is still there
