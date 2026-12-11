## ADDED Requirements

### Requirement: The raft chip's words are never cut
The raft chip SHALL show its words ("Balsa 120/120") on a row of their own, with the integrity bar and the fitting pips on the row under them, so the longest words fit however many fittings the catalog has.

#### Scenario: Eight fittings
- **WHEN** the catalog has eight fitting recipes and the raft reads 120/120
- **THEN** "Balsa 120/120" shows whole
