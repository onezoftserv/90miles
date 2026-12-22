## ADDED Requirements

### Requirement: A copy to hand to a friend
The repository SHALL be able to make, with one command and with one workflow started by hand, a zip with a Windows program that runs without Godot, the way to play and host, and the third-party licences. The workflow SHALL NOT run on pull requests or pushes, and SHALL keep the zip only as a file of its own run.

#### Scenario: One command
- **GIVEN** a checkout with its whole history and Godot's export templates
- **WHEN** `tools/build/build.py` runs
- **THEN** one zip with one folder is written, and the checkout is as it was

#### Scenario: Only by hand
- **WHEN** a pull request is opened or main is pushed
- **THEN** no build is made

### Requirement: A build names its commit
A build's version SHALL be the project's number followed by the count of commits that led to it, with the commit's short hash when it is not on main. Nobody writes it by hand, and the title shows it.

#### Scenario: The same commit twice
- **WHEN** two machines build the same commit
- **THEN** both copies show the same version

#### Scenario: Part of the history
- **GIVEN** a shallow checkout
- **WHEN** a build is asked for
- **THEN** it is refused and says how to get the rest

### Requirement: The exported program is played
Every build made by the workflow SHALL be played on Windows from its zip: opening, a solo run started and walked with the keyboard, settings found again at the next launch, a whole run by the bot, and a co-op run between two programs. Any engine or script error fails it, except the ones the release engine is known to log as a run is taken down.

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

### Requirement: An export plays as the source does
An exported copy SHALL hold the data files as the source has them, so a seed gives the same run in both.

#### Scenario: The blue hole
- **GIVEN** a run whose reef is the blue hole variant
- **WHEN** it is played in an exported copy
- **THEN** its places of interest are the ones the source gives it
