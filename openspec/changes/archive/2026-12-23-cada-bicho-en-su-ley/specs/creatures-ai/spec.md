## MODIFIED Requirements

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

#### Scenario: The raid does not mend a kick
- **GIVEN** one offline player who kicked the nest by day
- **WHEN** that night's raid comes and goes home
- **THEN** the nest cannot be kicked again before the night has ended

### Requirement: Stirred in steps
A creature's data SHALL be able to give it stir rules (`stir`): a radius, a gain per second for a player walking, running or swimming inside it that falls to nothing at the radius, a gain for a noise on the world's bus that reaches it, and a drain. A creature without them is stirred by nothing. The host SHALL keep one meter per such creature, filled only by players it sees moving (a crouch, a crawl, a float, a dive and standing still add nothing) and never by anything a client reports, and SHALL sync the step the meter stands at (calm, rustle, alert, swarm), which every peer draws on the creature. A brain MAY put its creature past stirring: the crab nest is stirred only while quiet.

#### Scenario: Solo runs beside the crab nest
- **GIVEN** one offline player beside a quiet crab nest by day
- **WHEN** they run back and forth one tile from it
- **THEN** the nest shows rustle, then alert, then swarm, in that order, within 6 s

#### Scenario: Solo crouches past
- **GIVEN** one offline player one tile from a quiet crab nest
- **WHEN** they move crouched beside it for 20 s
- **THEN** its meter is still 0 and nothing comes out

#### Scenario: Solo walks straight past
- **GIVEN** one offline player walking a straight line that passes one tile from the nest
- **WHEN** they have passed
- **THEN** the nest never got past rustle and nothing came out

#### Scenario: Left alone it settles
- **GIVEN** a crab nest that one offline player ran past until it rustled
- **WHEN** the player stands still for 6 s
- **THEN** the nest is calm again

#### Scenario: A kicked-in nest
- **GIVEN** a crab nest one offline player has just kicked in
- **WHEN** they run beside it for 4 s
- **THEN** it stays calm and nothing comes out

#### Scenario: Noise during a swarm is not saved up
- **GIVEN** one offline player who set off a crab nest and struck the crabs beside it
- **WHEN** they walk away and the swarm ends
- **THEN** the meter starts again from 0 and the nest does not swarm again

### Requirement: Fed from the hand
A creature's `ITEM_FED` counters SHALL name what it takes, by item id or item tag. For a player whose item in hand a creature takes, the creature's prompt SHALL be the feeding verb and a press SHALL hand one unit over, on the host, within the counter's radius; for any other player the creature offers its own verb as before. A creature that is asleep takes nothing. A creature that moves and whose counter answers with SLEEP SHALL take the item itself from the first living player who comes within the counter's radius with it in hand.

#### Scenario: Solo baits the crab nest
- **GIVEN** one offline player beside a quiet crab nest with 2 sleepy baits, one in hand
- **WHEN** they read the prompt and press
- **THEN** the prompt named the bait and not the kick, the press took no hold, the nest is asleep and not kicked in, and 1 bait is left; a second press on the sleeping nest takes no bait

#### Scenario: Solo swimmer with bait in hand
- **GIVEN** one offline bleeding swimmer floating 2 tiles from a reef shark with sleepy bait in hand
- **WHEN** 0.2 s pass
- **THEN** the shark is asleep and the bait is gone; for the next 8 s the shark does not move and the swimmer loses no health

#### Scenario: The unit in hand goes
- **GIVEN** one offline player with a fresh fish in one slot and a nearly spoiled one in hand
- **WHEN** they feed the stray
- **THEN** the one in hand is used up and the fresh one stays

### Requirement: Struck
A creature whose data has health SHALL lose health when the host lands a player's hit on it, and every peer SHALL see it flash white. A struck creature that lives SHALL react through its brain: one that chases turns on its attacker and calls its kind, a gull flies off, a sleeper wakes. At no health left it SHALL die: its loot and anything it stole land where it stood, what it stole with the freshness and uses it was taken with, the run counts the kill, every peer sees a puff, and it is removed on every peer. It never dies twice. People and creatures with no health SHALL never be struck. Solo: one offline player's hit follows the same rules.

#### Scenario: A struck crab calls its kind
- **GIVEN** two land crabs near a lone player
- **WHEN** the player strikes one and it lives
- **THEN** both crabs chase that player

#### Scenario: A kill drops the meat
- **GIVEN** a lone player with a knife next to a land crab that has not seen them
- **WHEN** the player swings
- **THEN** the crab dies, one raw crab lies where it stood, and the run's record counts one land crab killed

#### Scenario: The guard is not fought
- **GIVEN** a soldier of the shore squad next to a player with a machete
- **WHEN** the player swings
- **THEN** nothing is struck

#### Scenario: A struck shark turns back
- **GIVEN** one offline swimmer a reef shark has circled and let be
- **WHEN** they hit it, its fin down
- **THEN** it comes for them again

#### Scenario: The stolen fish comes back as it was
- **GIVEN** one offline player and a raid crab carrying a fish nearly spoiled
- **WHEN** they kill the crab
- **THEN** the fish lies there as near to spoiling as it was taken
