## ADDED Requirements

### Requirement: The resort's generator
A POI that names a generator SHALL stand one on its cell on every peer: the resort's generator shed does. A player carrying the generator's fuel item (a fuel jug) holds interact 6 s to pour the whole jug in and start it, 75 s of running for each use left in the jug (the jug in hand first); with fuel left the same hold starts it with no jug, and while it runs a short hold (half a second) stops it, its fuel kept. With no fuel and no jug the prompt says it needs fuel and a press does nothing. It burns fuel while it runs, day or night, and stops when the fuel is gone. While it runs in a lit phase, a light stands on the floor of the POI the generator lights (the hotel), or on the generator when that POI is not on the island. One player offline: the same.

#### Scenario: Solo starts the generator at nightfall
- **GIVEN** one offline player on the resort at night, carrying a full fuel jug (4 uses), at the generator shed
- **WHEN** they hold interact 6 s
- **THEN** the jug is gone, the generator runs with 300 s of fuel, and a light stands in the middle of the hotel's floor

#### Scenario: No jug, no start
- **GIVEN** one offline player with no fuel jug at the generator, which has no fuel
- **WHEN** they press interact
- **THEN** the prompt says it needs fuel, and nothing starts

#### Scenario: Stopped and started again
- **GIVEN** a generator running with 200 s of fuel
- **WHEN** a player holds interact half a second, then holds it 6 s
- **THEN** it stops with 200 s of fuel, then runs again with no jug spent

#### Scenario: The fuel runs out
- **GIVEN** a generator running with 10 s of fuel at night
- **WHEN** 11 s pass
- **THEN** it has stopped, the hotel's light is gone, and every player on the island read that the fuel ran out

#### Scenario: No light by day
- **GIVEN** a generator running by day
- **WHEN** the island is drawn
- **THEN** no light stands on the hotel, and the fuel still burns

### Requirement: El apagón
The apagón (`el_apagon`) SHALL be a set piece anchored at the generator's POI that stands on a stay at the resort when its roll holds (its `chance` 0.5 on dice of its own from the run seed, the island's number and its id; never at run seed 0). On such a stay, the first moment the generator runs at night and either a creature of the island's pack hunts a player or the piece's trigger holds (the night from midnight), the host applies its start effect `LIGHTS_OUT`: the generator is cut, its light goes out on every peer, and every player on the island reads that the power went. A cut generator burns no fuel and starts with nothing but a fix: a player holds interact 10 s at it (divided by the best repair speed of a companion near it), and it runs again on the fuel it had. Once a stay. One player offline: the same.

#### Scenario: The pack sets out and the light goes
- **GIVEN** one offline player on the resort at night with the apagón standing, the generator running, the player 20 tiles from the hotel
- **WHEN** a feral dog sets out after the player
- **THEN** the generator is cut, the hotel's light is gone, and the player read "¡Se fue la luz!"

#### Scenario: Midnight with no hunt
- **GIVEN** the same with no dog hunting
- **WHEN** the clock reaches midnight
- **THEN** the generator is cut

#### Scenario: Fixed in the dark
- **GIVEN** a cut generator with 150 s of fuel
- **WHEN** a player holds interact 10 s at it
- **THEN** it runs with 150 s of fuel, the hotel's light is back, and it is not cut again that stay

#### Scenario: A stay without it
- **GIVEN** a stay whose roll leaves the apagón out, or run seed 0
- **WHEN** the generator runs through the night with dogs hunting
- **THEN** it is never cut
