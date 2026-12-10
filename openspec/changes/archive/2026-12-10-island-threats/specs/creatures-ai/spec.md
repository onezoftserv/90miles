# Spec Delta

## ADDED Requirements

### Requirement: Night raid
From island `first_raid_index` (2) of a run on, each island SHALL have one crab nest, and each night a wave of raid crabs SHALL come out of it, run by the host from `threat_tuning.tres`. The warning starts 20 to 60 s into the night, rolled from a stream seeded with the run seed and the island, so a run repeats. For the warning (24 s, 3 s less per `Journey.stage`, never under 12 s) the wave stands at the nest; then it leaves. The wave is counted as the warning starts: 2 per player at stage 0, then 3 plus the stage per player; a player with a living teammate within 5 tiles counts for three quarters; the sum is rounded, the nest's growth is added, and no wave is over 24. The wave is dealt round the party, one quarry each. It is called home 90 s after it left or when the night ends, and a warning the dawn interrupts is cancelled. Island 1 and off-graph islands have no nest and no raid. With exactly 1 player the wave is the base number: 2, 4, 5, 6 and 7 at stages 0 to 4.

#### Scenario: Solo island 1 has no raid
- **GIVEN** a 1-player run on island 1
- **WHEN** a whole night passes
- **THEN** the island has no nest, no raid crab appears and the player is not hurt

#### Scenario: Solo token raid on island 2
- **GIVEN** a 1-player run on island 2 at night
- **WHEN** the warning starts
- **THEN** 2 raid crabs stand at the nest

#### Scenario: Solo wave by stage
- **GIVEN** a 1-player island at ramp stage 4 at night
- **WHEN** the warning starts
- **THEN** 7 raid crabs stand at the nest

#### Scenario: Party wave with the grouping discount
- **GIVEN** an island at ramp stage 1 at night with two players 3 tiles apart, and the same with them 12 tiles apart
- **WHEN** the warning starts
- **THEN** 6 raid crabs stand at the nest in the first case and 8 in the second, half of them after each player

#### Scenario: Solo dawn ends the raid
- **GIVEN** a 1-player raid whose wave has left the nest
- **WHEN** dawn begins
- **THEN** every raid crab goes back to the nest and none is left on the island

#### Scenario: The same run rolls the same night
- **GIVEN** two 1-player runs with the same run seed on the same island
- **WHEN** night begins in each
- **THEN** the warning starts after the same delay in both

### Requirement: The raid is announced
Every player SHALL be warned before a raid crab can bite. While a wave stands at its nest, each peer's HUD notice row reads the tuning's warning line ("¡Ahí vienen los cangrejos!"), which returns after any refusal shown over it, and the tuning's sound plays once as the warning starts; when the wave leaves, the raid line shows for 4 s and the sound plays once more. The text carries all the information; the sound alone carries none. The warning is read from the raid crabs' synced state, so it needs no message of its own and a late joiner sees it. During the warning no raid crab moves or bites. With exactly 1 player, offline, the lone player's own HUD shows it.

#### Scenario: Solo warning precedes the wave by its lead
- **GIVEN** a 1-player island at ramp stage 1 whose warning has just started
- **WHEN** 20.8 s pass, and then 0.5 s more
- **THEN** the 4 raid crabs have not moved and the player is unhurt at the first moment, and they have left the nest at the second

#### Scenario: Solo warning line
- **GIVEN** a 1-player island whose wave stands at the nest
- **WHEN** the player's HUD is read
- **THEN** the notice row reads "¡Ahí vienen los cangrejos!", and reads it again after a refusal shown over it ends

#### Scenario: A client sees the warning and the crabs
- **GIVEN** a host and one client on an island at ramp stage 1, standing together at night
- **WHEN** the host's warning starts, and later its wave leaves
- **THEN** the client has the nest and 6 gathered raid crabs, its notice row reads the warning line and the cue has played once; then its crabs are no longer gathered, the row reads the raid line and the cue has played twice

### Requirement: Raid crab
A raid crab (`raid_crab.tres`, behavior `NIGHT_RAID`) SHALL walk 3 tiles a second on dry land only. Released, it goes for its quarry while that player is alive, out of shelter and either carries food or is within 8 tiles; otherwise for another unsheltered player within 8 tiles, else for the nearest food on the ground outside any fire's light; otherwise it holds. Next to its target for 1 s it bites for 3 health, and takes one food item the player carries, which it carries to the nest. It takes one item from food on the ground the same way. After 2 bites, with food, or when called home it returns to the nest and leaves the island there. It has no spawn rule: only a raid brings it out. The rule holds for exactly 1 player.

#### Scenario: Solo bite and theft
- **GIVEN** a 1-player night, the player at full health carrying 2 coconuts, and one released raid crab 15 tiles away
- **WHEN** 30 s pass
- **THEN** the player has 97 health and 1 coconut, and the crab is back at its nest with 1

#### Scenario: Solo player with no food is bitten twice
- **GIVEN** a 1-player night, the player carrying no food 4 tiles from a released raid crab
- **WHEN** 60 s pass
- **THEN** the player has 94 health and the crab has gone home

#### Scenario: Solo do-nothing survival at stage 4
- **GIVEN** a 1-player island at ramp stage 4, the player at full health on the landing carrying 2 coconuts
- **WHEN** the whole raid passes and the player never moves
- **THEN** the player is alive and not downed with less than 100 and at least 58 health, has no coconuts, and no raid crab is left

### Requirement: Raid counters
A lone player SHALL have these counters, each working without a teammate. A raid crab never enters water, and a player standing in water (shallows included) is never bitten or robbed by one. A raid crab never comes within 1.25 tiles of a beached raft, and a player standing within that distance is never bitten or robbed. A raid crab never enters the light of a lit fire (5 tiles), leaves it at once if a fire is lit around it, and never bites or robs a player inside it; the fire shows to patrols as before. A player who carries no food and is more than 8 tiles from every raid crab is not approached; food that was eaten cannot be taken. A raid crab is slower than a walking player and a player who keeps walking is not bitten. A fire needs a workbench as before, so on islands without one the counters are the water, the raft, the food and the walk.

#### Scenario: Solo in the shallows
- **GIVEN** a 1-player island at ramp stage 4, the player carrying 2 coconuts
- **WHEN** the player stands in the shallows from the warning until the raid is over
- **THEN** the player has 100 health and 2 coconuts, and no raid crab ever stood in water

#### Scenario: Solo on the beached raft
- **GIVEN** a 1-player night, the player carrying food and standing on a beached raft, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came within 1.25 tiles of the raft

#### Scenario: Solo by a lit fire
- **GIVEN** a 1-player night, the player carrying food 2 tiles from a lit fire, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came within 5 tiles of the fire

#### Scenario: Solo food eaten draws nothing
- **GIVEN** a 1-player night, the player carrying no food 25 tiles from a released raid crab
- **WHEN** 40 s pass, then the player picks up a coconut and 40 s more pass
- **THEN** the crab stayed more than 8 tiles away and the player was unhurt at the first moment; at the second the player has 97 health and no coconut

#### Scenario: Solo walking away
- **GIVEN** a 1-player night, the player carrying food 3 tiles from a released raid crab
- **WHEN** the player walks away at 4 tiles a second for 5 s
- **THEN** the player is unhurt and keeps the food

### Requirement: Crab nest
The nest (`crab_nest.tres`, behavior `NEST`) SHALL be dug by the tuning's rule: on the first terrain of scrub, dune, beach that has a free land cell with no water beside it, walked at least 8 tiles from the landing, at the cell whose walked distance is nearest 14; the same cell every time for a layout. Each night that ends on the island grows it by one, to at most 3; each night of growth adds 2 raid crabs to the next wave. While it is quiet a player may kick it in: a 3 s hold within 1.5 tiles that costs 15 energy (refused with less), gives 1 raw crab and 1 more per night grown, and sets the growth to 0. A kicked nest cannot be kicked again until the next night has ended, and no nest can be kicked while its wave is out. The nest, its state and whether it can be kicked are the same on every peer. One player can do all of it alone.

#### Scenario: Solo nest grows per night
- **GIVEN** a 1-player island at ramp stage 1
- **WHEN** the first night's warning starts, and after that night the second night's
- **THEN** 4 raid crabs stand at the nest the first night and 6 the second

#### Scenario: Solo kick resets the nest
- **GIVEN** a 1-player island at ramp stage 1 after two nights, by day, the player at 100 energy next to the nest
- **WHEN** the player holds interact on the nest for 3 s, and the third night's warning starts
- **THEN** the player has 85 energy and 3 raw crabs, the nest cannot be kicked again that day, and 4 raid crabs stand at the nest that night

#### Scenario: Solo kick refused
- **GIVEN** a 1-player island with a quiet nest
- **WHEN** the player tries the kick with 14 energy, from 5 tiles, and while the wave stands at the nest
- **THEN** each try is refused and costs nothing

#### Scenario: Nest placement
- **GIVEN** the coast cay, the sandbar and generated reefs
- **WHEN** the nest's cell is picked
- **THEN** it is land with no water beside it, walked at least 8 tiles from the landing, in scrub on the two handmade islands, and the same cell each time
