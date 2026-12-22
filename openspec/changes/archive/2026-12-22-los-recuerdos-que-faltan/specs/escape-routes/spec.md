## ADDED Requirements

### Requirement: The piece of map
A living player on the island who carries the keepsake *Pedazo de mapa* SHALL, once a run, have the host discover one route the island offers that nobody has found: the last of them in the order offered, 15 s of island time after the landing. It is told to every peer as any found route is, with its hint. On an island with nothing hidden it shows nothing and is kept for a later one; it never shows a route on the secret cay. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, a hidden carrier
- **GIVEN** one offline player with the piece of map, 15 s ashore on an island with one route nobody has found
- **WHEN** the next second passes
- **THEN** that route is discovered and its hint shows; no other route is shown for the rest of the run

#### Scenario: Nothing hidden
- **GIVEN** the same player on an island whose routes are all known
- **WHEN** 60 s pass
- **THEN** nothing is shown and the map still works on the next island
