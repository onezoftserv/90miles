## ADDED Requirements

### Requirement: A phone holds only the music it plays
- On a phone, a score (a loop on Música) SHALL be read as it is asked for, SHALL be heard in that same frame, and SHALL leave the memory 30 seconds after the last player of it is gone (while a solo run is paused they do not run): not while it goes out and not while a higher turn has the word. Asked for again within those seconds it SHALL not be read again.
- The title's tune SHALL still be the first file read, and SHALL leave the memory as the others do once a run has begun.
- The scores that come with no warning (a danger, the patrol, the boss: a turn of 5 or more) and every sound that is no score SHALL be in memory from the title on, and stay.
- What a phone is SHALL be asked of the machine, and not of what is in the player's hands.
- On a computer nothing SHALL leave the memory.
- It SHALL be the same with exactly one offline player, and nothing in the simulation changes.

#### Scenario: Solo, ashore from the title on a phone
- **GIVEN** a phone on the title, whose tune plays
- **WHEN** the player goes ashore alone
- **THEN** the title's tune goes out and leaves the memory, and going back to the title plays it again

#### Scenario: Solo, a tune ends on a phone
- **GIVEN** a score that plays on a phone
- **WHEN** it has gone out and nobody asks for it for half a minute
- **THEN** it leaves the memory, and asked for again it is heard in the same frame

#### Scenario: Solo, a danger takes the word on a phone
- **GIVEN** a score that plays on a phone
- **WHEN** a danger's music takes its turn
- **THEN** the danger's was in memory before, and the score stays there for as long as it waits

#### Scenario: Solo, a radio that comes and goes on a phone
- **GIVEN** a score that has gone out on a phone
- **WHEN** it is asked for again a few seconds later, over and over
- **THEN** its file is read once

#### Scenario: Solo, on a computer
- **GIVEN** a score that has ended on a computer
- **WHEN** nobody plays it any more
- **THEN** it is still in memory

## MODIFIED Requirements

### Requirement: The first screen does not wait for the sounds
- Opening the sound bank SHALL read no sound file. The bank SHALL name each file by its path, and a check SHALL fail for an entry that holds one.
- As it starts, the game SHALL begin to read the bank's files on a thread of their own, the title's tune first, then the lobby's, which is one press away, then the buttons' sounds, and the endings' music last. The game's own thread SHALL only take over what was read. Nothing else that is made in the background, as the next islands are, SHALL hold the reading up.
- A sound asked for before its file was read SHALL be read then and heard at once. Of a sound with several takes only the one that plays is read. Asking a loop for silence SHALL read nothing.
- On a phone the scores that come and go, all but the title's, are left for when they are asked for ("A phone holds only the music it plays"), and "every" in the scenarios below means every other file.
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
