## ADDED Requirements

### Requirement: Speech bubbles keep clear of each other
A speech bubble that would cover an older one on screen SHALL move straight up until it is 2 px clear of every older bubble it covered; the older bubble keeps its place over its speaker. Bubbles that do not touch do not move. This holds for players', signs' and the coast guard's lines alike. With exactly 1 player, offline, the player's own lines keep clear of the coast guard's.

#### Scenario: The thought and the loudhailer
- **GIVEN** a solo run, offline, with exactly 1 player, swimming beside the patrol boat while it calls out
- **WHEN** the player's own line shows over them
- **THEN** it sits above the loudhailer's line and both can be read
