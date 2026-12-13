## ADDED Requirements

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") the HUD SHALL tell the tide: the tide mark beside the clock shows the water rising, one pip lit for each step still to come and the arrow and pips orange once the last step is next; when a step comes, this peer's own player says the step's line in a bubble only this peer sees (or, with no standing player of its own, the notice row shows the step's hint), once per step; while a step holds the weather window shows its hint. On such an island the norte's lines are not said (the norte's effects still apply). Every peer reads its own keeper; nothing is sent for it. With exactly 1 player offline the same.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window shows the first step's hint and the tide mark lights two pips

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said
