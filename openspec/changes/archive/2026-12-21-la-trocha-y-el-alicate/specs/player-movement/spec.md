## ADDED Requirements

### Requirement: A trail cut through the mangrove
A player who stands on mangrove ground with an item in hand that can cut a path (the trail's data names the capability: CUT_PATH, the machete's) SHALL cut the cell they stand on, once: the host decides it each physics frame for every player on the island who is alive, on their feet, nobody's captive and not taken. A cut cell lasts the stay. On a cut mangrove cell any player wades at the trail's share of their speed (0.8) instead of the mangrove's half, and with a cutting tool in hand a player wades uncut mangrove at the trail's share too. The tool in hand loses one use for every 10 new cells that player cut; a cell already cut costs nothing. A cut cell is still mangrove for everything else: it still hides a player, still shades, keeps no rain off and floods with the tide (flooded, it is water). Bare hands and tools without the capability cut nothing. Each peer draws the cut cells as trampled mud and stumps, under the players; drawing never changes the simulation. Solo: the one offline player cuts and wades the trail alone.

#### Scenario: Solo, the machete opens the roots
- **GIVEN** one offline player on the mangrove key, walking east through the roots for half a second
- **WHEN** they walk bare-handed, then again with the machete in hand, then again with nothing in hand
- **THEN** they cover half a walk the first time, 0.8 of a walk the second, and 0.8 of a walk the third on the trail the machete left, and they are hidden in the roots each time

#### Scenario: The machete wears every ten cells
- **GIVEN** a player with a fresh machete in hand
- **WHEN** they cut nine new mangrove cells, then a tenth, then walk the same ten again
- **THEN** the machete loses no use after nine, one use at the tenth, and none for the cells already cut

#### Scenario: Nothing is cut without the tool
- **GIVEN** a player on mangrove ground with nothing in hand, or with pliers
- **WHEN** the host steps the trail
- **THEN** no cell is cut and the player wades at the mangrove's half
