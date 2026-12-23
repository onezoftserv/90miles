## ADDED Requirements

### Requirement: The raft for sale in the libreta
When the party buys back the raft it left, the run SHALL be marked `balsa:segunda:pago` and the libreta of each living player on that island gains the line for it (`lines.md`). When the party leaves an island where one of its players talked to the man and nobody bought it, the run is marked `balsa:segunda:pasa`, and each living player who rode away and is there when the next island loads gets the line for that there, after the island's own, and nobody later; in a party's run gone on with from that landing, the host alone. Shown on the card and kept, as every line about somebody met. Where nobody talked to him nothing is marked. With exactly 1 player, offline, the same.

#### Scenario: Solo, bought back
- **GIVEN** one offline player who gives the last coconut
- **WHEN** the raft is theirs
- **THEN** the card shows the line for it, and the run summary's libreta has it

#### Scenario: Solo, pride
- **GIVEN** one offline player who heard the price and built another raft
- **WHEN** they land on the next island and its own line has been read
- **THEN** the card shows "Vi mi propia balsa en venta y no la compré. Uno tiene su orgullo. Y sus cocos."
