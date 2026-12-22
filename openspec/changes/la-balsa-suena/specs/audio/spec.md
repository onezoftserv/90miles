## ADDED Requirements

### Requirement: The vessel is heard
Each peer SHALL hear the vessel its player rides, from the crossing state every peer already holds:
- it leaves the beach with the sound its route names, once, and not for a player who joins a crossing under way;
- under way it has the voice its route names, a loop (a motor) or a sound heard again and again after a gap (oars, a dolphin, an old turtle), until it breaks or lands; a route may name none;
- each stroke of a paddle is heard as the paddler's hands are drawn pulling, from the side they paddle on, for every rider;
- it coming apart, floating again and mended with a plank are each heard;
- a player's steps aboard are the deck's, not the sand's.

What a route sounds like SHALL be data on the route, checked with the rest of the content. It SHALL work the same with exactly one player, offline, and SHALL never change the simulation: no synced property, no RPC, no dice of the game's.

#### Scenario: Solo, a boat with a motor
- **GIVEN** one offline player who leaves on La Esperanza II
- **WHEN** the crossing starts
- **THEN** the motor catches and is heard running until she lands

#### Scenario: Solo paddling
- **GIVEN** one offline player at the raft's east paddle
- **WHEN** they hold it for two seconds
- **THEN** two or three strokes are heard from the east, and none after they let go

#### Scenario: The raft comes apart
- **WHEN** the vessel's integrity reaches 0
- **THEN** one crash is heard, and no splash for each rider over it

#### Scenario: Walking on the almendrón
- **WHEN** a player walks on the car's deck at sea
- **THEN** each step is heard on tin

### Requirement: Leaks are heard
A leak opening SHALL be heard once from where it is, SHALL run as a loop while any leak on the vessel is open, louder with each one and from their side, and its plugging SHALL be heard. What open leaks drain SHALL never be heard, written or felt as a hit, on the host or on a client that hears of a second of it at once.

#### Scenario: Two leaks, solo
- **GIVEN** one offline player on a raft with two open leaks
- **WHEN** ten seconds pass
- **THEN** no hit is heard, and the water runs louder than with one

#### Scenario: Plugged
- **WHEN** the player plugs the last leak
- **THEN** a pop is heard and the water stops

### Requirement: Riders are heard
Going into the water, climbing back aboard, being tied down and being let loose SHALL be heard for every rider from where they are, a teammate's softer than the player's own. A rider the vessel's own crash or a swell already splashed SHALL not splash again.

#### Scenario: Solo, off the edge
- **GIVEN** one offline player who walks off the raft
- **WHEN** they fall in and climb back
- **THEN** a belly flop is heard, and then somebody dripping on the planks

## MODIFIED Requirements

### Requirement: Raft hit and arrival
- A hit SHALL be heard when the vessel the player rides in a crossing loses integrity to something other than its open leaks, told apart by what struck: `hit_palos` for floating sticks, `hit_rock` for a rock, `hit_big` for a squall or a waterspout, and `raft_hit` for anything else. A route whose vessel is not made of planks SHALL name its own sound, which takes the place of all but `hit_big` (a car's tin, a turtle's shell). The first value a peer sees of a vessel plays nothing.
- `arrival` SHALL play when the player's crossing ends with the player alive, and lower and softer when the current carried the vessel past its island.
- `ram_crunch` SHALL play under the loudhailer when the coast guard cutter rams the vessel.

#### Scenario: Solo raft hit
- **GIVEN** a solo player, offline, riding a raft in a crossing
- **WHEN** the raft strikes a rock and loses integrity
- **THEN** `hit_rock` plays once

#### Scenario: The same rock under a car
- **GIVEN** a solo player, offline, riding the almendrón
- **WHEN** it strikes a rock
- **THEN** `hit_metal` plays once

#### Scenario: Solo arrival
- **GIVEN** a solo player, offline, riding a crossing
- **WHEN** the crossing ends with the player alive
- **THEN** `arrival` plays once

#### Scenario: Carried past
- **GIVEN** a solo player, offline, whose raft drifted past its overshoot line
- **WHEN** they land
- **THEN** `arrival` plays once, lower
