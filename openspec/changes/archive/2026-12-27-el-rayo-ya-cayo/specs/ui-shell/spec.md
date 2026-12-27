## ADDED Requirements

### Requirement: A bolt's warning goes as the bolt falls
With "Escribir en pantalla lo que suena" on, "Viene un rayo" / "Bolt coming" SHALL stay written for as long as a marked bolt takes to fall (the weather's warning, 1.5 s) and no longer, so that it never stands beside the thunder of the same bolt. Every other sound heard once SHALL stay its 2.5 s. With exactly 1 player, offline, the same holds.

#### Scenario: One bolt
- **GIVEN** exactly 1 player, offline, with the option on, on the storm key or on a crossing
- **WHEN** a bolt is marked and falls 1.5 s later
- **THEN** the corner says "Viene un rayo" until it falls, and "Trueno" alone from then on

#### Scenario: Another right behind it
- **GIVEN** the same player with "Viene un rayo" on show
- **WHEN** a second bolt is marked before the first falls
- **THEN** the words stay until the second has fallen
