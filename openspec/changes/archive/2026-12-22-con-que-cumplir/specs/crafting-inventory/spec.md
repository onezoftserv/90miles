## MODIFIED Requirements

### Requirement: Yunior's errands lie where he travels
While Yunior travels with the party (`companion_yunior_alive`), the run SHALL lay the solar charger (`cargador_solar`) beside the flotsam line from island 3 on and his uncle's watch (`reloj_del_tio`) beside an empty raft from island 4 on, each on one island of the run, by "A found page that waits for a run flag". When the run reaches the last cay with him and has not given one of them out, that one SHALL lie by the last cay's wrack, on the bar and on the buoy, never on top of another pick-up. The watch may instead be on the drowned man of the shipwreck reef, who has it only while the run has not given it out: a page that lays an item, and the drowned man giving the watch, SHALL leave the run flag `found_page:<item>`, and an item whose flag was set otherwise SHALL be laid by no page. Both are oddities that never appear as random loot, worth 3 and 4 in trade, and kept when their carrier goes overboard. Solo: the one player finds both.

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

#### Scenario: Solo, one watch a run
- **GIVEN** one offline player with Yunior who took the watch from the drowned man
- **WHEN** they reach a later island with an empty raft
- **THEN** no watch lies there; and had an empty raft given it first, the drowned man would have had only his letters

#### Scenario: Solo, he joined on the last reef
- **GIVEN** one offline player whom Yunior joined on island 5, the last before the final cay, in a run that gave out neither thing
- **WHEN** they land on the final cay with him
- **THEN** the charger and the watch lie by its wrack where a player can walk, and the charger handed over there makes his call at once
