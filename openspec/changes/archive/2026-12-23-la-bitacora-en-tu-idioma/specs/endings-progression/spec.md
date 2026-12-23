## ADDED Requirements

### Requirement: The run log speaks the language of now
Each entry of the run log SHALL keep the id of what ended this install's player, when something did, beside the word for it. The Recuerdos page SHALL name it in the language the game is in when the page shows, whatever language the run was played in. An entry with no id, or with an id the game does not know, SHALL show the word it was written with. Solo and co-op alike; nothing is synced between peers.

#### Scenario: Solo, played in Spanish and read in English
- **GIVEN** exactly one player offline whose run, played in Spanish, a reef shark ended
- **WHEN** the game is put in English and the Recuerdos page shows
- **THEN** the run's line ends in "Reef shark", and in "Tiburón de arrecife" once the game is back in Spanish

#### Scenario: A cause that is no creature
- **GIVEN** a run played in English that thirst ended
- **WHEN** the Recuerdos page shows in Spanish
- **THEN** the run's line ends in "sed"

#### Scenario: A run logged before
- **GIVEN** an entry with the word "Reef shark" and no id
- **WHEN** the Recuerdos page shows in Spanish
- **THEN** its line ends in "Reef shark"
