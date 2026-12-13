## ADDED Requirements

### Requirement: The skiff
Route `esquife` SHALL be a fisherman's skiff on its side in a mangrove channel: a sighting carrier on the shallow water beside its starter POI `esquife_varado`. A player bails it with a 10 s hold, then any player gives it its care steps, one item per use: 6 nails, 2 resin, then an oar or a fuel drum; the island lays 6 nails, 2 resin and a fuel drum. Repaired, it takes everyone within 6 tiles: a boat of integrity 160, not beached, 60–75 s, threats, sharks and squall damage halved, nobody thrown off; gone after one trip. The mangrove maze offers it on every run. The host keeps its care; every peer and every joiner sees it. With exactly 1 player, offline, the lone player bails, mends and leaves in it.

#### Scenario: Solo leaves the mangrove in the skiff
- **GIVEN** a 1-player run, offline, landed on island 3 `mangrove_maze` with the skiff's parts in hand
- **WHEN** the player bails the skiff, gives it 6 nails, 2 resin and the fuel drum, and launches
- **THEN** the crossing starts on a boat of integrity 160 and the party lands on island 4

#### Scenario: A client mends it through the host
- **GIVEN** a host and a client on the mangrove key
- **WHEN** the client's player bails the skiff and gives it 6 nails, 2 resin and an oar
- **THEN** the client sees each unit given and the step its prompt names, the client's launch takes everyone within 6 tiles, and the skiff is gone on every screen

#### Scenario: A peer back from a drop finds the care
- **GIVEN** a host and a client on the mangrove key, the skiff bailed and given its 6 nails by the host's player
- **WHEN** the client drops and joins again
- **THEN** the client's skiff is bailed, holds its 6 nails and asks for the resin, on the same water
