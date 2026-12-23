## ADDED Requirements

### Requirement: Keepsakes that say they helped
A keepsake whose work nothing else on the screen shows (the Pluma de galleguito, the Nudo del pescador, the Pedazo de mapa) SHALL say one line of its own on the notice row, as news, the first time in a run it does that work, to the player who carries it and to nobody else. The feather does it when a gull would have gone for its holder's food, the knot when a rock or debris hits the raft and the raft is still whole, the map when it shows a way off, after that way's own hint. The words are the keepsake's data in Spanish and English, and a keepsake without them says nothing. A dead player's keepsake does no work and says nothing. A run left for later remembers which have spoken, on the island it was left on too. It works the same with exactly one player offline.

#### Scenario: Solo, a gull
- **GIVEN** exactly one player, offline, with the feather and a coconut, near a gull
- **WHEN** the gull looks for food twice
- **THEN** the coconut is still there and the feather's line showed once

#### Scenario: Solo, a rock
- **GIVEN** exactly one player, offline, on a raft with the knot
- **WHEN** a rock hits the raft and it holds
- **THEN** the knot's line shows; had the raft broken, nothing would

#### Scenario: Two players
- **GIVEN** a host and a client who carries the knot
- **WHEN** debris hits their raft
- **THEN** the client reads the line and the host does not
