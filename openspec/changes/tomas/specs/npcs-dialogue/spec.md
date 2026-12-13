# Spec Delta

## ADDED Requirements

### Requirement: El Viejo Tomás at the empty raft
El Viejo Tomás SHALL stand at the reef's empty raft on island 3, 4 or 5 when the companion lot picks him (chance 0.2), at most once a run. The first talk SHALL play his greeting and joining lines and he SHALL join the party. He SHALL walk at half speed and drink 1.3 times a companion's thirst. His lines, rule, skill, need and ending roles SHALL be data (`npcs/tomas.tres`, `dialogue/tomas_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on his reef cay in a run whose lot picked him
- **WHEN** they talk to the old man at the empty raft
- **THEN** they hear his greeting, which starts with a year, and he walks after them

### Requirement: He knows every way off
When a companion with REVEAL_ROUTES_ON_ARRIVAL joins on an island or lands with the party, the host SHALL mark every route the island offers as discovered, and the companion SHALL call out the routes it revealed by name on every peer, in that peer's locale. Nothing SHALL be called when no route was hidden.

#### Scenario: The client hears the routes
- **GIVEN** a host and a client on an island whose binoculars swim is hidden
- **WHEN** the client's player talks Tomás into the party
- **THEN** the host knows the swim and the client hears him name it

### Requirement: Ni muerto
Tomás SHALL ride only the boat, the turtle, the dolphins and the car; a raft, a board or a swim SHALL be refused with his refusal line, and a raft that leaves without him SHALL leave him behind.

#### Scenario: The raft
- **GIVEN** one offline player with Tomás beside them
- **WHEN** they launch the raft
- **THEN** the launch prompt named him, he says "Ni muerto." and he is left behind

### Requirement: He asks to stay
A companion with a stay status SHALL take it on reaching the journey's last island, once a run, and ask to stay; while it holds it, it SHALL not walk or board and its badge SHALL say "Se quiere quedar". A talk SHALL insist: the status goes and every living player loses the companion's insist morale (Tomás: 20). A route that takes the last living players off the island while it holds the status SHALL let it stay (STAYED, `companion_<id>_stayed`), with no morale cost.

#### Scenario: Insisting
- **GIVEN** one offline player with Tomás on the last island, asking to stay
- **WHEN** they talk to him
- **THEN** they lose 20 morale and he boards the boat with them

#### Scenario: Letting him stay
- **GIVEN** one offline player with Tomás on the last island, asking to stay
- **WHEN** they leave by boat without insisting
- **THEN** he waves them off and his fate is STAYED on every peer
