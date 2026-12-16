# Spec Delta

## ADDED Requirements

### Requirement: The almendrón beaches on arrival
A route whose data says it beaches on arrival (`RouteData.beached_on_arrival`, the almendrón only) SHALL, when its crossing ends whole (not sunk, not carried past the island) on a landing that is not a capture's, be offered on the island the party lands on: its carrier floats on the shore water nearest the raft site (the solo spawn on an island with none), discovered, freed and with every care step in but the last (for the car, every fitting but the fuel jug), and one unit of the last step's item (one fuel jug) is laid on the island. Every peer and a joiner see the same carrier and care. An island that already offers the route keeps its own carrier and gets no second one, and the journey's last island offers none. With exactly 1 player the same holds.

#### Scenario: Solo lands with the car
- **GIVEN** a 1-player run, offline, whose car crossing from the sandbar ends whole
- **WHEN** the player lands on the coast cay
- **THEN** the car floats off the landing, freed and fitted but for the fuel, a fuel jug lies on the cay, and one jug makes it ready to take the player on

#### Scenario: A sunk car stays on the bottom
- **GIVEN** a 1-player run whose car sank on the crossing
- **WHEN** the player lands
- **THEN** no car is offered on the island
