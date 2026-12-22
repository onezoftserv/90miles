## ADDED Requirements

### Requirement: Every peer reads the same ending
At the run's end every peer, a player who joined late or came back included, SHALL hold the same ending, the same scene pages, the same list of who arrived and who died of what, and the same companions' fates as the host. A companion who asked to stay SHALL be known to every peer from the moment it asks. The landing card and the libreta stay each player's own. With exactly 1 player nothing is sent.

#### Scenario: Tomás stays while the last one ashore dies
- **GIVEN** a host, a client and a late joiner on the last island, where Tomás has asked to stay
- **WHEN** the first two leave on the raft and the third dies ashore
- **THEN** all three read that Tomás stayed, no companion lost, and the same pages with his wave

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, on the last island with Tomás
- **WHEN** the player leaves on the raft and lands
- **THEN** the ending is *Solo*, Tomás stayed and nobody was lost
