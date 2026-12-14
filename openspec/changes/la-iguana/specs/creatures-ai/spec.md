# Spec Delta

## ADDED Requirements

### Requirement: Shy prey with a blind side, a noon and a bite
A creature with the PASSIVE_FLEE behaviour SHALL read four more things from its file, each of which defaults to the hutía's ways:
- **It looks round.** With a look-round time, it faces left or right while it rests (idle or basking), and turns to face the other way after a time drawn between the two bounds. Its facing reaches every peer, so each sees which way it looks.
- **It has a blind side.** While it rests, a player behind it (on the far side of the way it faces) is noticed only within its rear share of its sight radius (one and a half times that for a running player). Once it flees or is at bay, it notices all round.
- **It has a noon.** With a midday share below 1, from 10:00 to 16:00 on the island's clock its sight radius, its speed and how often it looks round are scaled by that share, and it rests in the state BASK instead of IDLE.
- **It may see crouchers.** A creature that notices crouching notices a crouching, crawling or diving player as it does a walker. One that does not (the hutía) never notices them.
- **It may bite when cornered.** A creature of this behaviour with damage, once it has had no step left to take for its cornered time, turns at bay (state BAY) instead of cowering. At bay, it faces the nearest player it notices. While that player is within its attack reach and on their feet, it winds up for its windup time, drawn as the creature tell, and bites for its damage, health only, with its id as the cause. It then rests its attack cooldown before it can wind up again. A player who steps out of reach drops the windup. When it is not winding up and a step away from the player it flees opens, it flees again. When it notices nobody, it rests again. Tired at its leash, it cowers and does not bite, as before.
- **A blow makes it look.** A blow that leaves it alive makes it notice the player who struck it, whatever the side or the hour, for its retreat time.

A creature with none of these set behaves exactly as the hutía did before.

#### Scenario: The hutía keeps its ways
- **GIVEN** the shipped hutía, one offline player crouching 3 tiles behind it at noon, and later the same hutía cornered against the water by a walker
- **WHEN** the creatures run
- **THEN** it does not notice the croucher, never enters BASK or BAY, cowers in the corner and never harms anyone

### Requirement: The iguana
The iguana (`iguana`, `docs/BESTIARY.md` row 27) SHALL be a land creature of the PASSIVE_FLEE behaviour and passive disposition: 10 health, 8 damage, a reach of 1 tile, a 0.5 s windup and a 1.5 s cooldown. Its sight is 5 tiles in front and a quarter of that behind it, it looks round every 4–8 s, and at noon it has half its sight, half its speed and half as many glances. It notices crouching players. Its speed is 5 tiles a second, faster than a walk and slower than a run, with a leash of 9 tiles and 3 s of cowering when tired. Its catch is a 1 s hold in reach, or a press with the cast net or the snare in hand. Caught or killed, it gives 1 raw iguana. A walking player can get within reach of the catch unnoticed only from behind it at noon: from behind at any other hour, or from in front or the side at noon, it notices them first. The bestiary's "passive by day" is its disposition: it never attacks a player who has not cornered it, by day or by night. Solo: one offline player catches it from behind at noon, or runs it to its leash at noon and catches it while it cowers, or takes the bite and catches it at bay. None needs a second player.

#### Scenario: Solo, from behind at noon
- **GIVEN** an iguana resting at noon and facing east, and one offline player walking up to it from the west
- **WHEN** the player stands 0.8 tiles behind it and holds the catch for 1 s
- **THEN** it has not moved, the player holds 1 raw iguana and it is gone

#### Scenario: Solo, from behind before noon
- **GIVEN** the same iguana and player at 08:00
- **WHEN** the player walks up behind it
- **THEN** it bolts while they are still more than 1.2 tiles away, beyond their reach

#### Scenario: Solo, from in front at noon
- **GIVEN** an iguana basking at noon and facing east, and one offline player walking at it from the east
- **WHEN** the player comes within 2.5 tiles
- **THEN** it bolts at half its speed, slower than a walk

#### Scenario: Solo, crouching does not fool it
- **GIVEN** an iguana resting at 08:00 and facing east, and one offline player crouching 4 tiles east of it
- **WHEN** the creatures run for 1 s
- **THEN** it bolts away from them

#### Scenario: Solo, cornered, it bites
- **GIVEN** an iguana in a corner of land with water on two sides, and one offline player walking at it until they stand within a tile of it
- **WHEN** the creatures run for 3 s
- **THEN** it is at bay facing the player, it has bitten them twice for 8 health each (16 in all) with the cause `iguana`, and it never entered the water

#### Scenario: Solo, tired, it does not bite
- **GIVEN** one offline player running two tiles behind an iguana at noon on open ground
- **WHEN** it has run its leash and the player steps beside it
- **THEN** it cowers, does not bite, and a completed hold catches it

#### Scenario: A blow from behind
- **GIVEN** an iguana basking at noon, and one offline player 0.8 tiles behind it with a fist that leaves it alive
- **WHEN** they strike it
- **THEN** it flees away from them

### Requirement: Iguanas on the rocky key and the storm key
A creature post rule SHALL stand 2 or 3 iguanas on every island generated from `rock_colony` (standard or quarry) or `storm_family`. Each stands on rock, dune or scrub, at least 6 tiles walked from the landing and more than 3 tiles from anything else that stands there and from each other. The rule comes after every other post rule, so no other island's posts move. With exactly 1 player nothing differs.

#### Scenario: Two keys, iguanas on both
- **GIVEN** island 4 of `rock_colony` and island 5 of `storm_family`, each built for a 1-player run, offline, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** their creature posts are placed
- **THEN** each island stands 2 or 3 iguanas on rock, dune or scrub, at least 6 tiles walked from the landing, and every other post on those islands is the one it stands when the iguana rule is left out; no reef, lighthouse or mangrove island stands an iguana
