## MODIFIED Requirements

### Requirement: Sounds are data
Every sound the game plays SHALL be listed by id in one sound bank content file, with its audio file, bus (Efectos, Ambiente or Música), level, loop flag, random pitch spread and shortest repeat interval. The cue thresholds (motor swell, low thirst, thunder interval) SHALL live in the same file. Every id SHALL resolve to a tracked audio file, and every loop's file SHALL loop. Adding, replacing or retuning a sound SHALL edit only content data and the credits, never a script.

#### Scenario: Every id resolves
- **WHEN** the verification checks run
- **THEN** each of the fifteen ids resolves to a tracked audio file that loads:
  - `sea`, `wind`, `night` and `patrol_motor` (loops);
  - `pickup`, `hurt_hit`, `hurt_big`, `hurt_drain` and `use_done`;
  - `thirst_low`, `raft_hit`, `loudhailer`, `thunder`, `arrival` and `compass_rattle`.
- **AND** the four loops load as looping streams and the rest do not

#### Scenario: Swapping a sound is a data change
- **WHEN** a designer replaces the `raft_hit` file with a CC0 recording
- **THEN** only the sound bank entry, the new file and the credits change, and no script is edited

#### Scenario: A missing file fails the checks
- **GIVEN** a bank entry whose file does not exist
- **WHEN** the verification checks run
- **THEN** they fail and name the id

### Requirement: Volume level
Each install SHALL keep a volume level that scales every sound and, under it, one for the music (scores, songs and radios), one for the ambience (sea, wind, rain, places) and one for the effects, each 0 to 100 % in steps of 10 and whole on a fresh install. Warnings that loop (a patrol motor, the drone) are effects, so lowering the ambience or the music never hides them. It lasts across launches and is never synced to other players. A malformed stored value SHALL fall back to the default. Setting the level to 0 silences the game and changes nothing else. With exactly 1 player (solo, offline) it applies the same way.

#### Scenario: Default level on a fresh install
- **GIVEN** a fresh install with no settings file
- **WHEN** the game starts
- **THEN** the volume is at its default level

#### Scenario: The level is kept
- **GIVEN** a player who sets the volume to 30 %
- **WHEN** they quit and launch the game again
- **THEN** the volume is 30 %

#### Scenario: Only the music
- **GIVEN** exactly 1 player, offline, who sets the music to 0 %
- **WHEN** a run is played
- **THEN** no score, song or radio is heard, the sea and every effect sound as before, and it is so at the next launch

### Requirement: Effects duck the beds
The Ambiente and Música buses SHALL each carry a compressor keyed to the Efectos bus, so loud effects press the beds and music down for a moment.

#### Scenario: The duck is there
- **GIVEN** the game's buses
- **WHEN** they are made
- **THEN** the Ambiente and Música buses have one compressor each, whose sidechain is Efectos

### Requirement: Music is data in the sound bank
The music SHALL be loops in the sound bank on the music bus, rendered from a text score by a tool in `tools/audio/`, with a check that fails when a tracked file differs from a fresh render. Each Músico song SHALL name its loop in its own data, and the bank SHALL name the title's loop, a theme for each ending and a theme for a run with no ending.

#### Scenario: A stale file
- **GIVEN** a piece's score changed and its WAV was not rendered again
- **WHEN** the tool's check runs
- **THEN** it names the piece and fails

#### Scenario: Every ending has a theme
- **WHEN** the bank is asked for any ending's theme, or for a run that ended with none
- **THEN** it names a looping entry it holds
