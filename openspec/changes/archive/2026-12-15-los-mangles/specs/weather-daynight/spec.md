## ADDED Requirements

### Requirement: The mangrove follows the tide
On an island with mangrove, the mangrove cells beside the sea (within `mangrove_flood_tiles`, 1) SHALL be wading water at high tide and under a king tide, and roots again at low tide. Cells within a tile of anything standing on the island, a route's start or a POI SHALL keep their roots. The creatures' grids SHALL follow, and nothing SHALL be built on the rim.

#### Scenario: A lone player on the mangrove key
- **GIVEN** one offline player on the mangrove key at high tide
- **WHEN** the tide turns low and then high again
- **THEN** the rim is shallows, then roots, then shallows, and the creatures' grids read the same

#### Scenario: Other islands
- **GIVEN** an island with no mangrove
- **WHEN** its tide is made
- **THEN** it has no rim
