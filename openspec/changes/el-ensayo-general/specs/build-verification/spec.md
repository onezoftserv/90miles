## MODIFIED Requirements

### Requirement: A release is opened as a stranger would
The Build workflow SHALL open the Windows zip on a clean Windows machine with Explorer, the keyboard and the mouse alone: marked as downloaded, extracted, opened for the first time on each usual size of screen, played alone, gone on with the day after, saved from the menu, hosted from, and thrown away. It SHALL keep a picture of each step to be looked at, and SHALL fail when a step that can be measured goes wrong.

#### Scenario: A person alone
- **GIVEN** the zip, extracted into a folder whose name has a space and accents, and exactly 1 player with no other computer
- **WHEN** they choose English, write a name with an accent, start a run and close it with the X
- **THEN** the name and the language are kept, the game opened no connection and no port, and the next launch offers to go on

#### Scenario: The run of the evening before
- **GIVEN** a run alone closed with the X
- **WHEN** the next launch's first button is pressed, and then Esc and "Guardar y salir"
- **THEN** the run that opens has the seed of the one that was closed, and leaving it goes back to the title, which offers it again

#### Scenario: Thrown away
- **WHEN** the game is closed and its folder deleted
- **THEN** nothing holds the folder, and what stays is only the game's folder of saves, which LEAME.txt names

#### Scenario: A menu that changed
- **GIVEN** a pull request that adds a button to the title, the run's menu or the lobby
- **WHEN** its tests run
- **THEN** they press the rehearsal's own keys in the game with 1 player and fail if those lead somewhere else, so the rehearsal is not found broken on the day of a release

#### Scenario: The copy says what Windows may do
- **WHEN** LEAME.txt is read
- **THEN** it names the warning and the buttons to press, Smart App Control, F11, and how to remove the game

## ADDED Requirements

### Requirement: A cloud session sees the rehearsal's pictures
The Build workflow SHALL print the rehearsal's pictures, small, in the log of a job of their own, because a cloud session can read a log and cannot fetch what is kept with a run.

#### Scenario: The pictures are read
- **WHEN** `log_pictures.py read` is given that job's log
- **THEN** it writes one picture for each step of the rehearsal

#### Scenario: The pictures cannot be printed
- **WHEN** the job that prints them fails
- **THEN** the Build is as green as the copy is good
