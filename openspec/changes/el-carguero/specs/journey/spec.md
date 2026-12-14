## ADDED Requirements

### Requirement: The island 5 fork
The shipped journey's island 5 stop SHALL hold `reef_traps` (weight 1) or `wreck_freighter` (weight 1) and offer both, so island 5 is a fork on every run, as islands 3 and 4 are. Island 5's mile (50), stage and act are the same whichever is taken. Run seed 0 deals `reef_traps` first. The shipwreck reef is offered on island 5 only. While Yunior is with the party, his uncle's watch is laid beside the hull on the shipwreck reef, as it is beside an empty raft elsewhere. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 5 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 5's offers are dealt for run seeds 1 to 200
- **THEN** every deal offers `reef_traps` and `wreck_freighter`, each comes first at least 70 times, seed 0 deals `reef_traps` first, and no other stop holds `wreck_freighter`

#### Scenario: Solo sails to the wreck
- **GIVEN** a 1-player run, offline, landed on island 4
- **WHEN** the player turns the post to `wreck_freighter` and the crossing ends
- **THEN** the party lands on island 5 `wreck_freighter` at mile 50
