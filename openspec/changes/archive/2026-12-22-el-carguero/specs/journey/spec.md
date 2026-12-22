## ADDED Requirements

### Requirement: The island 5 fork
The shipped journey's island 5 stop SHALL hold `reef_traps`, `storm_family` (`el-ciclon`) and `wreck_freighter`, weight 1 each, and offer two, so the run seed deals two of the three, as island 4 deals two of its three since `la-piedra`. Island 5's mile (52), stage and act are the same whichever is taken. Run seed 0 deals the pool as drawn, `reef_traps` then `storm_family`. The shipwreck reef is in island 5's pool only. While Yunior is with the party, his uncle's watch is laid beside the hull on the shipwreck reef, as it is beside an empty raft elsewhere. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 5 deals two of three
- **GIVEN** the shipped journey
- **WHEN** island 5's offers are dealt for run seeds 1 to 300
- **THEN** every deal offers two chains, `wreck_freighter` is offered at least 150 times and comes first at least 70 times, seed 0 deals `reef_traps` and `storm_family`, and no other stop holds `wreck_freighter`

#### Scenario: Solo sails to the wreck
- **GIVEN** a 1-player run, offline, landed on island 4, on a seed that deals the shipwreck reef
- **WHEN** the player turns the post to `wreck_freighter` and the crossing ends
- **THEN** the party lands on island 5 `wreck_freighter` at mile 52
