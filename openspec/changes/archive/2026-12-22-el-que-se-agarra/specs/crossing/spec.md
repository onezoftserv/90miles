## ADDED Requirements

### Requirement: Who clings, on every peer
The riders who cling to a broken raft's inner tubes SHALL be part of the crossing's play state, so every client and every late joiner holds the same list as the host; a list that is malformed changes nothing and an id that is no rider is left out. Solo: the lone peer is the host.

#### Scenario: A client hears it
- **WHEN** the host's play state names rider 1 as clinging
- **THEN** the client's crossing says rider 1 clings and nobody else does

#### Scenario: The raft floats again
- **WHEN** a rider refloats the raft
- **THEN** nobody clings on any peer
