## MODIFIED Requirements

### Requirement: The ending names the vessel
Each landing ending (*Todos*, *Los que llegamos*, *Solo*) SHALL say the vessel the party landed in: a `vessel` slot in its scene becomes the scene's line for that vessel kind (raft, boat, turtle, swimmers, the dolphin pod), or a line that names no vessel when the kind has no line or no vessel is known. The vessel is that of the route most living survivors left by, the first survivor's on a tie. The sail and the Gulf Stream land as a raft; the fishing boat and the wreck as a boat. A vessel that was broken when the crossing ended SHALL land its party as swimmers, in the line and in the ending's picture; of boards, when more than half of those who left on them came in without theirs. Only the raft's lines speak of a raft.

#### Scenario: Solo, in on the dolphins
- **GIVEN** one offline player who left the last island with the dolphins and lands alive
- **WHEN** the ending plays
- **THEN** it is *Solo*, and its second page tells the dolphins letting them go, with no raft in it

#### Scenario: Most of the party decides
- **GIVEN** three survivors, two who came with the dolphins and one on the raft
- **WHEN** the ending plays
- **THEN** it tells the dolphins

#### Scenario: Solo, the raft lost at sea
- **GIVEN** one offline player whose raft fell apart on the last crossing and who swam in
- **WHEN** the ending plays
- **THEN** it is *Solo*, it tells them coming out of the water, and no raft is told or drawn on the beach

### Requirement: Survivor one-liners
The survivor one-liners SHALL be content: one SURVIVOR_LINES dialogue (`survivor_one_liners.tres`) with one state per route id, a `wrecked` state for whoever came in swimming because what they left on broke, and an `other` state, each line in Spanish with an English translation that keeps the slang and a soft variant where it swears. Every shipped route SHALL have its own state; a route added without lines uses `other`. Lines are picked as death one-liners are ("One-liner picked by the run seed"), counting survivors of the same state. The route's name beside the player stays what they left on. Changing a line is a content edit.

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
