## MODIFIED Requirements

### Requirement: On the ground the bag shows what gets you up
While the player lies on the ground with nobody to help, every slot whose item would not stand them up SHALL be dimmed and no slot SHALL be marked as a cure. Trying to use such an item SHALL say what does: clean water, a suero or a coconut they can open. Rum, beer, sea water and dirty water are drinks too, and get nobody up.

#### Scenario: Solo, a sábila and a cup
- **GIVEN** one offline player on the ground, bleeding, with a sábila and a cup of rainwater
- **WHEN** they look at the bag
- **THEN** only the cup is lit

#### Scenario: Solo, the sábila tried anyway
- **WHEN** that player tries to use the sábila
- **THEN** the notice reads "En el suelo na' más te levanta agua limpia, un suero o un coco que puedas abrir."
