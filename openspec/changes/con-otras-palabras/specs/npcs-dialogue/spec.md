## ADDED Requirements

### Requirement: The same favour in other words
The favours of Ramón (the trap, also while the inspector watches, and the seat in his boat), the other rafters (the rope), the couple with the motor, Yamile (the tarp), the tourist (the coconut) and Caridad (the kerosene) SHALL each be asked in at least two ways: entries of the same state with the same priority, conditions and answers, of which a player hears the one they have not heard in an earlier run ("Nobody starts over"). Every way SHALL by itself say what is needed, how many, and what the player gets for it. It chooses words only: need, price and reward come from the favour's data. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, asked again in the next run
- **GIVEN** a 1-player offline profile that heard Yamile ask for the tarp in its last run
- **WHEN** the next run's player meets her
- **THEN** she asks in other words, and still says that she needs a tarp and will show the way through the mangrove

#### Scenario: Solo, the first time
- **GIVEN** a lone player with no runs behind them
- **WHEN** they hear any of these favours
- **THEN** it is asked in the first way written in the file

## MODIFIED Requirements

### Requirement: A hungry companion says so
At hunger at or under the badge tuning's `hunger_need_at` (30), a companion's need SHALL be food ("Tiene hambre"), and the host SHALL have it call out one of its `hungry` lines over its head, on every peer, once each time its hunger falls through that line; a talk while it is hungry plays its `hungry` lines. Each of the ten companions SHALL have its own `hungry` (4 lines or more), `fed` (5), `food_full` (2) and `food_refused` (2) lines in Spanish and English, which take turns; a companion with a flask SHALL have 3 or more `flask_filled` lines and 2 or more `flask_empty`. A `fed` or `flask_filled` line SHALL NOT say that the belly or the flask is full, and each `food_refused` line SHALL let the player guess all three reasons: raw, spoiled or unknown. Solo: the same.

#### Scenario: The call
- **GIVEN** one offline player and Tomás at hunger 30.5
- **WHEN** his hunger falls under 30
- **THEN** he calls out a hungry line over his head once, and his badge reads "Tiene hambre"

#### Scenario: Every companion has its lines
- **GIVEN** the ten companions' talk files
- **WHEN** their states are read
- **THEN** each has that many hungry, fed, food_full and food_refused lines in both languages

#### Scenario: Four meals in a run
- **GIVEN** one offline player who feeds Papo four times
- **WHEN** he thanks them each time
- **THEN** he says four different lines
