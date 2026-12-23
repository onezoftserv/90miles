## MODIFIED Requirements

### Requirement: The almendrón beaches on arrival
A route whose data says it beaches on arrival (`RouteData.beached_on_arrival`, the almendrón only) SHALL, when its crossing ends whole (not sunk, not carried past the island) on a landing that is not a capture's, be offered on the island the party lands on: its carrier floats on the shore water nearest the raft site (the solo spawn on an island with none), discovered, freed and with every care step in but the last (for the car, every fitting but the fuel jug), and one unit of the last step's item (one fuel jug) is laid on the island. Every peer and a joiner see the same carrier and care. An island that already offers the route keeps its own carrier and gets no second one, and the journey's last island offers none: there every player on the island SHALL read once, on the notice row a few seconds after landing, that the car came this far and no further. With exactly 1 player the same holds.

#### Scenario: Solo lands with the car
- **GIVEN** a 1-player run, offline, whose car crossing from the sandbar ends whole
- **WHEN** the player lands on the coast cay
- **THEN** the car floats off the landing, freed and fitted but for the fuel, a fuel jug lies on the cay, and one jug makes it ready to take the player on

#### Scenario: A sunk car stays on the bottom
- **GIVEN** a 1-player run whose car sank on the crossing
- **WHEN** the player lands
- **THEN** no car is offered on the island

#### Scenario: Solo, the last island
- **GIVEN** a 1-player run, offline, whose car crossing to the journey's last island ends whole
- **WHEN** the player lands
- **THEN** no car floats there nor is offered, the island's own routes are, and the notice row says the car went down at the shore

#### Scenario: Solo, the last island by raft
- **GIVEN** a 1-player run, offline, that lands on the journey's last island on its raft
- **WHEN** the player lands
- **THEN** nothing is said of a car
