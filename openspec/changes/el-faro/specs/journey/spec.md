## ADDED Requirements

### Requirement: The shipped forks
The shipped journey (`journey.tres`) SHALL give every island a stop: islands 1, 2, 3, 5 and 6 hold their main line alone (sandbar, coast cay, `reef_traps`, `reef_traps`, `reef_traps`), and island 4 holds `reef_traps` (weight 1) or `lighthouse_caridad` (weight 1) and offers both, so it is a fork on every run. Island 4's mile (35), stage (1) and act are the same whichever is taken. Run seed 0 deals `reef_traps` first. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 4 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 4's offers are dealt for run seeds 1 to 200
- **THEN** every deal offers `reef_traps` and `lighthouse_caridad`, each comes first at least 70 times, and seed 0 deals `reef_traps` first

#### Scenario: Solo sails to the lighthouse
- **GIVEN** a 1-player run, offline, landed on island 3
- **WHEN** the player turns the post to `lighthouse_caridad` and the crossing ends
- **THEN** the party lands on island 4 `lighthouse_caridad` at mile 35, stage 1
