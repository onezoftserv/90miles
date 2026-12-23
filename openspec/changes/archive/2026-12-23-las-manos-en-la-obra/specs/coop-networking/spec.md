## MODIFIED Requirements

### Requirement: A teammate's work is shown
The host SHALL send each player's timed hold to every peer with that player's state: the work's prompt id, where the worked thing stands, the seconds held and the seconds the hold takes, or nothing when no timed hold is under way (none started, released, done, or on a thing gone or disabled). While a player holds nothing and crafts at a bench, the same state SHALL carry the craft: the bench's prompt id, where the bench stands, the seconds worked, the seconds it takes and, as a fifth value, the id of the recipe. While they work a build's site or a raft job, it SHALL carry that they do and where, and nothing else: the site sends its own progress. It SHALL be sent at the player's spawn, so a joiner has it. A client SHALL keep the newest such state and run its seconds on by its own clock until the next one, and SHALL show nothing for a state that is malformed, not finite, longer than 120 s, held past its length, or whose fifth value is not a short id. A craft or a build SHALL show no ring over anybody (inventory-hud "A teammate's hold ring"): the thing filling on the bench says it (art-pass "What is made shows on the bench"), and the site its own progress. A client SHALL NOT use, finish or cancel anything because of it; the host still runs every hold. With exactly one player, offline, the hold runs as before and nothing is sent.

#### Scenario: A client sees the host's take-down
- **GIVEN** a host and a client, and the host's player holding interact on a rain catcher's take-down point
- **WHEN** the client has the host's next player state
- **THEN** on the client that player is shown working, the catcher's prompt id and place are known, and how far along it is rises with the hold

#### Scenario: Letting go
- **GIVEN** a client showing the host's player half way through a take-down
- **WHEN** the host's player lets go before it is done
- **THEN** after the next player state the client shows that player working on nothing, and the catcher still stands

#### Scenario: A bad state
- **GIVEN** a client
- **WHEN** a player state names a hold of 500 s, or a hold held past its length, or a position that is not finite
- **THEN** the client shows that player working on nothing

#### Scenario: A client sees what the host makes
- **GIVEN** a host and a client, and the host's player making a snare at a bench
- **WHEN** the client has the host's next player state
- **THEN** on the client that player is shown working at the bench, the recipe is known to be the snare's, how far along it is rises, and nothing is shown once the host's player stops or is done

#### Scenario: A client sees who works a build
- **GIVEN** a host and a client, and a fire's site on the sand
- **WHEN** the host's player works it, and then the client's own player, whose work only the host runs
- **THEN** on the client each is drawn with both hands at work, turned to the site, with no ring, until they stop

#### Scenario: A bad recipe
- **GIVEN** a client
- **WHEN** a player state names a craft whose fifth value is a number, or an id longer than 32 letters, or has a sixth value
- **THEN** the client shows that player working on nothing

#### Scenario: Solo at the bench
- **GIVEN** exactly 1 player, offline, making a snare at a bench
- **WHEN** the work goes on
- **THEN** the same is read from their own work, and nothing is sent
