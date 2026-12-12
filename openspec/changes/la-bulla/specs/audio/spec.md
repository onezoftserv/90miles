# Spec Delta

## ADDED Requirements

### Requirement: Creature voices are data
A creature's sounds SHALL be fields of its `CreatureData` ("Sounds" group): a hurt sound played as its synced hit count grows, a windup sound played as its synced windup starts, a death sound played where it died, and a map from its brain's state names to the sound played as it turns to that state. Every id SHALL be a one-shot of the standard sound bank and every state name one of its brain's. A struck creature whose data names no hurt sound plays the tuning's default hit.

#### Scenario: The moray rises
- **GIVEN** a solo run with a moray 4 tiles east of the player, already seen once
- **WHEN** its synced state turns to `RISE`
- **THEN** `moray_rise` is played once, from the right, at its bank level

#### Scenario: A crab winds up and is struck
- **GIVEN** a land crab beside the player, already seen once
- **WHEN** its windup starts and grows, and later its hit count grows by one
- **THEN** `crab_click` is played once and `hit_shell` once

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing and every death puff is heard; a creature that vanished beside a puff plays its death sound. A boss's sting plays once as its bar shows and its roar as it turns enraged. A sighting's carrier plays its route's call as it shows, and a tended carrier plays the net cut and each feeding. A raft stove plays as it is lit.

#### Scenario: A kill
- **GIVEN** a reef shark 2 tiles from the player
- **WHEN** a swing kills it
- **THEN** `swing`, `creature_death` and `big_splash` are played, and no hit

#### Scenario: Far off
- **GIVEN** a reef shark beyond the hearing distance
- **WHEN** it strikes
- **THEN** nothing is played

### Requirement: The creature cues never change the simulation
The cues SHALL write nothing to the session, its bodies or its creatures, add no synced property or RPC and draw no random number.

#### Scenario: Reading only
- **GIVEN** a moray beside the solo player
- **WHEN** its state and hit count change and the cues run
- **THEN** its state, hit count, windup and place and the player's place are what they were set to
