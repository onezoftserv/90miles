## ADDED Requirements

### Requirement: The series
The game SHALL carry one whole number, the series, that says which deal it makes: two copies with the same series give the same islands, finds, set pieces, people, weather, seas and loose rolls for the same run number. It is the same number with 1 player and with several, and it is neither the game's version nor the stamp two copies compare to play together.

#### Scenario: One player and four
- **GIVEN** two copies with the same series and the same run number
- **WHEN** one player plays one and four play the other
- **THEN** both are dealt the same islands, people, weather and seas

### Requirement: When the series goes up
The series SHALL be raised by one in a release that deals otherwise than the last release did, or that its maker finds clearly easier or harder, and SHALL NOT change for anything else. Beside it the game SHALL carry the date on which it was raised. It goes up the same with 1 player and with several.

#### Scenario: A release that moved the reefs
- **GIVEN** a last release with series 3 and a commit whose reefs come out otherwise
- **WHEN** the next release is prepared
- **THEN** it carries series 4

#### Scenario: A release that changed a text
- **GIVEN** a last release with series 3 and a commit that changes only words and a sound
- **WHEN** the next release is prepared
- **THEN** it carries series 3

### Requirement: The card
The repository SHALL keep one card, that of the last release: its series, the commit of main it was made on and one hash for each part of the deal (the land, what lies on it, the set pieces, the people, the weather, the seas, the loose rolls, the oficios and the numbers of ten dates, the list of the days dealt again, the words of a clave; each from the release that brings it). A pull request SHALL NOT need to touch the card. The card is made offline, with no run under way and no player.

#### Scenario: An island changes in a pull request
- **GIVEN** two open pull requests that each move an island
- **WHEN** their checks run
- **THEN** both pass with the card untouched

### Requirement: The card at a release
One command SHALL make the card of the present code, compare it with the last release's, name each part that moved and the data files that changed since, and, when asked, write the new card and raise the series. It SHALL refuse to write one in which the words moved, or the numbers that the rule gives for the ten dates before any day is dealt again. No player is needed: the same with 1 player and with several.

#### Scenario: The seas moved
- **GIVEN** a card and a commit in which only the crossings deal otherwise
- **WHEN** the command compares
- **THEN** it says that the seas moved and nothing else did, and that the next release is series 4

#### Scenario: A word was taken off the list
- **GIVEN** a commit that swaps one of the clave's words
- **WHEN** the command is asked to write the card
- **THEN** it refuses and says that every clave anybody wrote down would open another trip

### Requirement: A build and the last card
A build SHALL say how it compares with the last card, and SHALL refuse to name an older release to play with when the series that release was built with is not this one's. No player is needed: the same with 1 player and with several.

#### Scenario: A release of another series
- **GIVEN** a release built with series 3 and a commit with series 4
- **WHEN** a build is asked to name that release
- **THEN** it is refused

### Requirement: Every machine deals the same
Each build made by the workflow SHALL ask the exported program itself for its card, on Windows and on Linux, and an Android copy on the emulator, and SHALL fail when it is not the one the source made. With 1 player and with several the check is the same: no player is needed.

#### Scenario: Windows
- **GIVEN** a zip just made
- **WHEN** its program is asked for its card on Windows
- **THEN** every line is the one made from the source on Linux, or the build fails and names the lines
