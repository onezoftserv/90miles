## MODIFIED Requirements

### Requirement: Only the buttons that mean something
The glass SHALL show the whole set in play; the hand, the arrows a window reads and back while one is open; back alone in a menu, and not where there is nothing to go back to. Whoever watches a friend SHALL have the arrows only with somebody else to watch, and the attack button only while it makes them a crab or ends it. A dead player's three hands SHALL always be bright, though the host may answer that there is nothing to do. The words on screen SHALL name a button by the picture on it.

#### Scenario: What a button would do
- **WHEN** a living player has nothing in reach of the hand
- **THEN** its button is dim, and pressing it does what the same button does on a gamepad

#### Scenario: Alone
- **GIVEN** exactly 1 player in a run on a phone
- **WHEN** they play
- **THEN** the attack button is on the glass and there are no arrows to change friends

#### Scenario: Dead, with one friend alive
- **GIVEN** two players, one of them dead and on a phone's glass
- **WHEN** the line says that a button makes them a crab
- **THEN** that button is on the glass, it makes the crab and ends it, and there are no arrows beside the friend's name

#### Scenario: Two friends to watch
- **GIVEN** a dead player on a phone's glass with two friends alive
- **WHEN** they read who they are watching
- **THEN** the line names the two arrows by their pictures, and both are on the glass
