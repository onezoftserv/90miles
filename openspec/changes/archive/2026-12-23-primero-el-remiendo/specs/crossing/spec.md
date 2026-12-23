## MODIFIED Requirements

### Requirement: Launch warning and refusal
A raft's launch SHALL be refused while the raft stands under 30 integrity: the route does not start, nothing is spent, nobody leaves. The raft then answers with its work instead of its launch, from any side (escape-routes "Raft work comes before the launch"), and that prompt shows the raft's state and "La balsa no aguanta otro viaje: primero el remiendo." in place of the warning. From 30 up to but not including 50 the launch goes and the prompt shows the warning line. Both lines read the raft's integrity, not a share of its maximum (this replaces "below half its maximum": a fitted raft at 55 of 120 no longer warns). Only a raft launched from its build site is refused; boards, cars and swimmers never are. A refused raft is mended from its list (1 driftwood and 1 rope for +35, escape-routes "Mending a built raft"; +20 until tuning-pass-1, 2026-12-10) until it reaches 30. With exactly 1 player the same holds, and a lone player is never stranded: every generated reef holds, within walking reach of the landing, the driftwood and rope for at least two mends, and a raft lost at 0 leaves a site (holding its salvage when the landing took it, "Salvage from a raft lost to the landing") with the materials for a new raft on the island.

#### Scenario: Solo is refused at 29
- **GIVEN** a 1-player run with a beached raft at 29
- **WHEN** the player holds interact on the raft
- **THEN** no crossing starts, the raft stays at 29 on the beach, its list is open and the prompt had read "[E] Arreglar la balsa" and "La balsa no aguanta otro viaje: primero el remiendo."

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
