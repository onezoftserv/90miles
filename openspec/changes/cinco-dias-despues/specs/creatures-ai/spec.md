## MODIFIED Requirements

### Requirement: Crossing creature roll
When a crossing launches, the host SHALL roll creatures from every CROSSING spawn rule that matches the departing island's chain family, the distance band, the day phase and the weather. Chance-1.0 rules are always placed within `max_per_run`; at most 2 rolled ones are placed. On a route that no shark comes near (`shark_multiplier` 0, the dolphins') no creature tagged SHARK is rolled. The plan's beats are rolled first and are unchanged. Clients never roll, and a crossing with 1 player rolls the same way.

#### Scenario: Solo crossing places a matching bird
- **GIVEN** a 1-player crossing out of a coast-family island, and a booby with a CROSSING rule for that family at chance 1.0
- **WHEN** the crossing launches
- **THEN** one booby is placed by the vessel, and the crossing's plan holds the same beats as when no creature has a crossing rule

#### Scenario: Rules for other islands stay out
- **GIVEN** a 1-player crossing out of a coast-family island, and the galleguito's rule for the final family at chance 1.0
- **WHEN** the crossing launches
- **THEN** no galleguito is placed

#### Scenario: Rolled creatures are capped
- **GIVEN** a 1-player crossing whose matching rules hold three rolled creatures at chance 0.99 and one at chance 1.0, with the dice always succeeding
- **WHEN** the crossing launches
- **THEN** two rolled creatures and the chance-1.0 creature are placed

#### Scenario: A creature capped per run comes once
- **GIVEN** a 1-player run with a creature whose crossing rule has chance 1.0 and `max_per_run` 1
- **WHEN** two such crossings launch, one after the other
- **THEN** it is placed on the first crossing only

#### Scenario: Solo, the dolphins' own sea
- **GIVEN** a 1-player crossing with the dolphins, and a hammerhead and a whale whose crossing rules have chance 1.0
- **WHEN** the crossing launches
- **THEN** the whale is placed and the hammerhead is not

### Requirement: A first sight in the rain names no fire
A creature whose first sight tells the player to go to a fire SHALL have another line for the rain, in both languages and under 70 characters, which does not. The player SHALL say that one while it rains. The needlefish's first sight SHALL speak only of a stove that already burns, since nobody can light one at sea. Solo, offline, the same.

#### Scenario: Solo, mosquitoes in a squall
- **GIVEN** exactly one player, offline, who meets their first mosquitoes while it rains
- **WHEN** they say so
- **THEN** the line sends them to the water, and says that no fire will light
