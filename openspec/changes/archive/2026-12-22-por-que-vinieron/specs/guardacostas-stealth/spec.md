## MODIFIED Requirements

### Requirement: Alert
When a boat spots a player or raises a smoke or noise alert, it SHALL stop and run an alert: its loudhailer calls out what it is answering, in formal Spanish (someone in sight, a swimmer, a launch, smoke, noises, a flare or a search of the shore), and at night its light aims at the cause. A spotted swimmer is chased (Boat chase at sea). An alert whose cause is on land lands the squad when none is ashore, and lasts until the squad is back aboard. Otherwise a spotted player stays locked while visible within 10 tiles, then the light sweeps 30° round the last known position and the alert ends 20 s later unless a new spot restarts it. The boat then resumes its lap where it stopped. One player meets the same alert.

#### Scenario: Solo player spotted, hides and gets away
- **GIVEN** a solo player spotted on the sandbar at night, 3 tiles from a scrub patch
- **WHEN** they crouch on the scrub and crouch-walk through it until they are more than 2 tiles from where they hid
- **THEN** the lock breaks where they hid, the light sweeps round that place, the squad lands and searches it without finding them, and once the squad is back aboard the boat resumes its lap

#### Scenario: Out of range
- **GIVEN** a locked player at night
- **WHEN** they get more than 10 tiles from the boat
- **THEN** the lock breaks and the light sweeps round the last known position

#### Scenario: Spotted again during the search
- **GIVEN** a boat sweeping a last known position 12 s into its search, with no squad of its own ashore
- **WHEN** a player who is not hidden fills their spot meter in its light
- **THEN** that player is locked and the 20 s starts again once the lock breaks

#### Scenario: The lap waits for the alert
- **GIVEN** a boat that stops 30 s into its lap for an alert lasting 25 s
- **WHEN** the alert ends
- **THEN** the boat goes on from the same place, ends its lap 70 s later, and that loop lasted 205 s

#### Scenario: A smoke alert by day
- **GIVEN** a day fire within 6 tiles of the sea and a boat coming into sight
- **WHEN** the boat raises the smoke alert
- **THEN** it stops with no light, its loudhailer calls out, it lands the squad, and it resumes its lap once the squad is back aboard

#### Scenario: The alert is reported
- **GIVEN** a boat in sight
- **WHEN** it spots a player, or raises a smoke or noise alert
- **THEN** the alert is reported once with its cause (sight, water, smoke or noise) and the position it aims at

#### Scenario: A second boat while the squad is ashore
- **GIVEN** a coast cay with two boats, a squad from the first ashore, and the second boat in sight at night
- **WHEN** the second boat spots a player on the beach
- **THEN** it runs the plain alert and lands no squad, and the squad's last known position moves to where that player was spotted

#### Scenario: Solo, the smoke is named
- **GIVEN** a solo player's fire by the shore at night and a boat in sight
- **WHEN** the boat raises the smoke alert
- **THEN** its call window says that smoke was seen on the shore, and when it later sees the player, that they can be seen from the vessel

#### Scenario: The same reason on every peer
- **GIVEN** a host and a client
- **WHEN** the boat spots the client's player
- **THEN** the client's boat carries the same cause and both read the same line

### Requirement: The capture scene
Every whole-party capture on an island SHALL play `la_captura` on every peer. Rodríguez reads the interception act in formal Spanish and speaks Baracoa Spanish in person. After the act's heading he reads how the party was found: what began the alert that brought the boat, not what a soldier saw later. Lines address one captured player in the singular and two or more in the plural, and a party captured before in the run hears the second-capture opening. The host paces the lines, and every player is out of play while the scene plays. One player plays it alone.

#### Scenario: Alone with the captain
- **GIVEN** a solo player whose language is Spanish
- **WHEN** they are captured for the first time in the run
- **THEN** the scene's lines address them in the singular, the act is read in formal Spanish, and the scene ends with the outcome's lines

#### Scenario: Caught again
- **GIVEN** a solo run whose player was captured once and restarted
- **WHEN** they are captured again
- **THEN** the scene opens with the second-capture line

#### Scenario: Every peer reads the same line
- **GIVEN** a host and a client in a whole-party capture
- **WHEN** the scene plays
- **THEN** both peers show the same line at the same time, and neither player can move

#### Scenario: Joining during the scene
- **GIVEN** a host in a whole-party capture, its scene on its third line
- **WHEN** a client joins
- **THEN** the client sees the scene from its current line, stays out of play, and lands with the party

#### Scenario: Solo, how they were found
- **GIVEN** a solo player whose fire brought the boat and whom a soldier then saw and caught
- **WHEN** the act is read
- **THEN** its second line says "Medio de localización: humo en la costa, visible desde la embarcación."
