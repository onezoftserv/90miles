## ADDED Requirements

### Requirement: The distance band condition
A condition of kind `DISTANCE_BAND_IS` SHALL hold when the island the party is on belongs to a chain of the condition's band: a generated island has its chain's band, a drawn island (the first sandbar, the coast cay and its village, the secret cay) the coast band. With no island known (no session, or no island keeper), it SHALL not hold; `negate` inverts it as for any condition. Several bands are asked with `ANY_OF` (the VHF: far or final). Solo: read the same with one player.

#### Scenario: The storm key is far
- **GIVEN** one offline player on island 5, a storm key (far band)
- **WHEN** `DISTANCE_BAND_IS` far is checked for them
- **THEN** it holds, and `DISTANCE_BAND_IS` final does not

#### Scenario: The coast cay is near
- **GIVEN** one offline player on the coast cay
- **WHEN** `DISTANCE_BAND_IS` coast is checked
- **THEN** it holds

### Requirement: Flag lines
HUD text SHALL map run flag ids to a line (Spanish, English): when the host sets a run flag that has a line during play, every player in the run reads it once on the note row (coop-networking "A flag's line on every peer"). The fisherman's two flags have lines: his answer on the radio (`pescador_radio`) and the boat that flashed its lights (`pescador_farol`). Every flag line SHALL have its Spanish; a flag with no line shows nothing. Solo: the one player reads it.

#### Scenario: A flag with a line
- **GIVEN** one offline player and a flag line for `pescador_radio`
- **WHEN** the run flag is set, and then set again
- **THEN** the player reads the line once

#### Scenario: A flag with no line
- **GIVEN** one offline player
- **WHEN** a run flag with no line is set
- **THEN** nothing shows on the note row

### Requirement: A generator's words and switches
A generator's data SHALL also hold:
- `words`: the name its HUD text keys are made from (`start_<words>`, `<words>_no_fuel`, `stop_<words>`, `fix_<words>` for its prompts; `<words>_fuel_left`, `<words>_started`, `<words>_empty`, `<words>_cut`, `<words>_fixed` for its lines), `generator` by default (the resort's), `farol` for the buoy's lamp;
- `stoppable` (true by default): false burns till its fuel is gone and offers nothing while it burns;
- `fuel_in_hand` (false by default): true offers a start with a dry tank only to a player holding the fuel item in hand;
- `night_flag` (none by default): the run flag the host sets the first moment it burns in a lit phase;
- its look: `exhaust` (true by default: puffs while running, black smoke when cut) and `lamp_offset` (where its lamp glows, from its cell's centre).

The content check SHALL report a generator whose words name no start prompt or no empty line; one that can be stopped whose words name no stop prompt or no fuel-left line; one whose start is offered to a player with no fuel whose words name no needs-fuel prompt; and one an apagón can cut whose words name no fix prompt, cut line or fixed line. A generator with no apagón piece is valid. A running generator whose words have no fuel-left line names itself in its prompt by its label alone. Solo: data only.

#### Scenario: The lamp's words
- **GIVEN** the buoy mast's lamp data
- **WHEN** the content check runs
- **THEN** it reports nothing, and the lamp's start prompt reads from `start_farol`

#### Scenario: A lamp with no words
- **GIVEN** a generator whose words name no start prompt in the HUD text
- **WHEN** the content check runs
- **THEN** it reports the generator

### Requirement: The Strait's fisherman data
The Strait's tuning SHALL hold the fisherman: the run flags any of which brings him (`pescador_radio`, `pescador_farol`; with none he never comes), the seconds of the last stretch he tows (20, of its 30), the pages that stand in place of the opening when he comes (Spanish, English), his own pages at his beat, and how long they show together (8 s). A tow longer than the last stretch SHALL be read as the whole stretch. Every page SHALL fit the crossing's line row whole (its two rows of glyphs), as the Strait's other pages do. Solo: data only.

#### Scenario: The tuning loads
- **GIVEN** the game's Strait tuning
- **WHEN** it is loaded
- **THEN** it names both flags, a tow of 20 s and two pages of his own, each fitting the line row

#### Scenario: A tow longer than the stretch
- **GIVEN** a Strait tuning whose fisherman tows 45 s of a 30 s last stretch
- **WHEN** his tow is read
- **THEN** it is 30 s
