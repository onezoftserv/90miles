## ADDED Requirements

### Requirement: On the ground the bag shows what gets you up
While the player lies on the ground with nobody to help, every slot whose item would not stand them up SHALL be dimmed and no slot SHALL be marked as a cure. Trying to use such an item SHALL say that only a drink gets them up.

#### Scenario: Solo, a sábila and a cup
- **GIVEN** one offline player on the ground, bleeding, with a sábila and a cup of rainwater
- **WHEN** they look at the bag
- **THEN** only the cup is lit

#### Scenario: Solo, the sábila tried anyway
- **WHEN** that player tries to use the sábila
- **THEN** the notice reads "En el suelo na' más te levanta algo de tomar."
