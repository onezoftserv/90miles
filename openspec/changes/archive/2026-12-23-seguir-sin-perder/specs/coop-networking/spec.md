## ADDED Requirements

### Requirement: A part taken back is whole
A player who takes back their part of a kept run SHALL have the downed seconds they had bought. A player who was down when the run was kept SHALL come back down with the seconds they had. With exactly 1 player hosting, the host's own part is kept the same way; a solo run has no downed state.

#### Scenario: Aguante
- **GIVEN** a friend who bought longer downed time, back in the party's kept run
- **WHEN** they go down
- **THEN** they last as long as before

#### Scenario: Down when it closed
- **GIVEN** a teammate down with 2 s left when the host's game closed
- **WHEN** the run is gone on with
- **THEN** they are down with 2 s left

#### Scenario: One player hosting
- **GIVEN** exactly 1 player hosting who is down with 2 s left
- **WHEN** the game closes and they go on with the run
- **THEN** they are down with 2 s left
