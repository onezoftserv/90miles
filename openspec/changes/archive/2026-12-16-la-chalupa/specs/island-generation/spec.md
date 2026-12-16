## ADDED Requirements

### Requirement: The patrol dinghy
On an on-graph island whose own family (`IslandLayoutData.chain_family`: the drawn sandbar and coast cay have one too) fits the patrol dinghy's set piece (`patrol_dinghy`: the sandbar, the coast cay, the mangrove, the reef and the rocky key, the families whose patrol lands squads; content-data "A set piece's place filters", read by the island's own family), the patrol dinghy SHALL stand when the piece's roll holds for that island: `chance` 0.5 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island` (2), so every peer knows it with no message and no other roll of the island moves. A run that stole a dinghy (the run flag `set_piece:patrol_dinghy:robada`) never meets it again: on a later island whose roll holds, the keeper stands on every peer and the host offers nothing (the flag is read by the host at the moment, never at the furnish).

On an island where it stands, the host SHALL watch for the dinghy left alone: the first time a patrol boat of the island has its squad ashore and searching (not heading back to the dinghy, the dinghy not stolen) with every soldier of that squad more than 10 tiles (data) from the dinghy's landing cell, while a player is on the island, the host offers the guard's dinghy as a route (escape-routes "Steal the guard's dinghy"), and every player on the island reads where it lies by the compass point (north, south, east or west, the larger of the two offsets) from their own place: «La guardia dejó su chalupa sola en la orilla del norte. Con los remos puestos.» When that squad heads back to its dinghy, rows out or is gone with its boat before anyone took it, the dinghy is no longer offered, and every player on the island reads «La guardia vuelve a su chalupa.» once. It is offered at most once a stay: a later squad of the same stay leaves nothing to take. It lays nothing and moves nothing of the island's. Solo: the one offline player reads it and takes it or leaves it alone.

#### Scenario: Solo, left alone
- **GIVEN** one offline player on the coast cay (island 2), the patrol dinghy's roll holding there, a boat's squad ashore searching
- **WHEN** its last soldier walks more than 10 tiles from the beached dinghy
- **THEN** the island offers the route `chalupa`, already found, its carrier on the shore water beside the dinghy, and the player reads that the guard left their dinghy alone, with the compass point from their place

#### Scenario: Not while they are near
- **GIVEN** a squad just landed on an island where the patrol dinghy stands, one soldier 6 tiles from the dinghy and the others farther
- **WHEN** the host checks it
- **THEN** nothing is offered and no line is read

#### Scenario: They come back for it
- **GIVEN** the dinghy offered and nobody taking it
- **WHEN** the squad heads back to its dinghy
- **THEN** its carrier is gone on every peer, the route cannot be started, and the player reads that the guard are going back to their dinghy

#### Scenario: Once a stay
- **GIVEN** a stay in which the dinghy was offered and the squad rowed back with it
- **WHEN** the boat docks again later and its new squad walks off
- **THEN** nothing is offered

#### Scenario: Once a run
- **GIVEN** a run that stole a dinghy on island 2, and island 3 whose roll holds
- **WHEN** a squad on island 3 walks away from its dinghy
- **THEN** nothing is offered

#### Scenario: Only where the patrol lands squads
- **GIVEN** a lighthouse key, a storm key, a shipwreck reef, the last bar and island 1
- **WHEN** they are furnished at any run seed
- **THEN** the patrol dinghy stands on none of them

#### Scenario: One stay in two
- **GIVEN** 400 run seeds and islands 2 and 3 of each
- **WHEN** the piece's roll is read on each
- **THEN** it holds on about half of them, and at run seed 0 on none
