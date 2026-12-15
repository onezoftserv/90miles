## MODIFIED Requirements

### Requirement: The fishing village
The coast cay SHALL list the variant `caserio` with weight 0.5 against the standard's 1.0, so about one coast cay in three is the fishing village (`docs/ISLANDS.md` "Chain variants", coast cay Variant B). It is drawn whole: the coast cay's own coast, lagoon, dunes, landing, workbench, raft site, palms, aloe, rope cache, flotsam line, driftwood and dry grass, with the observation post gone from the rocky point and the village standing there instead. The village is three fishermen's houses down the point, each a 3×3 roof (the island's only shade, its shelter and its hiding places), each with a wall slogan that has a reply written under it and a grapefruit that comes back each dawn; between them they hold 2 bicycle tubes, 2 55-gallon drums, the signal mirror and, in the third house with the drums, a botija (la-botija: always, since a drawn island lays what it draws; `docs/ISLANDS.md` §2's fishermen's houses gave it 30%, and the village itself comes on about one coast cay in three). The rusted well among the houses is a drinking spot with the lagoon's brackish water. The dock on the bay holds a fuel jug. Behind the houses, on the point's east shore, lie the almendrón's parts (pliers, the propeller, 6 nails, 2 drums and 2 rope). Its routes are the raft (guaranteed), Ramón's cove (rolled at 0.4, as on the standard) and the almendrón (rolled at 0.6; offered, its car waits on the water beside its parts). The island is named "El caserío" ("The fishing village") with its own description, and each player says one line on landing. Tania, whose story is the post, does not stand on it. Counts are fixed, not scaled by party size, and exactly 1 player can build the raft from what it holds.

#### Scenario: Solo, landing in the village
- **GIVEN** exactly one offline player whose run's coast cay draws the village
- **WHEN** they land on it
- **THEN** the map page names it "El caserío", their player says the village's line once, three houses stand on the rocky point, no observation post stands, and Tania is not on the island

#### Scenario: The village loads
- **GIVEN** the village's layout
- **WHEN** the island is built
- **THEN** it has 5 palms holding 10 coconuts, its pick-ups are 3 grapefruit, 2 bicycle tubes, 2 drums, 1 mirror and 1 botija in the houses, 1 fuel jug on the dock, the pliers, the propeller, 6 nails, 2 drums and 2 rope behind the houses, 4 aloe, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood and 2 dry grass by the workbench; it has 4 signs (three slogans in the houses and the crossed sticks), two drinking spots (the lagoon and the well), one raft build site, and the houses' cells are its only shaded cells

#### Scenario: Solo, drinking at the well
- **GIVEN** one offline player at the village's well at thirst 50 with thirst drain stopped
- **WHEN** they hold interact there for 2 s
- **THEN** their thirst is 60 at once and 55 thirty seconds later, as at the lagoon

#### Scenario: Solo, the grapefruit comes back
- **GIVEN** one offline player who took the grapefruit from a house in the village
- **WHEN** the next dawn comes
- **THEN** a grapefruit lies in that house again

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped coast cay (standard 1.0, the village 0.5)
- **WHEN** the variant is drawn at island index 2 for run seeds 1 to 400
- **THEN** the village comes on 25% to 42% of them and the standard on the rest

#### Scenario: The almendrón rolls in the village
- **GIVEN** the village drawn for run seeds 1 to 200
- **WHEN** each island's routes are rolled
- **THEN** every one offers the raft, and the almendrón is offered on 45% to 75% of them

### Requirement: What the hotel holds instead of the family
On the hotel Rosita and her family SHALL NOT stand, so the weather window's countdown and each player's own warning line tell the storm. Its own POIs are the old swimming pool and the generator shed (2 to 4 55-gallon drums, 1 or 2 fuel jugs and, half the time, a botija: la-botija, as `docs/ISLANDS.md` §7's escape routes give it). It offers 3 to 4 routes: the raft and the tarp sail always, Papo's launch at half as on the standard, and the almendrón (weight 0.8) and the board (1.0) rolled. The rest is the standard's. Exactly 1 player can still build a raft.

#### Scenario: Solo, landing at the hotel
- **GIVEN** exactly one offline player whose run's storm key draws the hotel
- **WHEN** they land on it
- **THEN** the map page names it "El hotel a medio hacer", their player says the hotel's line once, the hotel's shell, the pool and the generator shed stand, and Rosita is not on the island

#### Scenario: The hotel generates without the fallback
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 40
- **THEN** none uses the chain's fallback island, every one holds the shell, the pool and the generator shed inside their walk bands, and each offers 3 or 4 routes with the raft and the tarp sail among them (2, only when a rolled route's starter finds no place)

#### Scenario: The shed's botija comes half the time
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 80
- **THEN** the generator shed holds a botija on 30% to 70% of them, and never more than one
