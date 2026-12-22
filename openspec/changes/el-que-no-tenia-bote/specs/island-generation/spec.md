## MODIFIED Requirements

### Requirement: The wedding
The coast cay's village SHALL stand set piece `the_wedding` on 20% of its runs, once a run, by its own dice, on the beach west of the houses: everyone and everything of it on dry land and more than four tiles from where Ramón ties his boat. Its choices: stay, a wait of 360 s, for 30 Ánimo to each living player within 10 tiles; pour a bottle of rum, which is taken, for the same at once; or wish them well for 5 Ánimo. The first two SHALL set the run flag `boda_en_el_cayo` and SHALL be refused, with their line, to a party that robbed the other balseros.

#### Scenario: A lone player stays
- **GIVEN** one offline player who chose to stay
- **WHEN** 360 s of the clock pass and they are on the beach
- **THEN** the couple marry and they gain 30 Ánimo

#### Scenario: A lone player with rum
- **GIVEN** one offline player carrying a bottle of rum
- **WHEN** they pour it
- **THEN** the bottle goes, the couple marry at once and they gain 30 Ánimo

#### Scenario: A lone thief
- **GIVEN** one offline player who robbed the other balseros
- **WHEN** they ask to stay
- **THEN** they are told thieves are not invited, and nothing starts

#### Scenario: A lone player at Ramón's boat
- **GIVEN** one offline player in a village with the wedding on and Ramón at his boat
- **WHEN** they step up to the boat
- **THEN** no guest stands in the water or beside Ramón
