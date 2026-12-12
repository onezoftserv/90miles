# Spec Delta

## MODIFIED Requirements

### Requirement: Ending selection
When a run ends on land or by `devuelto`, the game SHALL select an ending from flags in priority order: `devuelto` (whole party captured on the final crossing) → `el_nino` (Yunior alive) → `solo` (exactly one survivor, any party size) → `todos` (at least one companion met; all met companions and NPC allies alive; no player dead or gone) → `los_que_llegamos` (any other outcome). Survivors are the players and companions who reach land. A player who died or left the party is a loss. Each ending has a handwritten scene with slots filled by who is present, by the vessel the party landed in, and by whether anyone was lost.

#### Scenario: Todos
- GIVEN Ramón came along, Caridad's lamp was lit, Dayana and Papo are alive, Yunior was never met
- WHEN the party reaches land
- THEN the `todos` ending plays with Ramón, Dayana and Papo on the beach and Caridad in the credits

#### Scenario: Lone balsero
- GIVEN a 1-player run in which no companion was met
- WHEN the player reaches land
- THEN there is 1 survivor and the `solo` ending plays

#### Scenario: Solo player brings a companion
- GIVEN a 1-player run in which Dayana was met and is alive
- WHEN the player and Dayana reach land
- THEN there are 2 survivors and the `todos` ending plays with Dayana on the beach

#### Scenario: Solo player loses a companion
- GIVEN a 1-player run in which Dayana and Papo were met and Papo died
- WHEN the player and Dayana reach land
- THEN there are 2 survivors and the `los_que_llegamos` ending plays

#### Scenario: Last survivor of a party
- GIVEN a 4-player run in which 3 players died and no companion is with the last player
- WHEN that player reaches land
- THEN there is 1 survivor and the `solo` ending plays

#### Scenario: Drowned teammates are not "Todos"
- GIVEN a 4-player run in which 3 players drowned and Papo arrived with the last player
- WHEN they reach land
- THEN there are 2 survivors and the `los_que_llegamos` ending plays, with the empty chair

### Requirement: Survivor one-liners
The survivor one-liners SHALL be content: one SURVIVOR_LINES dialogue (`survivor_one_liners.tres`) with one state per route id and an `other` state, each line in Spanish with an English translation that keeps the slang and a soft variant where it swears. Every shipped route SHALL have its own state; a route added without lines uses `other`. Lines are picked as death one-liners are ("One-liner picked by the run seed"), counting survivors of the same route. Changing a line is a content edit.

#### Scenario: The content check
- **GIVEN** the shipped content
- **WHEN** the content is validated
- **THEN** there are no problems, the survivor lines have a state for each shipped route and `other`, each with at least 2 lines, every line has Spanish and English of at most 120 characters, and every line that swears has a soft variant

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

### Requirement: Companions in the ending
At the run's end every peer SHALL know each companion met as arrived, died, left behind, or still with a party that never landed. A companion who reached land counts as a survivor beside the living players. *Todos* SHALL play when there are two or more survivors, at least one companion was met, none was lost and no player died or left. *Solo* still comes first for one survivor. The summary SHALL count arrived companions as saved and every other met companion as lost. A slot line in an ending scene SHALL become the lines of each companion whose ending role fills that slot in that ending for its fate, and nothing when none does: Papo arrived is last off the boat in *Todos*, and Papo lost puts his flask on the empty chair in *Los que llegamos*.

#### Scenario: A lone balsero brings Papo ashore
- **GIVEN** one offline player who lands with Papo
- **WHEN** the ending is picked
- **THEN** it is *Todos*, with Papo's line on the beach, and the summary counts one companion saved

#### Scenario: Papo died
- **GIVEN** two players who land after Papo died of thirst
- **WHEN** the ending is picked
- **THEN** it is *Los que llegamos*, and after "Sobra una silla" comes his flask on the empty chair

#### Scenario: Alone after losing him
- **GIVEN** one offline player who lands after Papo died
- **WHEN** the ending is picked
- **THEN** it is *Solo*, and the summary counts one companion lost

## ADDED Requirements

### Requirement: The ending names the vessel
Each landing ending (*Todos*, *Los que llegamos*, *Solo*) SHALL say the vessel the party landed in: a `vessel` slot in its scene becomes the scene's line for that vessel kind (raft, boat, turtle, swimmers, the dolphin pod), or a line that names no vessel when the kind has no line or no vessel is known. The vessel is that of the route most living survivors left by, the first survivor's on a tie. The sail and the Gulf Stream land as a raft; the fishing boat and the wreck as a boat. Only the raft's lines speak of a raft.

#### Scenario: Solo, in on the dolphins
- **GIVEN** one offline player who left the last island with the dolphins and lands alive
- **WHEN** the ending plays
- **THEN** it is *Solo*, and its second page tells the dolphins letting them go, with no raft in it

#### Scenario: Most of the party decides
- **GIVEN** three survivors, two who came with the dolphins and one on the raft
- **WHEN** the ending plays
- **THEN** it tells the dolphins

### Requirement: A loss line only after a loss
A `loss` slot in an ending scene SHALL show the scene's loss lines only when someone was lost: a player dead or gone, or a companion met and not arrived. *Los que llegamos* sets its empty chair there; *Solo* counts heads there for the last of a party.

#### Scenario: Two who both made it
- **GIVEN** two players who land, no companion met and nobody dead
- **WHEN** the ending plays
- **THEN** it is *Los que llegamos*, with no empty chair

#### Scenario: The last of a party
- **GIVEN** a 4-player run whose last living player lands alone after 3 drowned
- **WHEN** the ending plays
- **THEN** it is *Solo*, and after the vessel's line they count heads and get one
