## ADDED Requirements

### Requirement: A teammate's work is shown
The host SHALL send each player's timed hold to every peer with that player's state: the work's prompt id, where the worked thing stands, the seconds held and the seconds the hold takes, or nothing when no timed hold is under way (none started, released, done, or on a thing gone or disabled). It SHALL be sent at the player's spawn, so a joiner has it. A client SHALL keep the newest such state and run its seconds on by its own clock until the next one, and SHALL show nothing for a state that is malformed, not finite, longer than 120 s or held past its length. A client SHALL NOT use, finish or cancel anything because of it; the host still runs every hold. With exactly one player, offline, the hold runs as before and nothing is sent.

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
