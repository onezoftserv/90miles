## ADDED Requirements

### Requirement: The smoke inland reads as smoke
The smoke that says somebody is on the island SHALL be drawn as a small fire with separate puffs that rise, grow, lean and come apart, each with a dark edge, in the master palette, at its own size and never stretched. It SHALL stand in a small window of the HUD's, with the raft site's arrow beside it pointing at whoever keeps the fire, so that it is never taken for a fire on the sand under it. The same with exactly 1 player, offline.

#### Scenario: Solo, over the surf
- **GIVEN** one offline player with somebody unmet beyond the view's east edge, where the edge is white surf
- **WHEN** the smoke shows
- **THEN** its puffs and its fire stand out from the foam by their dark edges, and go on rising

#### Scenario: Solo, over the beach
- **GIVEN** one offline player with somebody unmet beyond the view's south edge, and a fuel drum on the sand there
- **WHEN** the smoke's sign passes over the drum
- **THEN** it reads as a sign in its window with an arrow down, and not as the drum burning
