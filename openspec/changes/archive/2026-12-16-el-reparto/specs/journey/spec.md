## MODIFIED Requirements

### Requirement: The journey's data
The run's journey SHALL be data in `game/resources/journey.tres`: the islands in order (a handmade layout id or a chain id each, the journey's main line), the miles from Cuba at each, the total (90), the acts and the island index the ramp starts from. `Journey` reads it and nothing else decides where island `n` is: the island after it, its mile, its ramp stage (0 up to the ramp's first index, then one more per island) and its act. Shipped: the sandbar at mile 0, the coast cay at 6, three `reef_traps` cays at 20, 35 and 52, the final bar (`final_sandbar`) at 70, land at 90; stages 0, 0, 1, 2, 3, 4. Adding or swapping a stop is a data edit. The lookups never read the party size, so with exactly 1 player they are the same.

los-rumbos: each stop MAY be a pool (`stops`, one `JourneyStopData` per island: the islands it may hold, a weight each and how many a run is offered, 2 unless set). The run seed deals each stop's offers: that many distinct options drawn by weight, in integer thousandths, without replacement, from the SHA-256 stream of the seed, the stop's index and the journey's own stage name (IslandSeeds), so the deal depends on nothing else, every peer deals the same with nothing sent and no island's generation moves. The first offer is the stop's default. Run seed 0 deals the main line first, then the pool in order. A stop offered more than one island is a fork. With no stops (or not one per island) every stop holds its main line alone.

el-reparto: a chain that two stops' pools hold SHALL be offered at one of them at most in a run. The stops are dealt in order from the first, and a stop's deal leaves out every chain an earlier stop's deal offered, unless that chain is the stop's own main line. A stop left with fewer options than it offers offers what it has. The deal still depends on the seed and the index alone, so a choice at one fork never changes what a later fork offers. Run seed 0 leaves out the same chains from the pool in order.

#### Scenario: Solo reads the journey
- **GIVEN** a 1-player run, offline
- **WHEN** the journey is asked about island 3
- **THEN** its main line is `reef_traps` at mile 20, stage 1, in the act "Los cayos", and the main line after it is `reef_traps`

#### Scenario: Past the last island
- **GIVEN** the shipped journey of 6 islands
- **WHEN** the journey is asked for the island after island 6
- **THEN** there is none, and the mile past it is 90

#### Scenario: A line has no fork
- **GIVEN** a journey with no stops
- **WHEN** island 4 is asked for its offers for any run seed
- **THEN** it offers its main line alone and is no fork

#### Scenario: The seed deals a fork
- **GIVEN** a journey whose stop 2 may hold `chain_b` or `chain_c` and offers 2
- **WHEN** two peers ask stop 2's offers for run seed 7
- **THEN** both get the same two islands in the same order, every time, and stop 2 is a fork

#### Scenario: Seed 0 is the island as drawn
- **GIVEN** the same journey
- **WHEN** stop 2's offers are asked for run seed 0
- **THEN** they are the main line first, then the pool's next option

#### Scenario: Weights deal more often
- **GIVEN** a stop of three options weighing 1, 1 and 0 that offers 1
- **WHEN** its offers are dealt for run seeds 1 to 200
- **THEN** the third option is never offered and each of the others is offered at least 60 times

#### Scenario: A shared chain is offered once a run
- **GIVEN** a journey whose stops 2 and 3 both hold `chain_b` beside their main line `chain_a` and other options, each offering 2
- **WHEN** both stops' offers are dealt for run seeds 1 to 500
- **THEN** no seed offers `chain_b` at both stops, `chain_b` is offered at stop 3 only on seeds whose stop 2 did not offer it, and `chain_a` may be offered at both

#### Scenario: The deal ignores the party's choices
- **GIVEN** a run whose island 3 offered `mangrove_maze`, the party having taken `reef_traps` there
- **WHEN** island 4's offers are asked on any peer, before or after the choice
- **THEN** they are the same, and they do not hold `mangrove_maze`

### Requirement: The shipped forks
The shipped journey (`journey.tres`) SHALL give every island a stop: islands 1, 2 and 6 hold their main line alone (the sandbar, the coast cay, the final bar), and islands 3, 4 and 5 are forks on every run ("The island 3 fork", "The rocky key at island 4", "The storm key at island 5"). A fork island's mile, stage and act are the same whichever island is taken. No chain but the main line, `reef_traps`, is offered at two stops of one run. With exactly 1 player, offline, the lone player's heading picks each fork.

#### Scenario: Island 4 is a fork
- **GIVEN** the shipped journey
- **WHEN** island 4's offers are dealt for run seeds 1 to 300
- **THEN** every deal offers two different islands, and seed 0 deals `reef_traps` first

#### Scenario: Every run's forks
- **GIVEN** the shipped journey
- **WHEN** every stop's offers are dealt for run seeds 1 to 300
- **THEN** islands 1, 2 and 6 offer their main line alone, islands 3, 4 and 5 offer two different islands each, and no chain other than `reef_traps` is offered at two stops of the same seed

#### Scenario: Solo sails to the lighthouse
- **GIVEN** a 1-player run, offline, landed on island 3, where island 4's post offers `lighthouse_caridad`
- **WHEN** the player turns the post to `lighthouse_caridad` and the crossing ends
- **THEN** the party lands on island 4 `lighthouse_caridad` at mile 35, stage 2

### Requirement: The island 3 fork
The shipped journey's island 3 stop SHALL hold `reef_traps` (weight 1), `mangrove_maze` (weight 1) and `rock_colony` (weight 0.25) and offer two of them, dealt by the run seed, so island 3 is a fork on every run. Island 3's mile (20), stage and act are the same whichever is taken; the second act opens there under the name "Los cayos" ("The keys"). Run seed 0 deals `reef_traps` and `mangrove_maze`. A run offered the mangrove or the rocky key at island 3 is not offered it again at island 4. With exactly 1 player, offline, the lone player's heading picks it.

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

### Requirement: The rocky key at island 4
The shipped journey's island 4 stop SHALL hold `reef_traps`, `lighthouse_caridad`, `rock_colony` and `mangrove_maze` (weight 1 each) and offer two of them, dealt by the run seed, leaving out any of them island 3's deal offered other than `reef_traps`, so island 4 is a fork on every run. Run seed 0 deals `reef_traps` and `lighthouse_caridad`. Island 4's mile, stage and act are the same whichever is taken. With exactly 1 player, offline, the lone player's heading picks it.

#### Scenario: Island 4 deals two of three
- **GIVEN** the shipped journey
- **WHEN** island 4's offers are dealt for run seeds 1 to 2,000
- **THEN** every deal offers two different chains of the three (or two) its pool has left once island 3's are left out, none that island 3's deal of the same seed offered other than `reef_traps`; `rock_colony` is offered on 800 to 1,200 seeds, `mangrove_maze` on 100 to 400 seeds and `lighthouse_caridad` on at least 1,300 seeds; and seed 0 deals `reef_traps` and `lighthouse_caridad`

#### Scenario: Solo sails to the rocky key
- **GIVEN** a 1-player run, offline, on island 3, where island 4's post offers `rock_colony`
- **WHEN** the player turns the post to `rock_colony` and the crossing ends
- **THEN** the party lands on island 4 `rock_colony`

#### Scenario: Solo sails to the mangrove at island 4
- **GIVEN** a 1-player run, offline, on the reef at island 3, where island 4's post offers `mangrove_maze`
- **WHEN** the player turns the post to `mangrove_maze` and the crossing ends
- **THEN** the party lands on island 4 `mangrove_maze` at mile 35, stage 2, and Ramón does not stand on it
