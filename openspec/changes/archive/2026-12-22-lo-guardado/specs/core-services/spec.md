## ADDED Requirements

### Requirement: Kept files outlive a crash
The profile and the settings SHALL be saved so that a save cut short at any moment leaves either the file before it or the new one readable. A file that is there and can't be read SHALL give way to the last one that could. A file that can't be read, or that a newer build wrote, SHALL be set aside whole before a save takes its place. A missing file is a fresh start.

#### Scenario: One player's game dies while saving
- **GIVEN** one offline player with points banked
- **WHEN** the game dies while the profile is being written, and is started again
- **THEN** the points are there, from that save or the one before it

#### Scenario: An older build opens a newer profile
- **GIVEN** a profile written by a newer build
- **WHEN** an older build saves its own
- **THEN** the newer profile is kept whole beside it
