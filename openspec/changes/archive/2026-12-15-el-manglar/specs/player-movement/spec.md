## ADDED Requirements

### Requirement: Walking through mangrove
On a mangrove cell the player SHALL move at half their land speed in every posture (walking 2 tiles/s, running 3, crouching 1, crawling 0.5), with the same energy per second as on sand, and stay hidden in any posture. A sunstroke's speed factor applies on top. The host and every client compute it from the same terrain, so a client's prediction agrees with the host. Hardwood hammock is walked at full speed. With exactly 1 player, offline, nothing differs.

#### Scenario: Solo walks the roots
- **GIVEN** a 1-player run, offline, a player with energy 50 walking upright on mangrove
- **WHEN** they walk for 4 s
- **THEN** they moved 8 tiles, their stealth state is hidden and energy is still 50

#### Scenario: Running in the roots
- **GIVEN** a player with energy 50 on mangrove
- **WHEN** they hold run for 10 s
- **THEN** energy is 45 and they moved 30 tiles
