## ADDED Requirements

### Requirement: The box and the bale are talked about while they are true
A companion's word about the American plane's drop SHALL wait until its box is on the ground, and SHALL still be told on later islands. A companion's word about the bale SHALL be told only until its owners have come for it, for they never come back in that run.

#### Scenario: Solo, seen from the air
- **GIVEN** one offline player with a companion, seen by the plane on its first pass
- **WHEN** the plane has not dropped its box yet
- **THEN** the companion says nothing about food that came down
- **AND** once the box lies on the ground, they do

#### Scenario: The owners have been
- **GIVEN** a party that hauled the bale aboard, and its owners came and left
- **WHEN** a companion who had not spoken of it is talked to on the next island
- **THEN** they do not warn of somebody coming for the package

### Requirement: Tania's forecast knows the boats are in port
While the weather keeps the patrol boats in port, Tania's forecast and her badge SHALL leave out every boat that is away. A boat docked with its squad ashore SHALL still count as here.

#### Scenario: Solo, a squall stops the boat halfway round
- **GIVEN** one offline player with Tania, and a squall that starts while the patrol boat is on its lap
- **WHEN** they talk to her during the squall
- **THEN** she does not say the boat is about to come, and her badge has no patrol line
