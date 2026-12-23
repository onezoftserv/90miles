## ADDED Requirements

### Requirement: A release is opened as a stranger would
The Build workflow SHALL open the Windows zip on a clean Windows machine with Explorer, the keyboard and the mouse alone: marked as downloaded, extracted into a folder whose name has a space and accents, opened for the first time on each usual size of screen, played alone, hosted from, opened again the day after, and thrown away. It SHALL keep a picture of each step to be looked at by a person, and SHALL fail when a step that can be measured goes wrong.

#### Scenario: A person alone
- **GIVEN** the zip and exactly 1 player, with no other computer
- **WHEN** they choose English, write a name with an accent, start a run and close it with the X
- **THEN** the name and the language are kept, the game opened no connection and no port, and the next launch offers to go on

#### Scenario: Thrown away
- **WHEN** the game is closed and its folder deleted
- **THEN** nothing holds the folder, and what stays is only the game's folder of saves, which LEAME.txt names

#### Scenario: A menu that changed
- **GIVEN** a pull request that adds a button to the title or the lobby
- **WHEN** its tests run
- **THEN** they press the rehearsal's own keys in the game with 1 player and fail if those lead somewhere else, so the rehearsal is not found broken on the day of a release

#### Scenario: The copy says what Windows may do
- **WHEN** LEAME.txt is read
- **THEN** it names the warning and the buttons to press, Smart App Control, F11, and how to remove the game
