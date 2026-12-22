## ADDED Requirements

### Requirement: The furthest mile has an hour
From its first moment a run SHALL keep the furthest mile from Cuba it has got to, by the rule of "How far the run got", with the world's time at which it was gained, in whole world minutes since 06:00 of day 1. At sea it SHALL grow with the crossing. The hour of a landing SHALL be that of the landing. A detour to the secret cay SHALL add none, and going back an island SHALL take none away. Time asleep counts and a solo pause does not, since the world's clock says so. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, at sea
- **GIVEN** one offline player halfway from island 2 (mile 6) to island 3 (mile 20), at 14:00 of day 2
- **WHEN** they drown
- **THEN** the run's furthest mile is 13, and its hour is the one at which the raft passed mile 13

#### Scenario: Solo, sent back
- **GIVEN** the same player, rammed at mile 13 and returned to island 1
- **WHEN** they die there two days later
- **THEN** the furthest mile is still 13, with its first hour

### Requirement: The count of a trip
When a run ends, the game SHALL make one whole number of it that orders runs: the furthest mile first, with a landing before any mile; among landings, the companions who came ashore less the players dead at the end; among those still equal, the one whose last mile was gained earlier by the world's clock, in steps of 5 minutes. A player who only lost their connection is not a dead one, nor is one who died and came back. Beside the number the game SHALL keep twelve whole numbers: how they are laid out, the series, the size of the party, whether it landed, how it ended, the minutes of the last mile, the days, the companions ashore, the players dead, the player's oficio, the challenge and the sittings. The number SHALL never be shown to a player.

| The trip | Its number |
| --- | --- |
| Dead on island 1, at any hour | 109,999 |
| Dead at mile 52, gained at 12:00 of day 4 (4,680 minutes) | 52,109,063 |
| Landed at 06:00 of day 6 (7,200 minutes) with nobody | 91,108,559 |
| Landed at 06:00 of day 7 (8,640 minutes) with two companions | 91,128,271 |
| Four players, landed at 06:00 of day 7, two companions and one player dead | 91,118,271 |

#### Scenario: Solo, somebody beside you is worth a day
- **GIVEN** two offline players with one run number, one who lands on day 6 alone and one who lands on day 7 with Marisol and Papo
- **WHEN** their numbers are compared
- **THEN** the second is ahead

#### Scenario: Solo, stayed with the family
- **GIVEN** one offline player with two companions who stays on island 5
- **WHEN** the run ends
- **THEN** its number is that of mile 52 and not of a landing, and no companion is counted ashore

### Requirement: How a trip is said in a row
Where a trip is told in one row it SHALL say how it ended and the day of its last mile, in the player's language, by this table; *n* is the companions ashore and its part is left out when there are none. How many of a party made it is its size less the players dead at the end, and never under 1 (when it is 1 the Spanish verb is singular); whoever only lost their connection is not taken off, since they are not counted as lost.

| The trip | One player | A party of 4 with one dead (4 less 1: 3 made it) |
| --- | --- | --- |
| Ended at a mile | «Milla 52, día 4» / "Mile 52, day 4" | the same |
| Landed | «Llegó, día 6, con 2 más» / "Made it, day 6, with 2 in tow" | «Llegaron 3 de 4, día 6, con 2 más» / "3 of 4 made it, day 6, with 2 in tow"; when only one made it, «Llegó 1 de 4, día 6, con 2 más» / "1 of 4 made it, day 6, with 2 in tow" |
| Stayed | «Se quedó en el cayo, milla 52» / "Stayed on the cay, mile 52" | «Se quedaron en el cayo, milla 52» / "They stayed on the cay, mile 52" |
| Sent back | «Devuelto, milla 88» / "Sent back, mile 88" | «Devueltos, milla 88» / "Sent back, mile 88" |
| Given up | «Abandonó en la milla 20» / "Gave up at mile 20" | «Abandonaron en la milla 20» / "Gave up at mile 20" |

#### Scenario: Solo, a row
- **GIVEN** one offline player whose trip landed on day 6 with nobody
- **WHEN** it is told in a row
- **THEN** it reads "Llegó, día 6"
