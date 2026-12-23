## ADDED Requirements

### Requirement: Faster ways make the same island
A shorter way of working out an island SHALL give what the plain rule gives: a ring is the Chebyshev distance to the nearest source, a walk is the shortest there is over the ground's costs, and a map read by its bare ground glyphs at once is the map read cell by cell. For a run seed, a chain and an index the layout, its hash, its attempts and their failures SHALL be the same before and after such a change. With exactly 1 player, offline, it is the same.

#### Scenario: The rings and the walks
- **GIVEN** small grids of every share of sources and of ground, one of a single row among them
- **WHEN** the rings and the walk are worked out
- **THEN** each equals the one found by trying every source and every step

#### Scenario: A map read at once
- **GIVEN** every handmade island
- **WHEN** it is read
- **THEN** its ground, palms, animals, signs and what lies about are those of reading each cell by itself
