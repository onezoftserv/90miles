## ADDED Requirements

### Requirement: The neighbour in the libreta
On the first island after a crossing that held a neighbour, the libreta of each living player who rode it SHALL gain one extra line after the island's own: the one in `lines.md` for that neighbour and for the answer the run was marked with, a goodbye included. It is written once a run, shown on the card and kept as every line about somebody met. A run put down on that island and gone on with SHALL still write it. A player who did not ride that crossing gets none. With exactly 1 player the same.

#### Scenario: Solo, the fine is kept
- **GIVEN** one offline player who signed the inspector's fine
- **WHEN** they arrive on the next island and its own line has been read
- **THEN** the card shows the fine's line, and the run summary's libreta has it

#### Scenario: Solo, nobody was answered
- **GIVEN** one offline player who let the courier go by
- **WHEN** they arrive on the next island
- **THEN** the libreta gains the line for that

#### Scenario: Somebody who joined later
- **GIVEN** a client who joined on island 2, after the crossing with the swimmer
- **WHEN** the party arrives on island 3
- **THEN** that client's libreta says nothing of the swimmer
