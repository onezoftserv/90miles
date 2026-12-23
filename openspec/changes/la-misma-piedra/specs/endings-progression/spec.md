## MODIFIED Requirements

### Requirement: What to do next time
A death's row on the run summary SHALL say what the death could have been met with, after "Pa' que no te pase otra vez: ", or after "Otra vez la misma piedra. A ver si con esto: " on the reader's own row when the run before this one, as their log keeps it, ended the same way for them. The tip is the cause's own in `game/resources/dialogue/death_tips.tres` (kind DEATH_TIPS, one state per cause, in the order they are to be learned), else the creature's counter text (`hint_es`, `hint_en`). On the reader's own row it SHALL be the first of the cause's tips they have not read in an earlier run, and once all were read the one read longest ago, whatever another copy of the game saves meanwhile; a run cut short whose summary never showed taught nothing. On any other row the run seed picks it. Every fixed cause except `removed` and `other`, and every creature that takes health, SHALL have one in Spanish and in English, of at most 160 characters; `thirst` and `drowning` SHALL have at least 6 and `hunger` at least 3. Players who died of the same cause hear it once, on the first of their rows shown. It is text only: it changes no run, it is sent to nobody, and no number of deaths is written. The same with exactly 1 player offline.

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

#### Scenario: Solo, thirst again and again
- **GIVEN** a 1-player offline profile and six tips for `thirst`
- **WHEN** seven runs in a row end by thirst
- **THEN** the first six summaries give the six tips in the file's order and the seventh the first one again
- **AND** every one after the first opens with "Otra vez la misma piedra. A ver si con esto: "

#### Scenario: Solo, another stone
- **GIVEN** a 1-player offline profile whose last run ended by thirst
- **WHEN** the next one ends by drowning
- **THEN** the tip opens with "Pa' que no te pase otra vez: "

#### Scenario: Solo, with another window open
- **GIVEN** a 1-player offline profile that has read every tip for `thirst`, and another copy of the game that saves it during each run
- **WHEN** two runs in a row end by thirst
- **THEN** the second gives another tip than the first

#### Scenario: A dead guest goes back in
- **GIVEN** a guest on a new profile who died of thirst, whose host is lost and opens the run again
- **WHEN** they go straight back in and the run ends
- **THEN** their row gives the first tip for `thirst`, which no summary had shown them

### Requirement: One-liner picked by the run seed
A cause SHALL pick its one-liner from the run seed: the n-th player (counting from 0) in the summary with that cause gets line number (run seed + n) modulo the cause's line count, so two players with one cause get different lines while there are enough. The host rolls a new run seed at every run start and sends it with the world state, so every peer, a late joiner included, shows the same line. With 1 player the first player of a cause is n = 0. For a player alone in the run (one row in the summary) it is the first line from there on that they have not read in an earlier run, and once all were read the one read longest ago.

#### Scenario: Pinned by the seed
- **GIVEN** run seed 5 and four thirst lines
- **WHEN** one player dies of thirst
- **THEN** the one-liner is `death_thirst_2`

#### Scenario: Two players with one cause
- **GIVEN** run seed 0
- **WHEN** two players die of thirst
- **THEN** the first in the summary gets `death_thirst_1` and the second `death_thirst_2`

#### Scenario: The same line on every peer
- **GIVEN** a host and a client in a run with run seed 7
- **WHEN** the client joins
- **THEN** the client's world state has run seed 7, so both summaries pick the same lines

#### Scenario: Solo, the same seed twice
- **GIVEN** a 1-player offline profile that read `death_thirst_1` in the run before
- **WHEN** another run whose seed picks that line ends by thirst
- **THEN** the one-liner is `death_thirst_2`

### Requirement: Survivor one-liners
The survivor one-liners SHALL be content: one SURVIVOR_LINES dialogue (`survivor_one_liners.tres`) with one state per route id, a `wrecked` state for whoever came in swimming because what they left on broke, and an `other` state, each line in Spanish with an English translation that keeps the slang and a soft variant where it swears. Every shipped route SHALL have its own state; a route added without lines uses `other`. Lines are picked as death one-liners are ("One-liner picked by the run seed", a player alone in the run included), counting survivors of the same state. The route's name beside the player stays what they left on. Changing a line is a content edit.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the survivor lines have a state for each shipped route, `wrecked` and `other`, each with at least 2 lines, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

#### Scenario: Two survivors on one raft
- **GIVEN** run seed 0 and a host and a client who both left by raft
- **WHEN** the summaries show
- **THEN** the first row's one-liner is `arrival_raft_1` and the second's `arrival_raft_2`, on both peers

#### Scenario: A route without lines
- **GIVEN** run seed 0 and a solo player who left by a route with no lines of its own
- **WHEN** the summary shows
- **THEN** their one-liner is `arrival_other_1`

#### Scenario: In on the dolphins
- **GIVEN** a solo player who left the last island with the dolphins
- **WHEN** the summary shows
- **THEN** their one-liner is one of the dolphins' own

#### Scenario: Solo, the raft lost at sea
- **GIVEN** a solo player who left on the raft, lost it on the last crossing and swam in
- **WHEN** the summary shows
- **THEN** their one-liner is one of `wrecked`, and beside their name it still says they left on the raft

#### Scenario: Solo, by raft again
- **GIVEN** a 1-player offline profile and four lines for the raft
- **WHEN** four runs end with the player in by raft
- **THEN** each summary says another of the four

#### Scenario: Solo, swimming in again
- **GIVEN** a 1-player offline profile that read `arrival_wrecked_1` in the run before
- **WHEN** another run ends with the player swimming in from a raft that broke
- **THEN** the one-liner is `arrival_wrecked_2`

#### Scenario: Solo, sent back
- **GIVEN** a 1-player offline run that a cutter ends on the last crossing
- **WHEN** the next run lands by raft with the same seed
- **THEN** the summary says the line the sent-back run would have, since it showed none
