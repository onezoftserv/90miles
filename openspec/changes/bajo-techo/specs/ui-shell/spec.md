## ADDED Requirements

### Requirement: A palm is no roof
When a heat line falls due for a player who stands on an island's sand, under no shade, within 2.5 tiles of a palm (`palm_tiles` in the meter voices' tuning), their character SHALL say in its place that a palm gives coconuts and no shade, and name a roof or the water; where the island has no shade, the water alone. Each player says it once a run; every other heat line is the usual one. A palm gives no shade. Every peer works it out as it does the other lines. Solo the same.

#### Scenario: Solo, waiting out the heat by a palm
- **GIVEN** one offline player on the first island two tiles from a palm
- **WHEN** their Calor passes 50
- **THEN** the bubble over them says a palm line, for example "La mata de coco da coco, pero sombra na'. Un techo, o pa'l agua."

#### Scenario: Once is enough
- **GIVEN** the same player, still by the palm
- **WHEN** their Calor passes 75
- **THEN** they say a `heat_25` line

#### Scenario: Away from the palms
- **GIVEN** one offline player with no palm within 2.5 tiles
- **WHEN** their Calor passes 50
- **THEN** they say a `heat_50` line, and the palm's line is still theirs to say
