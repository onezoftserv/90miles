## MODIFIED Requirements

### Requirement: Raft work list
Pressing interact at a built raft's work point with no job open SHALL open the raft's list where the crafting list opens: the raft's state line (and its fittings' line when it has any), then every known mend and fitting recipe by Spanish name, the mend first and highlighted while the raft is under its maximum, with carried/needed counts as on the workbench list. A row the raft cannot take now (at its maximum, a fitting it has) is dimmed, and choosing it shows a Spanish reason and sends nothing; another starts that job. Solo the same.

#### Scenario: Solo opens the raft's list on the coast cay
- **GIVEN** a solo player at the work point of a beached raft at 48 of 100 with no fittings, carrying 4 nails, 1 driftwood and 1 rope
- **WHEN** they press E
- **THEN** the list's head reads "Balsa 48/100", the mend is its first row and highlighted, "Clavazón", "Defensas" and "Toldo" follow in that order, and with "Clavazón" highlighted it shows "4/4 Clavos"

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

