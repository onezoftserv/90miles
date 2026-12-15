## ADDED Requirements

### Requirement: The radio contest's data
The radio contest SHALL be data. Its set piece (`set_pieces/radio_contest.tres`): its name and text in Spanish and English, the island context, the rocky key's chain id as its only place filter, the radio cave as its POI, a clock trigger (at night, 30 to 150 s into it), `chance` 0.5, once a run, 150 s on the air, and one choice, `llamar`, that needs the VHF carried and whose effects take the VHF from the caller, set the run flag `pescador_concurso` and add 15 Ánimo to every player within 6 tiles of the caller. Its tuning (`concurso_tuning.tres`): the set piece it airs (`radio_contest`), the choice its call takes (`llamar`), the call's hold (3 s), the music's loop and where it is heard (full within 4 tiles of the radio, nothing beyond 20). Its prompt (`call_station`: "Llamar" "a la emisora") and its two lines (on the air; won by somebody else) SHALL be HUD text. Solo: data only.

#### Scenario: The contest's data loads
- **GIVEN** the game's content
- **WHEN** the contest's set piece and tuning are loaded
- **THEN** the piece fits the rocky key at night with a chance of 0.5, its choice takes the VHF and sets `pescador_concurso`, the tuning names the piece and its choice, and the prompt and both lines have Spanish and English

## MODIFIED Requirements

### Requirement: Flag lines
HUD text SHALL map run flag ids to a line (Spanish, English): when the host sets a run flag that has a line during play, every player in the run reads it once on the note row (coop-networking "A flag's line on every peer"). The fisherman's four flags have lines: his answer on the radio (`pescador_radio`), the boat that flashed its lights (`pescador_farol`), the drone that circled the party and went north (`pescador_dron`) and the Miami station naming the party the contest's winners and asking the boats on channel 68 to look out for them (`pescador_concurso`). Every flag line SHALL have its Spanish; a flag with no line shows nothing. Solo: the one player reads it.

#### Scenario: A flag with a line
- **GIVEN** one offline player and a flag line for `pescador_radio`
- **WHEN** the run flag is set, and then set again
- **THEN** the player reads the line once

#### Scenario: A flag with no line
- **GIVEN** one offline player
- **WHEN** a run flag with no line is set
- **THEN** nothing shows on the note row

### Requirement: The Strait's fisherman data
The Strait's tuning SHALL hold the fisherman: the run flags any of which brings him (`pescador_radio`, `pescador_farol`, `pescador_dron`, `pescador_concurso`; with none he never comes), the seconds of the last stretch he tows (20, of its 30), the pages that stand in place of the opening when he comes (Spanish, English), his own pages at his beat, and how long they show together (8 s). A tow longer than the last stretch SHALL be read as the whole stretch. Every page SHALL fit the crossing's line row whole (its two rows of glyphs), as the Strait's other pages do. Solo: data only.

#### Scenario: The tuning loads
- **GIVEN** the game's Strait tuning
- **WHEN** it is loaded
- **THEN** it names the four flags, a tow of 20 s and two pages of his own, each fitting the line row

#### Scenario: A tow longer than the stretch
- **GIVEN** a Strait tuning whose fisherman tows 45 s of a 30 s last stretch
- **WHEN** his tow is read
- **THEN** it is 30 s
