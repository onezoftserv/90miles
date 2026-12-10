# Spec Delta

## ADDED Requirements

### Requirement: The surf comes from the shore
Each peer SHALL work out, from the island's terrain around its own player, how far the nearest sea tile is and to which side the sea lies, and SHALL ask the audio service for the surf loop at a level that is full within the tuning's near distance of the sea, falls as the distance grows and is 0 at the tuning's far distance or with no sea within the tuning's reach. The surf SHALL be heard from the side the sea lies on: to the right with the sea to the east, to the left with the sea to the west, centred when the sea lies equally to both sides. The night SHALL NOT lower the surf. This SHALL work the same with exactly one player, offline.

#### Scenario: Walking to the sea in the dark, solo
- **GIVEN** one offline player at night on a beach with the sea to the east
- **WHEN** the player walks east
- **THEN** the surf is asked for louder at each tile nearer the sea, and from the right

#### Scenario: The sea to the west
- **GIVEN** a player near a shore that lies to the west
- **WHEN** the peer reads the ground
- **THEN** the surf is heard from the left

#### Scenario: Deep inland
- **GIVEN** a player with no sea tile within the tuning's reach
- **WHEN** the peer reads the ground
- **THEN** the surf is asked down to 0

#### Scenario: The middle of a small cay
- **GIVEN** a player with the sea equally near on every side
- **WHEN** the peer reads the ground
- **THEN** the surf is heard from the centre

### Requirement: Inland and lagoon beds follow the ground
Each peer SHALL ask for the inland loop at a level set by the share of growth terrain (the tuning's list) in the tiles around its player, full at the tuning's share and multiplied by the tuning's night factor during the night, and for the lagoon loop at a level set by the distance to the nearest still-water tile (the tuning's list), full within the near distance and 0 at the far distance. Still water SHALL NOT count as the shore.

#### Scenario: In the scrub
- **GIVEN** a player surrounded by growth by day
- **WHEN** the peer reads the ground
- **THEN** the inland loop is asked for at its level, and at night at that level times the night factor

#### Scenario: Beside the lagoon
- **GIVEN** a player two tiles from a brackish tile and far from the sea
- **WHEN** the peer reads the ground
- **THEN** the lagoon loop is asked for and the surf is not

### Requirement: Place beds stop off the island and never change the simulation
A player who rides a crossing, is dead or has no body SHALL hear none of the three place beds. The place beds SHALL read only the terrain and the player's tile, SHALL write nothing to the session or its players, and SHALL add no synced property and no RPC.

#### Scenario: A dead player
- **GIVEN** a player near the sea who dies
- **WHEN** the peer reads its state
- **THEN** the three loops are asked down to 0

#### Scenario: Same run with and without them
- **GIVEN** the same solo run stepped twice with the same intents, once with the place beds and once without
- **WHEN** every frame's simulation state is compared
- **THEN** it is equal on every frame
