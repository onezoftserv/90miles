## ADDED Requirements

### Requirement: The piling
The sign look `pilote` SHALL draw the piling: a 16×32 concrete column standing in the water with a rusted board bolted to it, in the master palette with the 1 px dark outline, anchored bottom-centre on its cell like every sign. Drawing only.

#### Scenario: The piling has its look
- **GIVEN** the structure art
- **WHEN** the sign texture of look `pilote` is asked
- **THEN** it is a 16×32 texture, not the plain sign board

### Requirement: The glow of Key West
On an island of the final family the screen SHALL show a warm glow along its north edge: none by day, faint at dawn and dusk, strongest at night, under the HUD and over the world, read by every peer from its own sky. Drawing only; it never changes the simulation.

#### Scenario: The glow at night
- **GIVEN** a solo player on a final bar
- **WHEN** the phase is night, then day
- **THEN** the glow shows at night and is hidden by day; on a reef island it never shows
