## ADDED Requirements

### Requirement: The raft in the libreta
When somebody lets go of the raft, by any door, the libreta of each living player on that island SHALL gain one extra line for that door (`lines.md`), shown on the card and kept as every line about somebody met. When the party left the raft to them, each living player who rode away and is there when the next island loads SHALL get the line for that there, after the island's own, and nobody later; in a party's run gone on with from that landing, the host alone, because nobody else can be told apart. It is written once a run. With exactly 1 player, offline, the same.

#### Scenario: Solo, nobody wanted it
- **GIVEN** one offline player who waited until the seller gave up
- **WHEN** he leaves
- **THEN** the card shows "Un hombre se pasó ocho horas vendiendo mi balsa y nadie la quiso. Me ofendí un poco.", and the run summary's libreta has it

#### Scenario: Solo, left behind
- **GIVEN** one offline player who left in the skiff while the clerk had the raft
- **WHEN** they land on the next island and its own line has been read
- **THEN** the card shows the line for the raft they left

#### Scenario: Somebody who joined later
- **GIVEN** a client who joined on the next island, after that crossing
- **WHEN** the libreta's lines are written, there or on the island after
- **THEN** that client's says nothing of the raft
