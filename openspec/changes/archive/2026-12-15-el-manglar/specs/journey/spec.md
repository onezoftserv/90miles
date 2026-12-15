## ADDED Requirements

### Requirement: The island 3 fork
The shipped journey's island 3 stop SHALL hold `reef_traps` (weight 1) or `mangrove_maze` (weight 1) and offer both, so island 3 is a fork on every run, as island 4 is (the reef or the lighthouse key). Island 3's mile (20), stage and act are the same whichever is taken; the second act opens there under the name "Los cayos" ("The keys"). Run seed 0 deals `reef_traps` first. The mangrove is offered on island 3 only. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 3 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 3's offers are dealt for run seeds 1 to 200
- **THEN** every deal offers `reef_traps` and `mangrove_maze`, each comes first at least 70 times, seed 0 deals `reef_traps` first, and no other stop holds `mangrove_maze`

#### Scenario: Solo sails into the mangrove
- **GIVEN** a 1-player run, offline, landed on the coast cay
- **WHEN** the player turns the post to `mangrove_maze` and the crossing ends
- **THEN** the party lands on island 3 `mangrove_maze` at mile 20, where the second act "Los cayos" opens
