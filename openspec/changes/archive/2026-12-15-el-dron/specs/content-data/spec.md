## ADDED Requirements

### Requirement: The drone's data
The drone SHALL be data. Its set piece (`set_pieces/the_drone.tres`): its name and text in Spanish and English, the island context, the far and final bands as its only place filter, `chance` 0.1, rolled again on every far stay (not once a run), no aura and nothing it lays. Its tuning (`drone_tuning.tres`): the set piece it flies for (`the_drone`), the window after the landing in which it comes (40 to 100 s), its speed (2.5 tiles a second), the tiles it flies in and out (28), its circle (5 tiles, 18 s), how high above its shadow it is drawn, how far from the point under it a wave is seen (9 tiles), the wave's hold (1.5 s) and the run flag a seen wave sets (`pescador_dron`). Its prompt (`wave_drone`: "Saludar" "al dron") and its two lines (it came; it went north) SHALL be HUD text. Solo: data only.

#### Scenario: The drone's data loads
- **GIVEN** the game's content
- **WHEN** the drone's set piece and tuning are loaded
- **THEN** the piece fits the far and final bands with a chance of 0.1, the tuning names it and `pescador_dron`, and the prompt and both lines have Spanish and English

### Requirement: A set piece's place filters
A set piece's place filters SHALL be read where a set piece is stood on a generated island: it fits a chain when the chain's family is among its chain families or the chain's id among its chain ids (with both lists empty, any chain), and the chain's distance band is among its bands (an empty list, any band). An island with no chain (a drawn island) fits only a set piece with no filter. Solo: read the same.

#### Scenario: The drone fits the far islands
- **GIVEN** the drone's set piece
- **WHEN** it is fitted to the storm key, the last bar, the reef and no chain
- **THEN** it fits the storm key and the last bar only

#### Scenario: Families or ids
- **GIVEN** a set piece listing the reef's family and the lighthouse chain's id, with no band
- **WHEN** it is fitted to the reef, the lighthouse and the storm key
- **THEN** it fits the reef and the lighthouse only

## MODIFIED Requirements

### Requirement: Flag lines
HUD text SHALL map run flag ids to a line (Spanish, English): when the host sets a run flag that has a line during play, every player in the run reads it once on the note row (coop-networking "A flag's line on every peer"). The fisherman's three flags have lines: his answer on the radio (`pescador_radio`), the boat that flashed its lights (`pescador_farol`) and the drone that circled the party and went north (`pescador_dron`). Every flag line SHALL have its Spanish; a flag with no line shows nothing. Solo: the one player reads it.

#### Scenario: A flag with a line
- **GIVEN** one offline player and a flag line for `pescador_radio`
- **WHEN** the run flag is set, and then set again
- **THEN** the player reads the line once

#### Scenario: A flag with no line
- **GIVEN** one offline player
- **WHEN** a run flag with no line is set
- **THEN** nothing shows on the note row

### Requirement: The Strait's fisherman data
The Strait's tuning SHALL hold the fisherman: the run flags any of which brings him (`pescador_radio`, `pescador_farol`, `pescador_dron`; with none he never comes), the seconds of the last stretch he tows (20, of its 30), the pages that stand in place of the opening when he comes (Spanish, English), his own pages at his beat, and how long they show together (8 s). A tow longer than the last stretch SHALL be read as the whole stretch. Every page SHALL fit the crossing's line row whole (its two rows of glyphs), as the Strait's other pages do. Solo: data only.

#### Scenario: The tuning loads
- **GIVEN** the game's Strait tuning
- **WHEN** it is loaded
- **THEN** it names the three flags, a tow of 20 s and two pages of his own, each fitting the line row

#### Scenario: A tow longer than the stretch
- **GIVEN** a Strait tuning whose fisherman tows 45 s of a 30 s last stretch
- **WHEN** his tow is read
- **THEN** it is 30 s
