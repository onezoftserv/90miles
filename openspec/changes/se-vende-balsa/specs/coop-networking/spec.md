## ADDED Requirements

### Requirement: The raft for sale on every peer
The host alone SHALL keep what was left, where it is for sale, what is owed and whether it was sold, choose the cells where the man and the raft on its side stand, and tell every peer on the island on every change, those cells and whether he has called out among it; a joiner, or a player who comes back, SHALL get it as old news, with no line read again. A client's giving is asked of the host as at the other seller: it takes only what is still owed, and a refused ask is answered to the one who asked. What was left crosses with the run, and is kept in a run that is put down. With exactly 1 player, offline, nothing is sent.

#### Scenario: Two chip in
- **GIVEN** a host with 3 coconuts and a client with 2
- **WHEN** each gives theirs
- **THEN** the raft lies on the site on both peers, with the same fittings and integrity

#### Scenario: Somebody joins at the sign
- **GIVEN** a man who has been given 2 coconuts
- **WHEN** a client joins
- **THEN** they see him, his sign and the raft on its side where the host does, read that three coconuts are still owed, and he does not call out again

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player
- **WHEN** they buy the raft
- **THEN** everything applies and nothing was sent to anyone
