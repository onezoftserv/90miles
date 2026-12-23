## MODIFIED Requirements

### Requirement: Persuasion check
The host SHALL decide `la_captura` by one check: it passes when a captured, standing player has the Maestro or Médico background and morale 60 or more, and then that player's plea is shown. A player with no background never passes. A party that used the almendrón and fails gets the car variant (escape-routes "Almendrón capture"). In a run that stole a guard's dinghy a check that passes still shows the plea but releases nobody (guardacostas-stealth "Rodríguez remembers the dinghy"). The check SHALL release the party once a run (the run flag `captura_suelta`, set by that release, for the whole party whoever speaks), and the captain says so as he lets them go. A later check that passes still shows the plea; Rodríguez then answers «Un favor es como el pollo de la libreta: toca uno, y ya te lo di. Pa'trás, pa'l cayo de antes.» and the scene ends as when it fails. Caridad's letter (el-trato) speaks for a party whose favour is spent. With 1 player, only that player is checked.

#### Scenario: No background, no way out
- **GIVEN** a solo player with no background and morale 90
- **WHEN** they are captured
- **THEN** the check fails and they restart the previous island

#### Scenario: One good speaker is enough
- **GIVEN** a host and a client both captured: a Maestro with morale 50 and a Médico with morale 70
- **WHEN** the check is made
- **THEN** it passes, and the Médico's plea is shown

#### Scenario: The car went down
- **GIVEN** a solo run that crossed in the almendrón, whose player is captured with the check failing
- **WHEN** the scene plays
- **THEN** the car variant's lines play and `almendron_hundido` is set

#### Scenario: The plea after the dinghy
- **GIVEN** a solo Maestro with morale 80 in a run that stole a guard's dinghy
- **WHEN** they are captured
- **THEN** the check passes and the Maestro's plea is shown, but the party is sent back as when it fails

#### Scenario: One favour a run
- **GIVEN** a solo Médico with morale 70 who was released once in this run
- **WHEN** they are captured on a later island, with no letter
- **THEN** their plea is shown, Rodríguez turns it down, and they restart the previous island without their fire sources

#### Scenario: The letter after the favour
- **GIVEN** a solo Médico with morale 70 whose favour is spent, carrying Caridad's letter, the letter's deal unspent
- **WHEN** they are captured
- **THEN** Rodríguez lets them go for the letter
