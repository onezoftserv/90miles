## ADDED Requirements

### Requirement: The car that brought you is on the page
While the carrier that brought the party floats off this landing, "Pa' salir de aquí" SHALL have a line that says so and what it takes to go on, or, once it wants for nothing, that it is ready: the route's own (`RouteData.beached_line_es`, `beached_ready_es` and their English), after the raft's and before the ways found. It goes when the carrier leaves with other riders. A way off that was granted on this island SHALL NOT keep up the line that says there is another and asks to look for it: whoever gave it said so. With exactly 1 player, offline, the same.

#### Scenario: Solo, the car is still there
- **GIVEN** one offline player whose almendrón brought them whole to an island with no car of its own, and who has found every other way off
- **WHEN** they open the libreta
- **THEN** it reads "El almendrón 'tá flotando en la orilla: con un bidón sigue viaje.", and nothing asks them to look for another way; with the drum in, it says to start it and go on

#### Scenario: Solo, no car
- **GIVEN** one offline player who landed on a raft
- **WHEN** they open the libreta
- **THEN** it says nothing of a car
