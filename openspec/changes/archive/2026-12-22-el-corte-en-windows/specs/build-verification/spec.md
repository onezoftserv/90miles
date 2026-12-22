# Delta for build-verification

## MODIFIED Requirements

### Requirement: The exported program is played
Every build made by the workflow SHALL be played on Windows from its zip: opening, a solo run started and walked with the keyboard, settings found again at the next launch, a solo run cut by killing the program and gone on with, a whole run by the bot, and a co-op run between two programs. Any engine or script error fails it, except the ones the release engine is known to log as a run is taken down.

#### Scenario: Alone
- **GIVEN** exactly 1 player and a program just unzipped
- **WHEN** they give their name and pick "Jugar solo"
- **THEN** the run starts and the keys walk the player, with no port opened

#### Scenario: The next launch
- **WHEN** the program is closed and opened again
- **THEN** the name and the settings are the ones left

#### Scenario: Two programs
- **WHEN** one program hosts and another joins it
- **THEN** both play the islands and agree on what they see

#### Scenario: A run cut short
- **GIVEN** exactly 1 player in a run that is being saved
- **WHEN** the program is killed, five times over, and opened again each time
- **THEN** the title offers the run, and it goes on with the same seed and no more health than the file had

#### Scenario: Left for later and given up
- **WHEN** the run is left with "Guardar y salir", gone on with and then abandoned
- **THEN** the title offers it after the first and not after the second
