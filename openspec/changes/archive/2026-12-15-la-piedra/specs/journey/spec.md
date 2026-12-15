## ADDED Requirements

### Requirement: The rocky key at island 4
The shipped journey's island 4 stop SHALL hold `reef_traps`, `lighthouse_caridad` and `rock_colony` (weights 1, 1, 1) and offer two of them, dealt by the run seed, so island 4 is a fork on every run and each run sees two of the three. Run seed 0 deals `reef_traps` and `lighthouse_caridad`. Island 4's mile, stage and act are the same whichever is taken. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 4 deals two of three
- **GIVEN** the shipped journey
- **WHEN** island 4's offers are dealt for run seeds 1 to 300
- **THEN** every deal offers two different chains of the three, each chain is offered at least 150 times and comes first at least 70 times, and no other stop holds `rock_colony`

#### Scenario: Solo sails to the rocky key
- **GIVEN** a 1-player run, offline, on island 3 where the post offers `rock_colony`
- **WHEN** the player turns the post to `rock_colony` and the crossing ends
- **THEN** the party lands on island 4 `rock_colony`
