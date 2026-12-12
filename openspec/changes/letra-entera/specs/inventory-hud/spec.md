# Spec Delta

## ADDED Requirements

### Requirement: A long notice shows in two rows
A line on the notice row longer than its 50 glyphs SHALL show whole, broken at its spaces into two rows, the row growing up one row so its bottom stays where one row's is. The row SHALL still report the whole line as shown. A short line keeps the one row.

#### Scenario: Solo, the raid leaves its nest
- **GIVEN** a 1-player run on an island with a raid, offline
- **WHEN** the raid line ("¡Los cangrejos, caballero! Pa'l agua o pa' la candela.") shows
- **THEN** it shows whole in two rows above the selected item's line
