## ADDED Requirements

### Requirement: The licences on a phone
A phone's copy SHALL show, from its credits and with no network, the whole text of every licence it carries of other people's work, with what each one is for and whose it is: the engine, its libraries, the fonts and what only a phone's program is built with. A computer's copy SHALL keep them as files beside the program.

#### Scenario: Alone with no network
- **GIVEN** exactly 1 player on a phone with no network
- **WHEN** they open the credits, tap "Licencias" and tap "Apache-2.0"
- **THEN** they read everything that is under it, whose it is, and its text to the end

#### Scenario: Back
- **WHEN** the phone's back gesture is made on that page
- **THEN** the credits are there again

#### Scenario: A computer
- **WHEN** the credits open on Windows
- **THEN** they are as they were, with only "Volver" at their foot

#### Scenario: Looking for another one
- **GIVEN** a long licence read halfway
- **WHEN** a finger drags the list at its side
- **THEN** the text stays where it was, and changes only when a name is tapped
