# Spec Delta

## MODIFIED Requirements

### Requirement: Island seeds and hash
Each stage of generation (landmass, bands, landing, POIs, pick-ups, routes, starter POIs) SHALL draw from its own random stream whose seed is derived from the run seed, island index, chain id, attempt and stage name through SHA-256, never the engine's `hash()`, and every choice the generator makes SHALL be integer arithmetic, so peers on Windows and Linux build the same cells. The island hash is the SHA-256 of the island's canonical text (its rows, legend and marker fields in a fixed order).

#### Scenario: A POI roll never moves the land
- **GIVEN** a 1-player run with run seed 1 and a copy of the `reef_traps` template whose palm grove chance is 1 instead of 0.5
- **WHEN** island 3 is generated from each template
- **THEN** the first attempt of each has the same terrain, cell for cell, though their POIs may differ

## ADDED Requirements

### Requirement: Starter POIs
After every other step, on its own random stream, each route an island offers whose chain row names a starter POI (`ChainRouteEntryData.starter_poi_id`) SHALL get that POI, placed by the rules every POI follows (anchor terrain and placement, the walk band in the chain's `poi_walk_s` measured to its centre, its pieces) and at least its minimum distance from every POI anchor. The step SHALL NOT move anything placed before it, add a route or remove one. Solo alternative: none needed.

#### Scenario: A rolled turtle brings her ghost net
- **GIVEN** a 1-player run, offline, and island 3 to 6 of `reef_traps` generated with the turtle among its offered routes
- **WHEN** the island is generated
- **THEN** its layout holds the turtle's start: the ghost net's anchor on shoreline rock beside the shallows, at least 12 tiles from every POI anchor, its walk from the first landing cell inside the net's band, and the net is not in the island's POI list

#### Scenario: The starter moves nothing else
- **GIVEN** two copies of `reef_traps` that both always offer the turtle, one naming the ghost net as her starter POI and one naming none
- **WHEN** the same island of the same run seed is generated from each
- **THEN** their island texts are the same line for line except the first's `start turtle red_fantasma <x> <y>` line

### Requirement: A starter POI is an extra
A starter POI SHALL NOT count as one of the island's POIs: the POI count, spacing, walk-band and zone-spread checks never see it, so it never costs an attempt. A starter POI that fits nowhere SHALL be skipped, and its route stays offered. Solo alternative: none needed; the raft stays guaranteed.

#### Scenario: A starter that fits nowhere is skipped
- **GIVEN** a reef copy whose ghost net walk band no cell can meet, offering the turtle
- **WHEN** an island is generated
- **THEN** it is generated as without the net, still offers the turtle, and its layout has no start

#### Scenario: No start without its route
- **GIVEN** a reef island whose routes do not include the turtle
- **WHEN** its layout is written
- **THEN** it has no `start` line and its text is what it was before starter POIs existed

### Requirement: Starts in the island text
A route's starter POI SHALL be written into the island's canonical text as one `start <route id> <POI id> <x> <y>` line after the routes line, sorted by route id; an island with no starter POI writes none. Parsing SHALL refuse a start line without four parts and integer cells, a second start for one route, a POI id the content does not have, a start for a route the island does not offer, and a cell off the map. Solo alternative: none needed.

#### Scenario: A mismatched client gets the net
- **GIVEN** a reef island whose layout holds the turtle's ghost net
- **WHEN** its canonical text is parsed
- **THEN** the parsed layout has the same start, writes the same text and has the same island hash

#### Scenario: A bad start is refused
- **GIVEN** the canonical text of a reef island with the turtle's start
- **WHEN** its start line is given three parts, a cell that is not a number, a second line for the turtle, a POI that does not exist, a route the island does not offer, or a cell off the map
- **THEN** parsing refuses the text

### Requirement: A start stands as scenery
A parsed start SHALL stand on the island as scenery under its POI id: drawn from that POI's look on every peer, and kept clear by everything laid after the island is built (buried caches, heavy finds, the tide band, the manual, nests, hidden pieces). Drawing only. Solo alternative: none needed.

#### Scenario: The net is drawn and kept clear
- **GIVEN** a 1-player reef island whose layout holds the turtle's ghost net
- **WHEN** the island is built
- **THEN** its decor holds the net's cell under `red_fantasma`, the island draws the net's look there, and the cells the buried caches keep clear of include it
