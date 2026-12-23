## ADDED Requirements

### Requirement: A warned shark that dies brings no pass
When the reef shark of a crossing's shark pass is gone before the strike without having been shooed, the pass SHALL bite nobody and hit no vessel, and the crossing SHALL go on. It is the same with exactly 1 player.

#### Scenario: Solo, the shark dies first
- **GIVEN** a 1-player raft crossing at integrity 100 whose warned reef shark circles before a strike at 5 s
- **WHEN** the shark is killed and the crossing passes 5 s
- **THEN** the raft is still at 100, no reef shark shows, and no error is printed
