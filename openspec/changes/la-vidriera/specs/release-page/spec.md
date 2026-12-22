## ADDED Requirements

### Requirement: The page's pictures are made again with one command
The repository SHALL make the release page's trailer, screenshots and cover from the running game with one command, with nothing drawn or cut by hand, so that they can be made again after any change of art, sound or text. It SHALL publish nothing.

#### Scenario: After the art changes
- **GIVEN** a checkout whose art, fonts or music changed
- **WHEN** `tools/page/page.py` runs
- **THEN** the trailer in Spanish and English, the screenshots and every cover size are written with the new art, and no file of the repository changes

#### Scenario: A scene that no longer works
- **GIVEN** a take whose place or set piece the game no longer has
- **WHEN** it is filmed
- **THEN** the command fails and names the take

### Requirement: What the pictures show is data
The order of the trailer, the length of each shot, its words in both languages, the screenshots and the cover sizes SHALL be read from one file. A shot with words SHALL have them in Spanish and in English. The pull request checks SHALL refuse a file that names a take that does not exist.

#### Scenario: A word in one language
- **WHEN** a shot has words in Spanish and none in English
- **THEN** the command refuses the file before filming, and so do the checks

### Requirement: The pictures are the game
Every scene SHALL be the real game played by its own rules on the real screens, with whole-number scaling only. A solo player SHALL be shown as well as a party, since solo is a first-class way to play.

#### Scenario: One player
- **GIVEN** a take with exactly 1 player
- **WHEN** it is filmed
- **THEN** no port is opened, and the trailer has at least one such take
