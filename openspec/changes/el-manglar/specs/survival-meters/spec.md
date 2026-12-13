## ADDED Requirements

### Requirement: Mangrove canopy
A mangrove cell SHALL be shade from the sun: heat falls there as in any shade and no sunstroke or sunburn builds. It is not a roof: rain, a squall and the soak reach a player in the roots as in the open. With exactly 1 player, offline, nothing differs.

#### Scenario: Midday in the roots
- **GIVEN** a 1-player run, offline, a player with heat 60 on mangrove at 12:00 in clear weather
- **WHEN** 40 s pass
- **THEN** heat is 30

#### Scenario: Rain still falls in the roots
- **GIVEN** a player on mangrove when a squall starts
- **WHEN** the rain falls on them
- **THEN** they are not under a roof, and they soak as in the open
