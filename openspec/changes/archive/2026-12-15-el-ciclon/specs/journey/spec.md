## ADDED Requirements

### Requirement: The storm key at island 5
The shipped journey's island 5 SHALL hold the reef (`reef_traps`) and the storm key (`storm_family`) in its pool, equal weights, two offered: with only these two in the pool both are offered at every seed, and a chain added to the pool later joins the same deal (two of the pool offered). The party picks at the arrow post on island 4, and run seed 0 (fixtures) keeps the reef first. The tiger stays the reef's boss; the storm key's boss is the hurricane. Island 6 stays the final bar. With exactly 1 player, offline, the lone player turns the post and lands on either.

#### Scenario: Island 5 deals the storm key
- **GIVEN** the shipped journey
- **WHEN** island 5's offers are dealt for run seeds 0 to 300
- **THEN** its pool holds the reef and the storm key; the storm key is offered in at least half of the deals and first in at least a quarter of them (with only the two in the pool: in every deal, first in about half); and seed 0 deals the reef first

#### Scenario: Solo turns the post to the storm key
- **GIVEN** a 1-player run, offline, on island 4
- **WHEN** the lone player turns the post to the storm key and the raft crosses
- **THEN** the party lands on island 5, `storm_family_5`, and the hurricane is warned
