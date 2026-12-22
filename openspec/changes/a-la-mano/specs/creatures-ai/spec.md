## MODIFIED Requirements

### Requirement: The iguana
The iguana (`iguana`, `docs/BESTIARY.md` row 27) SHALL be a land creature of the PASSIVE_FLEE behaviour and passive disposition: 10 health, 8 damage, a reach of 1 tile, a 0.5 s windup and a 1.5 s cooldown. Its sight is 5 tiles in front and just under a third (0.3175) of that behind it, it looks round every 4–8 s, and at noon it has half its sight, half its speed and half as many glances. It notices crouching players. Its speed is 5 tiles a second, faster than a walk and slower than a run, with a leash of 9 tiles and 3 s of cowering when tired. Its catch is a 1 s hold in reach, or a press with the cast net or the snare in hand. Caught or killed, it gives 1 raw iguana. A walking player can get within reach of the catch unnoticed only from behind it at noon: from behind at any other hour, or from in front or the side at noon, it notices them first. The bestiary's "passive by day" is its disposition: it never attacks a player who has not cornered it, by day or by night. Solo: one offline player catches it from behind at noon, or runs it to its leash at noon and catches it while it cowers, or takes the bite and catches it at bay. None needs a second player.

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
