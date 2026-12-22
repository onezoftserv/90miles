## ADDED Requirements

### Requirement: The other balseros in the credits
A run that did the other balseros' favour and never robbed them SHALL carry their line in the credits of every ending with an arrival; a run that robbed them SHALL carry another line in every ending's credits. One player's run reads them exactly as a party's does.

#### Scenario: Solo helped them
- **GIVEN** one offline player whose run did the favour and arrived
- **WHEN** the credits are read
- **THEN** the balseros' line of thanks is among them

#### Scenario: Robbed after being helped
- **GIVEN** a run that did the favour and later robbed them
- **WHEN** the credits are read
- **THEN** only the line of the robbery is read
