## MODIFIED Requirements

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing and every death puff is heard; a creature that vanished beside a puff plays its death sound. A swing or puff freed before its cue runs is passed over, with nothing heard and nothing logged. A boss's sting plays once as its bar shows and its roar as it turns enraged. A sighting's carrier plays its route's call as it shows, and a tended carrier plays the net cut and each feeding. A raft stove plays as it is lit.

#### Scenario: A kill
- **GIVEN** a reef shark 2 tiles from the player
- **WHEN** a swing kills it
- **THEN** `swing`, `creature_death` and `big_splash` are played, and no hit

#### Scenario: Far off
- **GIVEN** a reef shark beyond the hearing distance
- **WHEN** it strikes
- **THEN** nothing is played

#### Scenario: Gone before it was heard
- **GIVEN** a solo run
- **WHEN** a swing arc and a death puff are freed in the frame they appear
- **THEN** nothing is played and no error is logged
