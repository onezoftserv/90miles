## ADDED Requirements

### Requirement: A launched raft drops late messages
A raft's copy on a client SHALL ignore a message from the host that reaches it after it was launched and taken off the island, without an error.

#### Scenario: The locker unloads as the raft launches
- **GIVEN** a raft with a locker holding two cocos, and a host and a client
- **WHEN** the raft launches and the host's locker message reaches the client's copy after it left the island
- **THEN** the message is dropped, no error is logged, and the cocos cross with the raft

#### Scenario: Solo
- **WHEN** one player launches a raft offline
- **THEN** no message is sent and nothing changes
