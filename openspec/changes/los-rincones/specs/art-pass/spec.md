## MODIFIED Requirements

### Requirement: Work lands visibly
While a thing is being worked, each peer SHALL land a tick on it soon after the work starts and then on a steady beat, from state that peer already holds: a player's timed hold where holds are run (solo and the host, for every player), the peer's own timed hold as its prompt times it, and a build or raft job whose shared progress is rising, whoever works it. A tick SHALL shift the worked thing's sprites by at most two pixels and put them back within the tuning's wobble time, SHALL throw two or three small chips in the colours of the work's material, and SHALL play the material's tick sound from the side the work is on, quieter with distance. A row MAY give a phrase of sounds instead, taken one a tick from the start of the work and from the top again (a build and a raft job: knocked, sawn and nailed by turns, never one sound more than four times running). The material SHALL be the tuning row that lists the work's prompt id; work no row lists SHALL show nothing. The camera SHALL NOT move. A client SHALL also land a teammate's timed hold from the state the host sends for that player (coop-networking "A teammate's work is shown"): the thing worked is the client's own interactable standing within 4 px of the sent place, and the material is the row for the sent prompt id. This SHALL work the same with exactly one player, offline.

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

#### Scenario: A teammate's take-down on a client
- **GIVEN** a host and a client, and the host's player holding interact on a rain catcher's take-down point
- **WHEN** the client has the host's state and the first-tick time has passed
- **THEN** the client's copy of the catcher ticks in wood

#### Scenario: Solo, a long build
- **GIVEN** one offline player who builds for thirty ticks
- **WHEN** the ticks land
- **THEN** at least three different sounds are heard, and none more than four times in a row
