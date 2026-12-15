# Spec Delta

## ADDED Requirements

### Requirement: A POI's workbench
On a generated island the first starter POI placed (by the starter stage, in the order the routes are offered) whose features include WORKBENCH SHALL put the island's workbench on its anchor, which is also its route's start, and none of its loot on that cell. The layout writes it as the glyph `=` and a `bench` line, only when the island has one, so an island without a bench keeps its canonical text and hash; the text parses back to the same hash. The island scene places the workbench as on a handmade layout. The same holds with exactly 1 player.

#### Scenario: The shack's bench round-trips
- **GIVEN** a reef whose routes include the board
- **WHEN** its layout is written and parsed back
- **THEN** the text holds `bench =` and `start tabla caseta_alquiler <x> <y>`, the parsed layout names the same bench glyph, its bench stands on the board's start, and the hash is the same

### Requirement: A required starter
A chain route row MAY mark its starter POI as required (`starter_required`). When the starter stage finds no place for a required starter, the island SHALL NOT offer that route (an exception to "A starter POI is an extra"); nothing else moves and the attempt stands. The reef's board and almendrón rows are required; the turtle's is not. Solo alternative: none needed.

#### Scenario: A board with no shack is not offered
- **GIVEN** a 1-player run, offline, and a reef copy whose rental shack walk band no cell can meet, always offering the board
- **WHEN** an island is generated
- **THEN** its routes do not include the board, it has no `bench` line and no start for the board, and the raft is still offered first
