## MODIFIED Requirements

### Requirement: Raft work list
Pressing interact at a built raft's work with no job open (from any side of it, player-movement "A long thing answers along its length") SHALL open the raft's list where the crafting list opens: the raft's state line (and its fittings' lines in quiet gray when it has any) across both columns, then every known mend and fitting recipe by Spanish name, the mend first and highlighted while the raft is under its maximum, except that while the hurricane is on its way and the raft can still be tied down (escape-routes "Tying the raft down") the tie comes first and is highlighted, before the mend, with carried/needed counts as on the workbench list; a heavy find that lies by the raft and would go in counts as carried. A row is dimmed when the player does not have all it needs, by the workbench list's rule, or when the raft cannot take it now (at its maximum, a fitting it has). Choosing a row the raft cannot take shows a Spanish reason and sends nothing. On a raft under 30 a row dimmed for its materials shows "Te faltan materiales." and sends nothing, but for the mend (escape-routes "A raft too loose to sail keeps her mend free"). Any other row, dimmed or not, starts that job, which then says what to bring. Solo the same.

#### Scenario: Solo opens the raft's list on the coast cay
- **GIVEN** a solo player at the work point of a beached raft at 48 of 100 with no fittings, carrying 4 nails, 1 driftwood and 1 rope
- **WHEN** they press E
- **THEN** the list's head reads "Balsa 48/100", the mend is its first row and highlighted, "Clavazón", "Defensas" and "Toldo" follow in that order, and with "Clavazón" highlighted it shows "4/4 Clavos"

#### Scenario: Solo, what can be done now stands out
- **GIVEN** a solo player at a beached raft at 48 of 100, carrying 1 driftwood, 1 rope and 3 nails
- **WHEN** they open the raft's list
- **THEN** "Remiendo" is lit and "Clavazón", which takes 4 nails, is dimmed; with a fourth nail it is lit too

#### Scenario: Solo, a dimmed row can still be laid
- **GIVEN** a solo player with nothing in the bag at the same raft
- **WHEN** they choose "Remiendo"
- **THEN** the mend lies on the raft and its prompt reads "Falta: Madera de la costa x1" and "Soga x1"

#### Scenario: A whole raft refuses a mend
- **GIVEN** a solo player at the work point of a raft at 100 of 100
- **WHEN** they choose "Remiendo"
- **THEN** "La balsa está entera." shows, nothing is sent and the list stays open

#### Scenario: A fitting it already has
- **GIVEN** a solo player at the work point of a raft with a toldo
- **WHEN** they choose "Toldo"
- **THEN** "La balsa ya lo tiene." shows, nothing is sent and the list stays open

#### Scenario: A client starts a mend
- **GIVEN** a host and a client, the client's player at the work point of a beached raft at 50 of 100
- **WHEN** the client chooses "Remiendo"
- **THEN** the host opens the mend on the raft and both peers show it
