## ADDED Requirements

### Requirement: El trato del capitán
When a whole-party capture plays `la_captura` and a captured, standing player carries Caridad's letter, the host SHALL let the letter decide the plea: Rodríguez reads the envelope, knows Caridad's hand from the margins of the navigation textbook on his bridge, the letter's carrier answers him, and he hands the letter back and lets the party go on as a passed plea does, with everything it carries, closing with his off-to-port line and an acta line in formal Spanish. Lines address one player in the singular and two or more in the plural. Every peer sees the same lines, and one player plays it alone.

#### Scenario: Solo with the letter
- **GIVEN** a solo player with no background, carrying Caridad's letter and a lighter, captured on island 2 for the first time in the run
- **WHEN** the scene plays
- **THEN** Rodríguez reads the envelope and names the teacher at the lighthouse, the player answers in the singular, he hands the letter back with his acta line, and the player lands on island 3 still holding the letter and the lighter

#### Scenario: The carrier answers
- **GIVEN** a host and a client captured together, neither with a plea, the client's player carrying the letter
- **WHEN** the scene plays
- **THEN** both peers show the same lines in the plural, and the player's line is spoken by the client's player

### Requirement: The captain's favour is once
Rodríguez's favour SHALL happen once a run (run flag `captura_trato`, seen by every peer) and never in place of a better outcome: Marisol's release comes first, and a captured, standing Maestro or Médico with morale 60 or more pleads instead, keeping the favour for a later capture. A later capture of a party that still carries the letter, when nobody can plead, hears him say the favour is paid, and its outcome is decided as without the letter. The final crossing still ends in *Devuelto*. The same holds with 1 player.

#### Scenario: Once a run
- **GIVEN** a solo run whose player used the favour on island 2, was let go to island 3 and still carries the letter
- **WHEN** the player is captured again on island 3, on that visit
- **THEN** the scene opens with the second-capture line, Rodríguez says the favour is paid, and the player is set down on island 3 without their fire sources (a second capture on one visit), still holding the letter

#### Scenario: A plea that passes goes first
- **GIVEN** a solo Médico with morale 65 carrying the letter
- **WHEN** they are captured
- **THEN** the Médico's plea plays, the party is released at the next island, and `captura_trato` stays unset

#### Scenario: Marisol goes first
- **GIVEN** a solo run with Marisol in the party, the player carrying the letter, captured for the first time
- **WHEN** the scene plays
- **THEN** Rodríguez softens toward Marisol and releases the party, and `captura_trato` stays unset

#### Scenario: The flag reaches every peer
- **GIVEN** a host and a client, the client's player carrying the letter, both captured with no plea
- **WHEN** the scene ends
- **THEN** `captura_trato` is set on the host and on the client
