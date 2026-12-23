## ADDED Requirements

### Requirement: The first screen does not wait for the sounds
- Opening the sound bank SHALL read no sound file. The bank SHALL name each file by its path, and a check SHALL fail for an entry that holds one.
- As it starts, the game SHALL begin to read the bank's files on a thread of their own, the title's tune first, then the buttons' sounds, and the endings' music last. The game's own thread SHALL only take over what was read. Nothing else that is made in the background, as the next islands are, SHALL hold the reading up.
- A sound asked for before its file was read SHALL be read then and heard at once. Of a sound with several takes only the one that plays is read. Asking a loop for silence SHALL read nothing.
- When the game closes, the one file being read SHALL be waited for and no more are read.
- It SHALL be the same with exactly one offline player, and nothing in the simulation changes.

#### Scenario: Solo, a press in the first moment
- **GIVEN** the title has just come up and no sound file was read yet
- **WHEN** the player presses a button
- **THEN** its press is heard in that same frame

#### Scenario: Solo, a kept run on the title
- **GIVEN** a kept run whose islands are being made in the background while the title shows
- **WHEN** the reading goes on
- **THEN** every file is in memory without waiting for those islands

#### Scenario: Solo, a run starts
- **GIVEN** the title has shown for a few seconds
- **WHEN** the player goes ashore
- **THEN** every sound of the bank is in memory, and none is read as it plays

#### Scenario: The old way of adding a sound
- **GIVEN** an entry written with a held stream
- **WHEN** the verification checks run
- **THEN** they fail and say how an entry names its file
