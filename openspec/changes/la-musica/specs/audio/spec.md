## ADDED Requirements

### Requirement: Music is data in the sound bank
The music SHALL be loops in the sound bank on the ambience bus, rendered from a text score by a tool in `tools/audio/`, with a check that fails when a tracked file differs from a fresh render. Each Músico song SHALL name its loop in its own data, and the bank SHALL name the title's loop, a theme for each ending and a theme for a run with no ending.

#### Scenario: A stale file
- **GIVEN** a piece's score changed and its WAV was not rendered again
- **WHEN** the tool's check runs
- **THEN** it names the piece and fails

#### Scenario: Every ending has a theme
- **WHEN** the bank is asked for any ending's theme, or for a run that ended with none
- **THEN** it names a looping entry it holds

### Requirement: A song's music is heard by its listeners
While a Músico's song plays, each peer SHALL play that song's loop at the bank's song level when its own player hears the song (the Músico himself, within the song's radius, or riding his crossing), and SHALL keep every other song loop silent. It SHALL read only state the host already syncs. This SHALL work the same with exactly one player, offline.

#### Scenario: A lone Músico, solo
- **GIVEN** one offline player who is a Músico
- **WHEN** his son starts
- **THEN** the son's loop is asked for at the song level and the other songs at 0, and when it ends the son's loop goes to 0

### Requirement: The shell's music outlives a run
The title's loop SHALL play under every menu and be silent in a run and under the summary. The summary SHALL start its ending's theme. A run's end SHALL stop the run's loops and keep the title's and the endings' loops.

#### Scenario: The summary's theme survives the run's end
- **GIVEN** the summary started its ending's theme
- **WHEN** the run's sounds stop
- **THEN** the theme still plays and the run's beds and songs are gone
