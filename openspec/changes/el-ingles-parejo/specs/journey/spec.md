## MODIFIED Requirements

### Requirement: The island 3 fork
The shipped journey's island 3 stop SHALL hold `reef_traps` (weight 1), `mangrove_maze` (weight 1) and `rock_colony` (weight 0.25) and offer two of them, dealt by the run seed, so island 3 is a fork on every run. Island 3's mile (20), stage and act are the same whichever is taken; the second act opens there under the name "Los cayos" ("The cays"). Run seed 0 deals `reef_traps` and `mangrove_maze`. A run offered the mangrove or the rocky key at island 3 is not offered it again at island 4. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 3 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 3's offers are dealt for run seeds 1 to 2,000
- **THEN** every deal offers two different chains of the three, `mangrove_maze` is offered on at least 1,600 seeds, `rock_colony` on 400 to 800 seeds, and seed 0 deals `reef_traps` then `mangrove_maze`

#### Scenario: Solo sails into the mangrove
- **GIVEN** a 1-player run, offline, landed on the coast cay
- **WHEN** the player turns the post to `mangrove_maze` and the crossing ends
- **THEN** the party lands on island 3 `mangrove_maze` at mile 20, where the second act "Los cayos" opens

#### Scenario: Solo sails to the rocky key at island 3
- **GIVEN** a 1-player run, offline, landed on the coast cay, where island 3's post offers `rock_colony`
- **WHEN** the player turns the post to `rock_colony` and the crossing ends
- **THEN** the party lands on island 3 `rock_colony` at mile 20, and island 4's post does not offer `rock_colony`
