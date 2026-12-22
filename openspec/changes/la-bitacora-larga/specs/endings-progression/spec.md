## MODIFIED Requirements

### Requirement: Run log
Each install SHALL keep its last 100 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, how the run ended, and the ending its player read, if any. Each entry SHALL also keep, when known, the time it ended (UTC seconds), the game's version, the player's oficio, how many players the summary listed, the Experiencia level it was played at, how many seconds it lasted and the furthest mile the party got to. A run with an ending SHALL be listed by the ending's name. The Recuerdos page SHALL show the last 4. A malformed entry in the file SHALL be dropped, not shown; a malformed detail SHALL be left out and its run kept. Solo and co-op log the same way; nothing is synced between peers.

#### Scenario: Solo run logged
- GIVEN exactly one player offline
- WHEN a run that reached island 3 on day 2 ends with the player drowned
- THEN the Recuerdos page's Bitácora shows that run first, with island 3, day 2 and the cause

#### Scenario: Log bound
- GIVEN a profile with 100 logged runs
- WHEN another run ends
- THEN the profile still holds 100, and the oldest is gone

#### Scenario: A landing is listed by its ending
- **GIVEN** exactly one player offline whose fifth run landed alone on day 4
- **WHEN** the Recuerdos page shows
- **THEN** the Bitácora's first line reads "5 · Solo, día 4"

#### Scenario: What later versions will ask
- **GIVEN** exactly one player offline, a *Pescador* at Experiencia level 2
- **WHEN** their run ends at mile 13 after 12 minutes and 35 seconds
- **THEN** its entry holds the time, the game's version, `pescador`, 1 player, level 2, 755 seconds and mile 13

## ADDED Requirements

### Requirement: The kept run names its game
The file of a run kept for later, solo or co-op, SHALL hold the version of the game that wrote it last. A file without one SHALL be read as before.

#### Scenario: Solo, kept and read
- **GIVEN** exactly one player offline who keeps their run and leaves
- **WHEN** the file is read
- **THEN** it holds this game's version
