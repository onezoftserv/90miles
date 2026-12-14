## ADDED Requirements

### Requirement: The storm key at island 5
The shipped journey's island 5 SHALL offer the reef (`reef_traps`) and the storm key (`storm_family`), equal weights, both offered: the party picks at the arrow post on island 4, and run seed 0 (fixtures) keeps the reef first. The tiger stays the reef's boss; the storm key's boss is the hurricane. Island 6 stays the final bar. With exactly 1 player, offline, the lone player turns the post and lands on either.

#### Scenario: Island 5 deals the reef and the storm key
- **GIVEN** the shipped journey
- **WHEN** island 5's offers are dealt for run seeds 0 to 300
- **THEN** each deal offers both, the storm key first in about half of them, and the reef first for seed 0

#### Scenario: Solo turns the post to the storm key
- **GIVEN** a 1-player run, offline, on island 4
- **WHEN** the lone player turns the post to the storm key and the raft crosses
- **THEN** the party lands on island 5, `storm_family_5`, and the hurricane is warned
