## ADDED Requirements

### Requirement: What works by itself is heard
Each peer SHALL play, from where it happens: `cup_ready` as a solar still or a rain catcher holds one cup more, `trap_full` as a fish trap has its catch, `box_lands` as the patrol plane's box touches the ground, `look_out` as somebody reaches the top of a lookout, and `swim_party` again and again (`swim_gap_s`) while the patrol's crew swims. The first sight of anything makes no sound. These sounds SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a cup of water
- **GIVEN** one offline player beside a rain catcher
- **WHEN** it fills one cup, and the player takes it
- **THEN** `cup_ready` is heard once

### Requirement: What is worn is heard
As this peer's own player puts something on, `wear_on` SHALL be heard, and as they take it off the same sound, lower and softer. What they no longer have was not taken off and SHALL make no such sound.

#### Scenario: Solo, a hat
- **GIVEN** one offline player with a hat in the bag
- **WHEN** they put it on, take it off, put it on again and lose it
- **THEN** `wear_on` is heard three times, the second lower

### Requirement: The next act is heard
As the HUD's row of miles shows the name of the next act, `act_change` SHALL be heard once.

#### Scenario: Solo, into the next act
- **GIVEN** one offline player who lands on the first island of an act
- **WHEN** the arrival's card leaves and the row shows the act's name
- **THEN** `act_change` is heard once

### Requirement: A loss that goes on is not an alarm clock
While health keeps draining, `hurt_drain` SHALL be heard as it starts and then no oftener than every `drain_sound_gap_s`, in the listener's own time. The glow on the bar follows the drain as before.

#### Scenario: Solo, an open wound
- **GIVEN** one offline player who loses a little health every second
- **WHEN** 20 seconds pass
- **THEN** `hurt_drain` is heard at most twice

## MODIFIED Requirements

### Requirement: The surf comes from the shore
Each peer SHALL work out, from the island's terrain around its own player, how far the nearest sea tile is and to which side the sea lies, and SHALL ask the audio service for the surf loop at a level that is full within the tuning's near distance of the sea, falls as the distance grows and is 0 at the tuning's far distance or with no sea within the tuning's reach. The surf SHALL be heard from the side the sea lies on: to the right with the sea to the east, to the left with the sea to the west, centred when the sea lies equally to both sides. The night SHALL NOT lower the surf. On a ground with a share of its own (`surf_shares`: a hull, a buoy's deck) only that share of it SHALL be heard. This SHALL work the same with exactly one player, offline.

#### Scenario: Walking to the sea in the dark, solo
- **GIVEN** one offline player at night on a beach with the sea to the east
- **WHEN** the player walks east
- **THEN** the surf is asked for louder at each tile nearer the sea, and from the right

#### Scenario: The sea to the west
- **GIVEN** a player near a shore that lies to the west
- **WHEN** the peer reads the ground
- **THEN** the surf is heard from the left

#### Scenario: Deep inland
- **GIVEN** a player with no sea tile within the tuning's reach
- **WHEN** the peer reads the ground
- **THEN** the surf is asked down to 0

#### Scenario: The middle of a small cay
- **GIVEN** a player with the sea equally near on every side
- **WHEN** the peer reads the ground
- **THEN** the surf is heard from the centre

#### Scenario: Solo, inside the wreck
- **GIVEN** one offline player four tiles from the sea
- **WHEN** they stand on the wreck's plates in place of sand
- **THEN** the surf is asked for at less than half of what it was

### Requirement: Each island has its own bed
Beside the surf, the inland bed and the lagoon, a kind of ground MAY have a bed of its own, as rows of the ambience's data (`MonteTuning.beds`: the loop, the grounds, the near and far distances, the day and night levels). Each peer SHALL hear it by the distance from its own player to the nearest cell of those grounds, and not on a crossing, dead or gone. A row that is the sea on that ground SHALL also fall with the distance to the sea and be heard from the sea's side. A row MAY name the islands it is heard on (`only_on`: the id of a layout, a chain or a chain's variant), and with no ground it is the air of the whole island. The reef flats crackle; the wreck's deck and the buoy's have the iron; the river mouth has its river; the secret cay has a tone of its own. The mangrove has one by day and its frogs at night (the hammock too); the cliff has the waves breaking on it. It SHALL work the same with one offline player.

#### Scenario: Solo in the mangrove, day and night
- **GIVEN** one offline player on a beach eight tiles from the mangrove
- **WHEN** they walk into it by day, and night comes
- **THEN** its bed goes from silent to full, and at night the frogs are heard and the bed falls

#### Scenario: A cliff with no sea
- **GIVEN** a cliff inland, and one with the sea at its foot to the east
- **WHEN** a solo player stands on each
- **THEN** the waves are heard only on the second, from the right

#### Scenario: Solo, a river and a pond
- **GIVEN** one offline player beside brackish water
- **WHEN** the island is the mangrove, and then its river mouth
- **THEN** `river_run` is heard only on the second

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing is heard, and every death puff of an animal; the puff of a thing that came apart plays `take_apart`, or `washed_off` while the hurricane blows, and never the animals' sound; a creature that vanished beside a puff plays its death sound. A swing or puff freed before its cue runs is passed over, with nothing heard and nothing logged. A boss's sting plays once as its bar shows and its roar as it turns enraged. A sighting's carrier plays its route's call as it shows, and a tended carrier plays the net cut and each feeding. A raft stove plays as it is lit.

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

#### Scenario: Solo, a camp piece taken down
- **GIVEN** one offline player who takes down a rain catcher
- **WHEN** it comes apart
- **THEN** `take_apart` is heard and `creature_death` is not
