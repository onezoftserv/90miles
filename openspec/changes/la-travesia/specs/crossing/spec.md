## ADDED Requirements

### Requirement: Lashing wear on arrival
Every arrival SHALL loosen the beached raft: the raft that "Beaching by vessel" puts on the next island's site has the integrity its crossing left, less 30, less 5 more for each ramp stage of the island it left (`Journey.stage`: 30 from the sandbar and the coast cay, then 35, 40, 45), never below 0. A raft worn to 0 is lost: nothing is beached and the site is empty. Its maximum and its fittings are unchanged. The numbers are in `crossing_tuning.tres`. A capture's restart or release beaches nothing, as before. With exactly 1 player the same holds.

#### Scenario: Solo arrives on the coast cay
- **GIVEN** a 1-player run whose raft crossing from the sandbar ends with the raft at 70 of 100, with a toldo
- **WHEN** the player arrives on the coast cay
- **THEN** the beached raft is at 40 of 100 and still has its toldo

#### Scenario: Wear by stage
- **GIVEN** a raft that ends its crossing from island 4 (stage 2) at 48
- **WHEN** the party arrives
- **THEN** the beached raft is at 8

#### Scenario: Worn through
- **GIVEN** a 1-player run whose raft ends its crossing from island 5 (stage 3) at 45
- **WHEN** the player arrives on island 6
- **THEN** no raft is beached and the raft site is empty

### Requirement: Launch warning and refusal
A raft's launch SHALL be refused while the raft stands under 30 integrity: the route does not start, nothing is spent, nobody leaves, and the launch prompt shows "La balsa no aguanta otro viaje." in place of the warning. From 30 up to but not including 50 the launch goes and the prompt shows the warning line. Both lines read the raft's integrity, not a share of its maximum (this replaces "below half its maximum": a fitted raft at 55 of 120 no longer warns). Only a raft launched from its build site is refused; boards, cars and swimmers never are. A refused raft is mended at its work point (1 driftwood and 1 rope for +35, escape-routes "Mending a built raft"; +20 until tuning-pass-1, 2026-12-10) until it reaches 30. With exactly 1 player the same holds, and a lone player is never stranded: every generated reef holds, within walking reach of the landing, the driftwood and rope for at least two mends, and a raft lost at 0 leaves an empty site with the materials for a new raft on the island.

#### Scenario: Solo is refused at 29
- **GIVEN** a 1-player run with a beached raft at 29
- **WHEN** the player holds interact on the raft
- **THEN** no crossing starts, the raft stays at 29 on the beach and the prompt reads "La balsa no aguanta otro viaje."

#### Scenario: Solo launches at 30
- **GIVEN** a 1-player run with a beached raft at 30
- **WHEN** the player launches it
- **THEN** the crossing starts at 30, and the prompt had shown the warning line

#### Scenario: A lone player mends and leaves
- **GIVEN** a 1-player run, offline, on a generated reef whose raft arrived at 5
- **WHEN** the player walks to 1 driftwood and 1 rope, mends once at the work point (+35) and launches
- **THEN** the raft was at 40 and the crossing starts

#### Scenario: The prompt at 49 and at 50
- **GIVEN** a beached raft
- **WHEN** it stands at 49, and then at 50
- **THEN** the prompt shows the warning at 49 and neither line at 50

### Requirement: The ramp at sea
The host SHALL roll a crossing by the ramp stage of the island it leaves (`Journey.stage`). Per stage: the length is 8 s longer, never past 120 s; the flotsam weight is 0.06 lower, the rock weight 0.03 higher and the debris weight 0.03 higher (none below 0); the shark pass chance is 0.1 higher, never past 1. The final crossing (the one that leaves the journey's last island) runs the route's longest roll with its stage's seconds, under the same 120 s: 120 s for the raft. Stage 0 rolls exactly as before. The steps are in `crossing_tuning.tres`. A client never rolls. With exactly 1 player the same holds.

#### Scenario: Solo crossings by stage
- **GIVEN** a 1-player raft crossing (60-90 s at stage 0)
- **WHEN** it is rolled leaving islands 1, 2, 3, 4 and 5
- **THEN** its length is within 60-90, 60-90, 68-98, 76-106 and 84-114 s

#### Scenario: Weights at stage 4
- **GIVEN** the shipped tuning
- **WHEN** a beat is rolled at stage 4
- **THEN** the weights are flotsam 0.44, rock 0.24 and debris 0.32, and the shark chance is 0.9

#### Scenario: The final crossing
- **GIVEN** a 1-player run leaving island 6 by raft
- **WHEN** the crossing is rolled
- **THEN** it lasts 120 s

### Requirement: The sea stops paying
The crossing tuning's flotsam table SHALL weigh a coconut 1 (it was 3) and a plank 0.5 (it was 2), beside driftwood 3, rope 2, a jug 1, cloth 1 and an inner tube 0.5: the sea is not a larder, and the raft is mended ashore. How a piece is taken is unchanged (crossing-gameplay "Flotsam"). With exactly 1 player the table is the same.

#### Scenario: The table's weights
- **GIVEN** the shipped crossing tuning
- **WHEN** the flotsam table is read
- **THEN** a coconut is 1 part in 9 and a plank 0.5 parts in 9

#### Scenario: Solo still grabs a coconut
- **GIVEN** a 1-player raft crossing with a coconut passing 1 tile from the rider
- **WHEN** the rider holds interact on it for 0.3 s
- **THEN** the rider has one more coconut

## MODIFIED Requirements

### Requirement: Crossing length
A crossing SHALL last a length rolled on the host from the route's crossing duration (`duration_s`, within 60-120 s), lengthened by the ramp ("The ramp at sea") and never past 120 s, and SHALL end when that time has passed whatever happened on the way. Sandbar and coast cay routes are stage 0 crossings: the raft lasts 60-90 s and binoculars-and-swim 60 s. The same holds with exactly 1 player.

#### Scenario: Crossing lasts its length
- GIVEN a raft route whose crossing duration is 75-75 s
- WHEN the crossing has run 74.9 s
- THEN it has not ended, and at 75 s it ends

#### Scenario: Solo finishes a coast crossing alone
- GIVEN a 1-player run on a 60 s raft crossing with no threat events
- WHEN the crossing runs to its end
- THEN it ends at 60 s with the player aboard and the raft at integrity 100
