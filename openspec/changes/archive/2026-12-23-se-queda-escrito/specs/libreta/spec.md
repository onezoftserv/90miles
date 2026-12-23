## ADDED Requirements

### Requirement: What somebody who knows shows stays written
When every way off an island is shown at once (from a lookout, or by a companion who knows them), the libreta SHALL keep the hint of each, on every player's screen, exactly as it keeps a way found on foot, and SHALL no longer say that there is another to look for. The hints SHALL not be shown a second time on the notice row. A player who joins later SHALL have them written too. The same holds for exactly 1 player, offline.

#### Scenario: A lone player climbs the lighthouse
- **GIVEN** exactly 1 player, offline, on the lighthouse key, whose libreta says there is another way off
- **WHEN** they climb the tower
- **THEN** the libreta has the hint of every way off, and no longer says to look for another

#### Scenario: A friend, and one who comes later
- **GIVEN** a host and a friend on an island with ways off nobody has found
- **WHEN** Tomás names them all, and then a third player joins
- **THEN** the three libretas read the same
