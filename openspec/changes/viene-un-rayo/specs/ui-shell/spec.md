## ADDED Requirements

### Requirement: A bolt's warning in writing
With "Escribir en pantalla lo que suena" on, the sound that marks where a bolt will fall SHALL be written as what comes, "Viene un rayo" / "Bolt coming", on an island and on a crossing alike, with an arrow to its side when it will fall well to one side of whoever listens (4.5 tiles or more across). It SHALL name no ground, for at sea there is none. With exactly 1 player, offline, the same holds.

#### Scenario: Under a squall at sea
- **GIVEN** exactly 1 player, offline, with the option on, on a crossing
- **WHEN** a bolt is marked six tiles to their right
- **THEN** the corner shows "Viene un rayo" with an arrow to the right

#### Scenario: On the storm key, in English
- **GIVEN** the same player ashore with the game in English
- **WHEN** a bolt is marked ten tiles to their right
- **THEN** the corner shows "Bolt coming" with an arrow to the right
