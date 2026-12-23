## ADDED Requirements

### Requirement: A kept run keeps its kind
A run put down SHALL be kept with its kind, its date and its name, and SHALL go on as the same run: a clave never turns into a run that counts. A file with none of them, from before this rule, SHALL open as a normal run. A copy of the game that does not know kinds SHALL not open a kept run that is not normal, and SHALL open a normal one as before. The party's file follows the same rule, and so does a lone player's, offline.

#### Scenario: Solo, a clave put down
- **GIVEN** one offline player who leaves a clave for later on its third island
- **WHEN** they go on with it the next day and land
- **THEN** the summary says the trip does not count

#### Scenario: Solo, a file from before
- **GIVEN** a run kept by the last version without kinds
- **WHEN** the new version goes on with it
- **THEN** it is a normal run and its end counts

#### Scenario: Solo, an older copy
- **GIVEN** a clave kept by the new version
- **WHEN** a version from before opens the title
- **THEN** it offers no run to go on with
