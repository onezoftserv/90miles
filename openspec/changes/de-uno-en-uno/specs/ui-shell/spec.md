## ADDED Requirements

### Requirement: Friends complain one at a time
On each peer's screen, a teammate's spoken meter line (steps, wounds, what is killing them, swimming and water know-how) SHALL wait while another player within the tuning's turn distance (7 tiles, `game/resources/meter_voice_tuning.tres`) has a speech bubble, and SHALL be said once nobody near them is speaking, if what it speaks of still holds. The line of the screen's own player SHALL never wait for a teammate. Nothing is sent and the simulation never changes. Solo there is no teammate, so every line shows as soon as it is due.

#### Scenario: Two friends get thirsty at once
- **GIVEN** a host and a client standing side by side
- **WHEN** the thirst of both falls to 45 in the same frame
- **THEN** each screen shows only its own player's line, and the friend's line once that one is gone

#### Scenario: Far apart
- **GIVEN** a host and a client more than 7 tiles from each other
- **WHEN** the thirst of both falls to 45 in the same frame
- **THEN** both lines show at once

#### Scenario: Solo
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** their thirst falls to 45
- **THEN** their line shows at once
