## ADDED Requirements

### Requirement: Wreck and flotsam finds
The tour boat (`lancha_turistica`) SHALL lay one flare within 3 tiles of it, the empty raft (`balsa_vacia`) one dry blackout lamp within 4 tiles, and the flotsam line (`flotsam_line`) a fuel drum and a flare, each with chance 0.25, on its sand within 6 tiles. None of these rows comes back after a squall.

#### Scenario: The tour boat's flare
- **GIVEN** the mangrove chain generated at island 3 from any seed
- **WHEN** its pickups are read
- **THEN** exactly one flare lies within 3 tiles of the tour boat

#### Scenario: The empty raft's lamp
- **GIVEN** a reef generated with the empty raft
- **WHEN** its pickups are read
- **THEN** exactly one dry lamp lies within 4 tiles of the raft, and the flotsam line holds at most one drum and at most one flare
