# release-page Specification

## Purpose

TBD - created by archiving change la-vidriera. Update Purpose after archive.

## Requirements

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

### Requirement: Short clips come out of the trailer
The same command SHALL write the short clips that go with the launch posts, in Spanish and in English, made of the trailer's own shots, each ending on the title, so that a clip passed from hand to hand still says what it is from.

#### Scenario: The hurricane's clip
- **WHEN** the trailer is made
- **THEN** `clips/` holds the hurricane's joke and the title in each language, and no scene was filmed again for it

### Requirement: The page has pictures that move
The recorder SHALL also write the store's cover and banner as moving pictures, painted from the title like the still ones and ending where they begin, and short pieces of the takes without words for the page's text. It SHALL refuse one heavier than the store takes. The still cover SHALL be made too, for the places that show no other.

#### Scenario: The cover under the mouse
- **WHEN** the covers are made
- **THEN** `covers/` holds the store's cover as a PNG and as a GIF of the same size, and in the GIF the raft rides the swell

#### Scenario: Too heavy
- **GIVEN** a piece so long that its picture passes the store's limit
- **WHEN** it is made
- **THEN** the command fails and says which one and what it weighs

### Requirement: The press gets one file
The recorder SHALL pack the trailer, the clips and the screenshots in both languages, with the logo and three covers, into one zip that carries a bilingual note of what may be done with them and the credits the game itself shows. It SHALL refuse to pack a set with a piece missing.

#### Scenario: A piece is missing
- **GIVEN** a set filmed in Spanish alone
- **WHEN** the zip is asked for
- **THEN** it is not made, and the missing pieces are named

### Requirement: The pictures are the game
Every scene SHALL be the real game played by its own rules on the real screens, with whole-number scaling only. A solo player SHALL be shown as well as a party, since solo is a first-class way to play.

#### Scenario: One player
- **GIVEN** a take with exactly 1 player
- **WHEN** it is filmed
- **THEN** no port is opened, and the trailer has at least one such take
