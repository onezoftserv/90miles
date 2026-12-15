## ADDED Requirements

### Requirement: A starter the island already stands
When a route's starter POI is one the island has already placed (a guaranteed standing POI such as the lighthouse's dock), the generator SHALL start the route at that POI's cell and place no second copy: no cells are taken and nothing is laid again. The island text SHALL name the start, and the island SHALL draw the POI once and list it once for the creatures' posts. With exactly 1 player nothing differs.

#### Scenario: The dock is the rowboat's start
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 200 run seeds
- **WHEN** the island is generated
- **THEN** every island was accepted within its attempts, the rowboat's start is the dock's cell, the island holds one dock with its 2 driftwood, 2 rope and 2 inner tubes, and its decor draws the dock once

#### Scenario: The text round trip keeps one dock
- **GIVEN** a generated lighthouse island
- **WHEN** its text is written and read back
- **THEN** the start and the standing POI both name the dock's cell, and the read island draws one dock there

#### Scenario: A starter the island has not placed is placed as before
- **GIVEN** island 3 of `mangrove_maze` for the same seeds
- **WHEN** the island is generated
- **THEN** the skiff's starter `esquife_varado` is placed by the usual rules, as it was before this change
