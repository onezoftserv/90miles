## ADDED Requirements

### Requirement: The Músico draws the dolphins closer
While a living Músico is in the party, the dolphins route SHALL take riders from 4 tiles further from the pod than its own boarding radius.

#### Scenario: A lone Músico at dawn
- **GIVEN** one offline Músico 8 tiles from the dolphin pod
- **WHEN** they start the dolphins route
- **THEN** they ride, where any other background would be too far

### Requirement: The pod keeps el tigre off
A crossing on a route no shark follows (the dolphins) SHALL carry no pass of el tigre, even when she heard the launch.

#### Scenario: Riding the pod out of her hunting ground
- **GIVEN** one offline player who leaves island 5 with the dolphins while el tigre hunts within earshot
- **WHEN** the crossing starts
- **THEN** it carries no tiger pass
