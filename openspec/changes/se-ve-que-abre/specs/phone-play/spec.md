## ADDED Requirements

### Requirement: A phone shows that the game is opening
On a phone the first picture SHALL come before the game is made ready, and something in it SHALL move until the title comes: the game's raft where the phone's own start had it, a small raft that sails nine marks under it, and a line in the player's language. The services that are always there SHALL NOT bring the island, the session or the HUD with them. On Windows the start SHALL stay as it is.

#### Scenario: Opening alone on a slow phone
- **GIVEN** exactly 1 player and no network
- **WHEN** they tap the icon on a phone that takes half a minute to make the game ready
- **THEN** within a few seconds the small raft moves under the big one
- **AND** the title comes when the game is ready, with nothing to press

#### Scenario: The second time
- **WHEN** the same phone opens the game again
- **THEN** the small raft arrives about when the title does

#### Scenario: Every scene is whole, on a phone and on a computer
- **WHEN** the game has been made ready, in the order of either
- **THEN** no scene that a script holds is empty

#### Scenario: Somebody names the island in a service
- **WHEN** a script that an autoload brings with it names the session, a player's body or the HUD
- **THEN** a test fails and says by which scripts it got there
