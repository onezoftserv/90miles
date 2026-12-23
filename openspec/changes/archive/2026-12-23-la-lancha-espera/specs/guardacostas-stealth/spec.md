## MODIFIED Requirements

### Requirement: The squad leaves
The squad SHALL leave when its 180 s search ends, but never sooner than 60 s after its latest capture. It leaves at once when no free player is left on the island, or when a squall comes. While its squad is out the boat SHALL stay docked whatever it sees: a player in the water turns its light on them and calls a line, and never starts a new alert or a chase. Leaving soldiers walk back to the dinghy, call their give-up line and row out with their captives, and the boat resumes its lap. With 1 player, a squad that caught nobody leaves after 180 s. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: A solo player outlasts the squad
- **GIVEN** a solo player hidden away from every search point when a squad lands
- **WHEN** 180 s pass
- **THEN** the soldiers walk back to the dinghy and row out, and the boat resumes its lap

#### Scenario: A late capture holds the squad
- **GIVEN** a host and a client, and a squad that captures the client's player 170 s into its search
- **WHEN** the search time runs out
- **THEN** the squad stays until 60 s after that capture, then leaves

#### Scenario: A squall recalls the squad
- **GIVEN** a squad ashore 40 s into its search
- **WHEN** a squall starts
- **THEN** the soldiers walk back and row out with any captives, and the boat leaves sight

#### Scenario: A captive still being led
- **GIVEN** a soldier leading a caught player to the dinghy, a teammate still free
- **WHEN** a squall sends the squad away
- **THEN** the soldier goes on to the dinghy with them, seats them and rows out with them

#### Scenario: A swimmer while the squad is ashore
- **GIVEN** a solo player and a squad 10 s into its search
- **WHEN** the boat sees the player swimming beside it, and they hide again
- **THEN** the boat stays docked with its light on them, and the squad still leaves when its 180 s are up
