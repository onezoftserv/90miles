## ADDED Requirements

### Requirement: What to do next time
A death's row on the run summary SHALL say what the death could have been met with, after "Pa' que no te pase otra vez: ". The tip is the cause's own in `game/resources/dialogue/death_tips.tres` (kind DEATH_TIPS, one state per cause, picked by the run seed), else the creature's counter text (`hint_es`, `hint_en`). Every fixed cause except `removed` and `other`, and every creature that takes health, SHALL have one in Spanish and in English, of at most 160 characters. Players who died of the same cause hear it once, on the first of their rows. It is text only: it changes no run. The same with exactly 1 player offline.

#### Scenario: Solo, killed by the red crabs
- **GIVEN** a 1-player run whose player was killed by `raid_crab`
- **WHEN** the summary shows
- **THEN** the row says to stand ankle-deep in the water, get on the raft or light a fire

#### Scenario: A creature with no tip of its own
- **GIVEN** a player killed by `raya`
- **WHEN** the summary shows
- **THEN** the tip is the ray's own counter text

#### Scenario: Two players, one cause
- **GIVEN** a run in which two players died of thirst
- **WHEN** the summary shows
- **THEN** the first row has the tip and the second has none

## MODIFIED Requirements

### Requirement: Cause of death on the run summary
The run summary SHALL show one row per player: the name and fate, then a Cuban one-liner (for a player who died, the one for their cause, survival-meters "Cause ids" or `removed`; for a survivor, the one for the route they left by, "Survivor one-liners"), then, for a death, one tip line on what to do next time ("What to do next time"), hidden when there is none. Each row's entry SHALL carry the cause as the field `cause`, empty for a survivor, whose row shows the route they left by. Solo shows the one row; co-op shows living players in peer order, then removed players in removal order.

#### Scenario: A solo death by thirst
- **GIVEN** a 1-player run with run seed 0
- **WHEN** the player dies of thirst and the summary shows
- **THEN** the one row reads "Balsero: Murió (sed)", its entry's `cause` is `thirst`, its one-liner is line `death_thirst_1` and its tip line reads "Pa' que no te pase otra vez: " and the first tip of `thirst`

#### Scenario: Every player's fate in co-op
- **GIVEN** a run with run seed 0 in which Balsero died of thirst, a reef shark killed Dayana while she was downed, and Papo was removed after a disconnect
- **WHEN** the summary shows
- **THEN** the rows read "Balsero: Murió (sed)", "Dayana: Murió (Tiburón de arrecife)" and "Papo: Murió (desconexión)", in that order, with the one-liners `death_thirst_1`, `death_reef_shark_1` and `death_removed_1`

#### Scenario: A survivor
- **GIVEN** a 1-player run with run seed 0 whose player left the coast cay by raft
- **WHEN** the summary shows
- **THEN** their row reads "Balsero: Sobrevivió (se fue en: Balsa)", their `cause` is empty and their one-liner is line `arrival_raft_1`

### Requirement: Death one-liners
The death one-liners SHALL be content: one DEATH_LINES dialogue, `game/resources/dialogue/death_one_liners.tres`, with one state per cause id: every fixed cause id has at least 2 lines of its own, and so do the creatures that kill most (`reef_shark`, `land_crab`, `raid_crab`, `perro_jibaro`, `morena`, `el_viejo`, `cocodrilo`, `boa`, `alacran`, `el_tigre`, `cornuda`, `tiburon_toro`, `serpiente`), each in Spanish with an English translation that keeps the slang, and a soft variant where it swears. Any other creature reads the lines of the state `creature`, so a named death never reads the `other` lines. A cause that is neither uses the `other` lines. Changing a line is a content edit. Solo and co-op read the same lines.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the lines split by cause as the tests pin them, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: A creature without lines
- **GIVEN** a cause `barracuda` with no lines of its own and run seed 0
- **WHEN** its one-liner is picked
- **THEN** it is `death_other_1`

#### Scenario: A rock has its own line
- **GIVEN** a solo run with run seed 0 whose player died of `rock`
- **WHEN** the summary is made
- **THEN** the row reads "las piedras" and its one-liner is `death_rock_1`

#### Scenario: A named creature without lines
- **GIVEN** a cause `raya`, a creature of the game with no lines of its own
- **WHEN** its one-liner is picked
- **THEN** it is one of the `creature` lines, not one of `other`'s
