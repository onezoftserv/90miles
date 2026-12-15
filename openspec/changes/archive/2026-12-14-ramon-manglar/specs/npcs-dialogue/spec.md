# Spec Delta: npcs-dialogue

## ADDED Requirements

### Requirement: Ramón on the mangrove key
When island 3 of a run is the mangrove key (`mangrove_maze`) instead of the first reef, Ramón SHALL stand on it as he does on the first reef: on the free dry cell beside the hardwood hammock (`hamaca_dura`) that a player can walk to from the landing, never in the roots, and on no other mangrove island number. *Las nasas* SHALL work there exactly as on the first reef, with his four `nasa_de_ramon` laid in the shallows beside the mangrove within 14 tiles of him, 4 apart, and a moray 2 tiles from each of the first two, all only once the favour is asked; when too few such cells fit, the traps SHALL still go down, first without the roots beside them and then without the spacing. His first reef keeps its own placement and traps. His lines about the traps SHALL name no reef, so they fit either island. Solo: one player mends his trap, hauls the four and rides La Esperanza II from the mangrove.

#### Scenario: Solo, the traps by the roots
- **GIVEN** one offline player on a journey whose island 3 is the mangrove key, who has mended Ramón's trap there
- **WHEN** his thanks end with the ask for *Las nasas*
- **THEN** four traps lie in the shallows within 14 tiles of him, each one a player can wade to, and two morays lie 2 tiles from two of them

#### Scenario: Solo, the hand-over on the mangrove
- **GIVEN** that player holding the four traps
- **WHEN** they complete the hold on Ramón
- **THEN** the flag `ramon_las_nasas_done` is set and La Esperanza II is moored on the shore water nearest him, his to carry

#### Scenario: Nobody asks
- **GIVEN** a run whose island 3 is the mangrove key
- **WHEN** nobody talks to Ramón there
- **THEN** no trap and no moray of his is laid, and the island keeps its own loot and creatures

#### Scenario: The first reef is unchanged
- **GIVEN** a run whose island 3 is the first reef
- **WHEN** Ramón is placed
- **THEN** he stands beside the lobster traps as before, and his traps go down at the reef's edge
