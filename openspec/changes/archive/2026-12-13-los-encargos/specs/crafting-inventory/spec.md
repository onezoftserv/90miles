# Spec Delta: crafting-inventory (los-encargos)

## ADDED Requirements

### Requirement: A found page that waits for a run flag
A found page with a `while_flag` SHALL be laid only on islands that load while that run flag is set, by the rules of a found page otherwise (beside its point of interest, on the first islands from its `from_island` that have it, as many as it says, again when such an island loads anew while the flag holds). An island that loads without the flag neither gets the page nor counts toward its islands. A page with no `while_flag` is laid as before. Solo and co-op are the same.

#### Scenario: Solo, no flag, no page
- **GIVEN** one offline player whose run never set the page's flag
- **WHEN** they reach every island that has the page's point of interest
- **THEN** the page lies on none of them

#### Scenario: Solo, the flag set on the way
- **GIVEN** one offline player whose run sets the flag on island 3, a page of one island from island 3 whose point stands on islands 3 and 4
- **WHEN** they reach island 4
- **THEN** the page lies beside island 4's point, island 3 having loaded before the flag was set

### Requirement: Yunior's errands lie where he travels
While Yunior travels with the party (`companion_yunior_alive`), the run SHALL lay the solar charger (`cargador_solar`) beside the flotsam line from island 3 on and his uncle's watch (`reloj_del_tio`) beside an empty raft from island 4 on, each on one island of the run, by "A found page that waits for a run flag". Both are oddities that never appear as random loot, worth 3 and 4 in trade, and kept when their carrier goes overboard. Solo: the one player finds both.

#### Scenario: Solo, not before he joins
- **GIVEN** one offline player who never meets Yunior
- **WHEN** they reach islands 3 to 6
- **THEN** no charger and no watch lie on any of them

#### Scenario: Solo, after he joins on the coast cay
- **GIVEN** one offline player whom Yunior joined on island 2
- **WHEN** they reach island 3, a reef, and then the next reef from island 4
- **THEN** island 3 has the charger within 6 tiles of its flotsam line and no watch, and that next reef has the watch within 6 tiles of its empty raft and no charger

#### Scenario: Not once he is gone
- **GIVEN** one offline player whose Yunior joined on island 2 and was left behind there
- **WHEN** they reach island 3 and then island 4
- **THEN** no charger lies on island 3 and no watch on island 4 (his flag went as the island he stayed on was left, before the pages were laid)

#### Scenario: Again on a restart while he lives
- **GIVEN** the charger laid on island 3 and the watch on island 4, with Yunior in the party
- **WHEN** a restart sends the party back to island 3
- **THEN** the charger lies beside its flotsam line again, and no watch
