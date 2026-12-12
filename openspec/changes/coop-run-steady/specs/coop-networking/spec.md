## ADDED Requirements

### Requirement: Island messages reach players in the run
The host SHALL send a node's own messages for the island (a raft, its locker and stove, a synced build site) only to clients that have a player in the run. A client still joining gets that node's state once it has built the host's island and asks for it. Exactly 1 player, offline, sends nothing.

#### Scenario: A joiner without the raft yet
- **GIVEN** a host whose beached raft has a locker and a stove, and a client connecting that has no raft yet
- **WHEN** the host's locker and stove send their state as the client connects
- **THEN** nothing reaches the client for the raft, no error is logged there, and the client joins the run

#### Scenario: A raft launched with its locker
- **GIVEN** a host and a client, and a built raft with el cajón holding 2 cocos
- **WHEN** the raft launches and the client frees its raft as it hears the departure
- **THEN** no message for that raft reaches the client afterwards and no error is logged there
