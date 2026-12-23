## ADDED Requirements

### Requirement: How an encounter ended waits its turn
While the crossing's line row says something else, the words for how an encounter ended (taken, or left behind) SHALL keep, up to 20 s, and then be shown for the encounter's own line time. Which line has the row SHALL not change: a danger called goes first. Shown once, they are done. A rider who joins later SHALL not read them. With exactly 1 player, offline, the same holds.

#### Scenario: Solo loses the castaway as a rock hits
- **GIVEN** one offline player on a raft crossing whose castaway has just drifted past untaken
- **WHEN** the row says for 6 s that the raft was struck
- **THEN** the row then says that the castaway fell behind, for its usual time, and once only
