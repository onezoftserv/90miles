# Spec Delta

## ADDED Requirements

### Requirement: The boss bar sits under the HUD's rows
The bar a bodied boss shows near it SHALL be drawn below the clock, journey and objective rows and below the libreta's card under them, so it never covers them. Its line SHALL fit one line at 8 px glyphs.

#### Scenario: Solo, near el tigre
- **GIVEN** a 1-player run on island 5 within 18 tiles of el tigre, offline
- **WHEN** the boss bar shows
- **THEN** its title starts below the objective row and the libreta card, and "Milla 50 de 90" and the objective stay readable
