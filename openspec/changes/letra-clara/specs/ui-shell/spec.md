## ADDED Requirements

### Requirement: The raft chip's words are never cut
The raft chip SHALL show its words ("Balsa 120/120") on a row of their own, with the integrity bar and the fitting pips on the row under them, so the longest words fit however many fittings the catalog has.

#### Scenario: Eight fittings
- **WHEN** the catalog has eight fitting recipes and the raft reads 120/120
- **THEN** "Balsa 120/120" shows whole

### Requirement: HUD windows never stack
The rest hint's line SHALL sit under any HUD window of its session that lies on its strip (the libreta's card, the note label) and return to its strip when that window leaves.

#### Scenario: The run's first card
- **WHEN** one player offline stands where a rest is possible while the libreta's first card shows
- **THEN** "Echar una siesta" shows under the card, not behind it
