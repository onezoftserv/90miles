## MODIFIED Requirements

### Requirement: The other balseros in the credits
A run that did the other balseros' favour and never robbed them SHALL carry their line in the credits of every ending but Devuelto, staying with the storm key's family included; a run that robbed them SHALL carry another line in every ending's credits. The balseros with the washing-machine motor SHALL follow the same rule with their own two lines. One player's run reads them exactly as a party's does.

#### Scenario: Solo helped them
- **GIVEN** one offline player whose run did the favour and arrived, or stayed on the storm key
- **WHEN** the credits are read
- **THEN** the balseros' line of thanks is among them

#### Scenario: Robbed after being helped
- **GIVEN** a run that did the favour and later robbed them
- **WHEN** the credits are read
- **THEN** only the line of the robbery is read

### Requirement: The couple in the credits
With the run flag `boda_en_el_cayo`, the credits of every ending, Devuelto and staying included, SHALL have the couple's line, from the other balseros' own dialogue by an ending role.

#### Scenario: A solo ending after the wedding
- **GIVEN** a run of one offline player who attended the wedding
- **WHEN** its ending plays
- **THEN** its credits tell of the couple; without the flag they do not
