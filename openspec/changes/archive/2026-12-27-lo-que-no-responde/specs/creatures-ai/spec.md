## MODIFIED Requirements

### Requirement: Perch ride details
The `perch_ride` creature SHALL circle for its circle time, then land on its pick. Its first theft roll comes 60 s after it lands; a roll that falls while it is not perched is skipped. A shoo with nobody else aboard makes it circle for 5 s and land on the same rider. If its rider dies, it picks again among the riders aboard. Its shoo is offered only while it is perched: circling, hopping or waiting over a swimmer it answers no press, so no prompt names it. With exactly 1 player, the pick is that player.

#### Scenario: Solo theft roll timing
- **GIVEN** a 1-player final crossing whose player holds 3 food items, with the dice always succeeding
- **WHEN** the galleguito lands and 59 s pass, then 1 s more, then 60 s more
- **THEN** nothing was taken after 59 s, one item after 60 s, and two after 120 s

#### Scenario: Solo shoo and re-land
- **GIVEN** a 1-player final crossing with the galleguito perched on the player
- **WHEN** the player shoos it
- **THEN** it circles for 5 s and lands on the player again, and a theft roll that fell in those 5 s took nothing

#### Scenario: Waiting over a swimmer
- **GIVEN** a 1-player final crossing with the galleguito perched and the player thrown into the water
- **WHEN** the player climbs back aboard
- **THEN** it waited overhead while the player swam, took nothing then, and lands on the player again

#### Scenario: Nothing to press over a swimmer
- **GIVEN** a 1-player final crossing whose raft broke up, the player swimming and the galleguito waiting overhead
- **WHEN** the HUD is drawn
- **THEN** no prompt offers to shoo it

### Requirement: Crab nest
The nest (`crab_nest.tres`, behavior `NEST`) SHALL be dug by the tuning's rule: on the first terrain of scrub, dune, beach that has a free land cell with no water beside it, walked at least 8 tiles from the landing, at the cell whose walked distance is nearest 14; the same cell every time for a layout. Each night that ends on the island grows it by one, to at most 3; each night of growth adds 2 raid crabs to the next wave. While it is quiet a player may kick it in: a 3 s hold within 1.5 tiles that costs 15 energy (refused with less, and the prompt says so before the hold: "Sin fuerzas: come o descansa."), gives 1 raw crab and 1 more per night grown, and sets the growth to 0. A kicked nest cannot be kicked again until the next night has ended, and no nest can be kicked while its wave is out. The nest, its state and whether it can be kicked are the same on every peer. One player can do all of it alone.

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

#### Scenario: The raid does not mend a kick
- **GIVEN** one offline player who kicked the nest by day
- **WHEN** that night's raid comes and goes home
- **THEN** the nest cannot be kicked again before the night has ended
