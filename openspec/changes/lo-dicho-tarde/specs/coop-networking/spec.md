## ADDED Requirements

### Requirement: What arrives late moves nothing back
No message of the game SHALL ask the line for "loose and in order". The raft's place across the current, the places of the heavy finds being carried, the crabs and which way a crab walks travel loose, each with the host's time, the host's step or a number of its own. Whoever receives one that is older than what it has already heard about the same thing SHALL drop it, also when the newer word came by a reliable message. A client that has not yet heard of an island's finds takes no places for them. With exactly 1 player, offline, none of these is sent.

#### Scenario: A find that was already put down
- **GIVEN** a client who has heard that a drum was put down at one place
- **WHEN** an older message says it is at another
- **THEN** the drum stays where it was put down

#### Scenario: Two finds at once
- **GIVEN** a client who has just heard that one find was put down, and another still being carried
- **WHEN** the next place of the second one comes
- **THEN** the second one goes there and the first one does not move

#### Scenario: The last island's finds
- **GIVEN** a client who has just landed and has not been told of this island's finds
- **WHEN** a late message about the last island's arrives
- **THEN** nothing on this island moves

#### Scenario: The raft across the current
- **GIVEN** a client who has the raft's place at second 40 of the crossing
- **WHEN** a place of second 39.8 arrives, and then one of second 40 with the raft farther to the side
- **THEN** the first changes nothing and the second is taken

#### Scenario: A crab that was told to stop
- **GIVEN** a dead player whose crab has just been told to stand still
- **WHEN** an older "walk east" of theirs arrives
- **THEN** the crab stands still

#### Scenario: Every message of the game
- **WHEN** the modes of all the game's messages are listed
- **THEN** each one is either reliable or loose, and none is loose and in order

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, who drags a drum to the raft and crosses
- **WHEN** the run goes on
- **THEN** none of these messages is sent and everything moves as before
