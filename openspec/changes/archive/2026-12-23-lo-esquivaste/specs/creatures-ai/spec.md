## ADDED Requirements

### Requirement: A dodge counts on every line
A strike with a tell at a player who joined SHALL land no sooner than that player's line, there and back, after its tell is full: `windup` stays at 1 for that time and the strike then lands by its own rules, on whoever is still in its reach. The host SHALL measure the line from the newest of its physics steps each of the client's messages says it has seen, as the mean and usual unevenness of about the last half second, and wait at most 0.35 s. An animal that travels while it warns (the sharks, the hammerhead, the needlefish) SHALL arrive when it always did and hold only its harm. The soldiers' hold before a capture and the boat's before a haul SHALL last that much longer. For the host's own player, and so solo, nothing waits: every strike lands as its tell fills.

#### Scenario: A friend steps back in time on a slow line
- **GIVEN** a client whose messages answer 0.2 s late and a moray with a 0.7 s tell that has risen at them
- **WHEN** their step out of its reach comes to the host 0.8 s after it rose
- **THEN** the moray, which was drawn striking at 0.7 s, bites the air

#### Scenario: A friend who stays
- **GIVEN** the same client and moray
- **WHEN** they stand where they are
- **THEN** it bites 0.9 s after it rose, as hard as ever

#### Scenario: A friend who gets ashore as the shark strikes
- **GIVEN** a bleeding client in the water whose line is 0.2 s there and back, and a reef shark whose circle ends
- **WHEN** it is at them with its jaws out and they are out of the water before 0.2 s are over
- **THEN** it has bitten the water, and swims off

#### Scenario: Solo
- **GIVEN** one offline player next to a moray, a land crab or a released raid crab, or circled by a shark
- **WHEN** its tell is full
- **THEN** it strikes on that frame

#### Scenario: A message that lies
- **GIVEN** a client that always says it has seen the host's first step only
- **WHEN** an animal strikes at it
- **THEN** the strike waits 0.35 s and no more
