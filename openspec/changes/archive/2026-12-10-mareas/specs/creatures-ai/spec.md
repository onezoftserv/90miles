# Spec Delta

## ADDED Requirements

### Requirement: Navigation follows the tide
On the host, the island's navigation grids SHALL follow every tide change: a band cell is weight 1 on the land grid, open on the dry grid and solid on every water grid at low tide, and weight 2, solid on the dry grid and open on the water grids (by their margin) at high tide; a chamber cell is rock at low tide and deep water (solid on the land grid) at high tide. A grid built after a turn reads the tide as it stands. The distance to land stays as the island was generated. A creature left on a cell its domains cannot use (land creatures need dry ground, and shallows only if they also wade; water creatures need water of their depth; air creatures are never stranded) is put on the nearest cell it can use within 8 tiles and plans its path again. Clients run no creatures and are sent nothing.

#### Scenario: The dry grid at each tide
- **GIVEN** the sandbar's grids bound to its tide at high tide
- **WHEN** the tide turns low and then high again
- **THEN** a band cell is solid on the dry grid, then open with a 2-cell path from the beach beside it, then solid again; and a water grid first built at low tide has the cell solid

#### Scenario: Nobody is left stuck
- **GIVEN** the sandbar with its creatures, every one moved onto an uncovered band cell
- **WHEN** the tide turns high
- **THEN** every creature stands on a cell its domains can use, and only the stranded ones were moved

#### Scenario: Somewhere to go
- **GIVEN** every band cell of the sandbar
- **WHEN** the nearest usable cell is asked for a fish at low tide and for a land creature at high tide
- **THEN** each has one within 8 tiles
