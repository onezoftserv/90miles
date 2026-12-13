## MODIFIED Requirements

### Requirement: Death one-liners
The death one-liners SHALL be content: one DEATH_LINES dialogue, `game/resources/dialogue/death_one_liners.tres`, with one state per cause id and 31 lines (thirst 4, hunger 2, drowning 4, reef_shark 4, land_crab 2, removed 3, other 3, rock 3, debris 2, rotten 2, poison 2), each in Spanish with an English translation that keeps the slang, and a soft variant where it swears. Every fixed cause id has at least 2 lines of its own, so a named death never reads the `other` lines. A cause with no lines uses the `other` lines. Changing a line is a content edit. Solo and co-op read the same lines.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the 31 lines split by cause as listed, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: A creature without lines
- **GIVEN** a cause `barracuda` with no lines of its own and run seed 0
- **WHEN** its one-liner is picked
- **THEN** it is `death_other_1`

#### Scenario: A rock has its own line
- **GIVEN** a solo run with run seed 0 whose player died of `rock`
- **WHEN** the summary is made
- **THEN** the row reads "las piedras" and its one-liner is `death_rock_1`
