## ADDED Requirements

### Requirement: The fallen shack
The rental shack SHALL be drawn at its workbench as a fallen hut that lies on the ground, under every find and every player. Solo: the same.

#### Scenario: Solo, a reef that rolls the board
- **GIVEN** a 1-player reef that offers the board
- **WHEN** it is built
- **THEN** one shack lies at the bench and no find is hidden by it

### Requirement: The tour boat's board
The tour boat SHALL hold one surfboard within 3 tiles with a chance of 30%, rolled on dice of its own, so an island's other finds lie where they would without it. Solo: the same chance.

#### Scenario: Nothing else moves
- **GIVEN** a mangrove key whose boat rolled the board
- **WHEN** it is generated without that row
- **THEN** every other find lies on the same cell
