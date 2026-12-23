## ADDED Requirements

### Requirement: Heat under a grey sky
When a heat line falls due while the norte's level covers the sky (`cloud_from_level` in its tuning), the player SHALL say in its place that the clouds do not stop the heat (the glare, "el resol") and what does: a roof or the water; the water alone where the island has no shade; land when at sea. It holds as long as the sky is grey, and comes before the palm's line. The heat does not change. Every peer works it out alike. With exactly 1 player, offline, the same.

#### Scenario: Solo, hot under the clouds
- **GIVEN** one offline player on a reef whose norte is at the grey sky's level
- **WHEN** their Calor passes 50, and later 75
- **THEN** each time the bubble says one of the glare's lines, for example "Nublao, y me cocino igual: eso es el resol. Un techo, o al agua."

#### Scenario: Solo, a choppy sea and the sun out
- **GIVEN** the same player with the norte at its first level, which brings no clouds
- **WHEN** their Calor passes 50
- **THEN** they say one of the usual heat lines

#### Scenario: Solo at sea under the clouds
- **GIVEN** one offline player on a crossing that left at the grey sky's level
- **WHEN** their Calor passes 50
- **THEN** the line names the glare and asks for land, and no roof
