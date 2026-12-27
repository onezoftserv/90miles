## MODIFIED Requirements

### Requirement: Someone else's signal fire
On an on-graph island whose own family (`IslandLayoutData.chain_family`: the drawn sandbar and coast cay have one too) fits the signal fire's set piece (`others_fire`: the sandbar, the coast cay, the mangrove, the reef and the rocky key, the families whose patrol lands squads; content-data "A set piece's place filters"), the signal fire SHALL stand when the piece's roll holds for that island: `chance` 0.2 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island` (2), so every peer knows it with no message and no other roll of the island moves. A run in which the fire has been lit (the run flag `set_piece:others_fire:lit`) never lights it again: on a later island whose roll holds, the keeper stands on every peer and the host lights nothing (the flag is read by the host at the moment, never at the furnish, so a joiner whose flags come before its island is built still has the keeper the host's messages are for).

The host SHALL light it once in the stay, at a moment on dice of its own between 30 and 90 s (data) after the island is furnished; while no player is on the island (every one put to sea, gone by a route or dead), and while the weather puts fires out (a squall, in which a fire lit would be out in seconds), the moment waits. It is an ordinary fire (the `fire` recipe's structure, spawned lit as a built one is) that burns 420 s (data): it keeps company, cooks, takes wood when low, goes out in a squall and is put out by anyone with the fire's own hold. It stands on the far point: among the cells where a fire may stand (land that is not the mangrove's roots, not sand the tide takes back, with no site or structure on it), under no roof and within 2 tiles (data) of the open sea, so that its smoke draws a boat in sight by day and by night, the cell whose distance to the nearest of the players on the island and the raft site is greatest; a tie goes to the first cell in reading order. With no such cell it is not lit and the run flag is not set. Lit, it sets the run flag, and every player on the island reads where the fire is by the compass point (north, south, east or west, the larger of the two offsets) from their own place, with a word that is not the smoke's, whose sign at the edge of the view points at people (ui-shell "Smoke inland"): «¡Candela pa'l norte! Alguien la prendió en la punta y eso trae a la guardia.»

When the fire still burns 45 s (data) after it was lit and no boat has docked for it, the host SHALL bring the patrol sooner by the informer's means (guardacostas-stealth "A set piece that reports the party"): the island's boats that are away come to their horizon now, and an island whose patrol roll left it no boat gets the boats its patrol rule names. From there the patrol's own smoke rule answers the fire. When the fire goes out (put out, rained out or burnt down) before any boat docked for it, every player on the island reads «La candela de la punta se apagó antes de que la vieran.» once. The fire calls no patrol of its own beyond that, lays nothing and moves nothing of the island's. Solo: the one offline player reads it, and puts it out or lets it burn alone.

#### Scenario: Solo, put out unseen
- **GIVEN** one offline player on the coast cay (island 2), the signal fire's roll holding there, every patrol boat away
- **WHEN** the fire is lit and the player puts it out with the fire's hold before 45 s have passed
- **THEN** no boat docks for it, no boat is brought sooner, and the player reads the line that it went out unseen

#### Scenario: The far point
- **GIVEN** the coast cay with one player standing at the raft site
- **WHEN** the fire is lit
- **THEN** it stands on a cell where a fire may stand, within 2 tiles of the open sea and under no roof, and no such cell lies farther from both the player and the raft site

#### Scenario: Where the smoke rose
- **GIVEN** the fire lit 30 tiles north of one player and 5 tiles east of them
- **WHEN** the player reads the line
- **THEN** it says the smoke rose to the north

#### Scenario: It draws the patrol
- **GIVEN** the fire lit on a reef whose patrol roll left it no boat
- **WHEN** 45 s pass with the fire burning
- **THEN** the island has the boats of its patrol rule at the start of their approach, and the first that comes in sight docks for the fire

#### Scenario: Its moment waits
- **GIVEN** one offline player on an island the fire's roll holds for, who puts to sea before its moment
- **WHEN** its moment comes
- **THEN** it is not lit and the run flag is not set

#### Scenario: Not in a squall
- **GIVEN** one offline player on an island the fire's roll holds for, a squall blowing when its moment comes
- **WHEN** the squall passes
- **THEN** it is lit then, and not before

#### Scenario: Only where the patrol lands squads
- **GIVEN** the signal fire's set piece pinned to stand
- **WHEN** the coast cay, a reef, the lighthouse and the storm key are furnished
- **THEN** the coast cay and the reef stand it, the lighthouse and the storm key do not

#### Scenario: One stay in five, once a run
- **GIVEN** 2,000 run seeds and island 3
- **WHEN** the fire's roll is read for each
- **THEN** it holds for 17 to 23% of them, never at run seed 0, and in a run whose flag says the fire was lit, the host lights none on a later island

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the signal fire pinned to stand and pinned not to stand on the coast cay
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups and creatures are the same
