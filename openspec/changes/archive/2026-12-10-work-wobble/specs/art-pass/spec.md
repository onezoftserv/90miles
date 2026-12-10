# Spec Delta

## ADDED Requirements

### Requirement: Work lands visibly
While a thing is being worked, each peer SHALL land a tick on it soon after the work starts and then on a steady beat, from state that peer already holds: a player's timed hold where holds are run (solo and the host, for every player), the peer's own timed hold as its prompt times it, and a build or raft job whose shared progress is rising, whoever works it. A tick SHALL shift the worked thing's sprites by at most two pixels and put them back within the tuning's wobble time, SHALL throw two or three small chips in the colours of the work's material, and SHALL play the material's tick sound from the side the work is on, quieter with distance. The material SHALL be the tuning row that lists the work's prompt id; work no row lists SHALL show nothing. The camera SHALL NOT move. This SHALL work the same with exactly one player, offline. A client is not told of a teammate's timed hold that is not a build, and need not show it.

#### Scenario: A take-down, solo
- **GIVEN** one offline player holding interact on a rain catcher's take-down point
- **WHEN** the hold has lasted the first-tick time
- **THEN** the catcher's sprites shift by a pixel and return, two or three chips in wood colours fly, and the wood tick is heard

#### Scenario: A build somebody else works
- **GIVEN** a peer on which nobody holds anything and a build site whose shared progress is rising
- **WHEN** the progress has risen for the first-tick time
- **THEN** the site ticks in wood on that peer, and stops ticking once the progress has stopped for the tuning's linger

#### Scenario: Not labour
- **GIVEN** a player holding interact on something whose prompt id no material lists (taking water, talking, a rite)
- **WHEN** the hold runs
- **THEN** nothing wobbles, no chip flies and no tick is heard

#### Scenario: The camera
- **GIVEN** any tick
- **WHEN** it lands
- **THEN** the player's camera has not moved

### Requirement: Work tells respect Reducir destellos
With "Reducir destellos" on, a tick SHALL NOT move any sprite and SHALL NOT throw chips; its sound SHALL still play.

#### Scenario: Reduced
- **GIVEN** "Reducir destellos" on and a player holding a take-down
- **WHEN** ticks land
- **THEN** the structure's sprites stay where they are, no chip is in the air and each tick is heard

### Requirement: Work tells never change the simulation
The work tells SHALL read only state the peer already holds, SHALL write nothing to the session, its players, structures, sites or interactables, SHALL add no synced property and no RPC, and SHALL draw their random numbers from their own generator. The only nodes they move SHALL be drawing sprites, which they put back.

#### Scenario: Same run with and without them
- **GIVEN** the same solo run stepped twice with the same intents, once with the work tells and once without
- **WHEN** every frame's player, meters, inventory, synced state, creatures, structures, sites, pick-ups and sky are compared
- **THEN** they are equal on every frame
