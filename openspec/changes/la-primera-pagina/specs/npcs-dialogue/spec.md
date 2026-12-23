## ADDED Requirements

### Requirement: A wary trader is told in words right for one and for many
The trade panel's line for a wary trader SHALL read right for one person and for a group ("Ramón: poca confianza, to' más caro", "Los balseros: poca confianza, to' más caro"; "Ramón: wary, costs more") and fit its row at both sizes of letters. Solo the same.

#### Scenario: Solo, a group that trades
- **GIVEN** exactly one player trading with a wary raft of balseros
- **WHEN** the panel shows
- **THEN** its second row reads "Los balseros: poca confianza, to' más caro"

### Requirement: A trader's answer ends before the pictures
The trader's answer in the trade panel SHALL wrap before the slots at the panel's right, in at most two rows, for every trader's every answer in Spanish and English and at both sizes of letters. Solo the same.

#### Scenario: Solo, refused
- **GIVEN** exactly one player who offers too little
- **WHEN** the trader answers
- **THEN** the whole answer is read and no word lies under the pictures
