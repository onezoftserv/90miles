## ADDED Requirements

### Requirement: Finds the island lays itself
A chain's route entry SHALL be able to say that the island lays the route's finds in its own POIs; route finds are then not laid for that route on that chain. Off by default. The rocky key's binoculars-and-swim entry says so: its only binoculars lie beside the cairn. With exactly 1 player, offline, the lone player takes the binoculars from beside the cairn and can start the swim.

#### Scenario: One pair of binoculars, at the cairn
- **GIVEN** a 1-player run, offline, landed on island 4 `rock_colony`
- **WHEN** the island is furnished
- **THEN** exactly one binoculars lies on the island, one cell from the cairn, and the binoculars-and-swim route is offered
