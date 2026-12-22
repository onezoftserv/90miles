## MODIFIED Requirements

### Requirement: Music is data in the sound bank
The music SHALL be Ogg Vorbis files in the sound bank, rendered from a text score (one file a piece) by a tool in `tools/audio/`, on instruments that tool synthesises. The loops SHALL be on the music bus. A lock file SHALL name, for every piece, the score and the band it was rendered from and the file that came out, and a check that needs no synthesiser SHALL fail when any of them differs. A loop SHALL last at least 25 seconds and go round with no gap and no click. No score SHALL quote a real song, and nobody SHALL sing or speak in it. Each Músico song SHALL name its loop in its own data, and the bank SHALL name the title's loop, a theme of its own for each ending and one for a run with no ending.

#### Scenario: A stale file
- **GIVEN** a piece's score changed and its file was not rendered again
- **WHEN** the tool's check runs
- **THEN** it names the piece and fails

#### Scenario: Every ending has a theme
- **WHEN** the bank is asked for any ending's theme, or for a run that ended with none
- **THEN** it names a looping entry it holds, and no two of them share one

#### Scenario: A loop goes round
- **GIVEN** any loop of the music
- **WHEN** it is decoded from just before its end to just after its start
- **THEN** there is no silence in between longer than 30 ms and no step steeper than the music around it

### Requirement: The patrol layer follows the boat in steps
Each peer SHALL ask for the patrol stem at a level set by the nearest patrol boat: growing over its horizon warning to the tuning's horizon level, by distance while it is in sight (full within the near distance, 0 at the far distance), and the tuning's squad level while its squad's dinghy is out. The level SHALL move in the tuning's number of equal steps and SHALL change step only when the raw level is more than the tuning's slack past the edge of the current step. While the danger state is on the level SHALL be multiplied by the tuning's factor, which is 0: the danger's music and the patrol's are whole pieces and never sound together. A player riding a crossing, dead or without a body SHALL hear no patrol layer.

#### Scenario: The boat comes in
- **GIVEN** a boat on its lap moving from beyond the far distance to on top of the player
- **WHEN** the peer reads it at several distances
- **THEN** the level asked for never falls, takes more than two values on the way and ends at 1

#### Scenario: A boat at an edge
- **GIVEN** a level that wobbles a little around the edge between two steps
- **WHEN** it is read many times
- **THEN** the step does not change

#### Scenario: The boat gives chase
- **GIVEN** one offline player who hears the patrol's march
- **WHEN** the danger state turns on
- **THEN** the danger stem is asked for at its level and the patrol stem at 0

### Requirement: Music numbers are data
The stem ids and levels, the lists of threat states (each "<Behavior>.<STATE>"), the reaches, the hold times and the patrol layer's numbers SHALL live in `danger_music_tuning.tres`; adding a creature's state to the danger SHALL need no script change. The stems SHALL be rendered by the repository's music tool from their scores, loop, and be credited like the other sounds made here.

#### Scenario: A listed state that does not exist
- **GIVEN** the tuning file
- **WHEN** its lists are checked
- **THEN** every key names a behaviour and one of that behaviour's own state names

### Requirement: Boss and night music
While a boss's bar shows for this peer's player, the boss stem SHALL play and the danger, patrol and calm stems SHALL be at 0. The calm stem SHALL be the night stem and play only at night on an island when neither the danger nor the patrol is heard.

#### Scenario: The tiger near
- **GIVEN** a solo player and the tiger shark 5 tiles away, its bar shown
- **WHEN** the music is read
- **THEN** the boss stem is at its level and the danger stem at 0; with the tiger 40 tiles away the boss stem is at 0

#### Scenario: A boat at night
- **GIVEN** one offline player on an island on a calm night, the night's music playing
- **WHEN** a patrol boat is near enough for its march to be heard
- **THEN** the night stem is asked down to 0, and asked for again when the boat has gone
