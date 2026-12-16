## MODIFIED Requirements

### Requirement: Storm key contents
Island `storm_family` SHALL be a generated island (a long key: 64×104 cells, its spine running north and south, 1,500–1,900 land cells, the far end 10–28 s from the landing, the landing on the lee shore, out of the wind's way) with these POIs: the family's house on the lee side at least 4 tiles from the water (the signature: a 3×3 roofed room drawn as a house, Rosita standing at its door, 2 rain cups and 2 coconuts the family shares, laid again each dawn); the casuarina grove on scrub (2 hardwood and 3 dry grass, laid again after a squall); the wreck field on the windward beach (3 driftwood, 1 rope and 1 inner tube, laid again after the hurricane at three times their count); and the reef's flotsam line on the beach. The found pages a reef lays beside its empty raft (the caulking recipe, the son's photo, the uncle's watch) are laid at the wreck field instead, by the same rules, so no page is laid twice in a run. Driftwood lies on the windward beach (6, back after a squall). No palm grove, no fresh-water source other than the house's cups and the rain. It always offers the raft, the raft under sail and the family's boat (the boat only on the standard key: el-bote-amarrado), and rolls the wreck route at half. It has no growth row and no shape deal: the same island at any index. Exactly 1 player can build a raft from what it holds after the hurricane.

#### Scenario: A solo storm key holds the family and a raft's parts
- **GIVEN** island 5 of `storm_family` generated for a 1-player run, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its POIs and pick-ups are read
- **THEN** each holds the family's house (its 9 cells roofed, every one at least 4 tiles from the water), the casuarina grove, the wreck field and the flotsam line; at least 6 driftwood, 2 inner tubes and 3 rope; and the wreck field's pick-ups refill after the hurricane

#### Scenario: The empty raft's pages on a path with no reef
- **GIVEN** a solo run that takes the mangrove at island 3, the lighthouse at island 4 and the storm key at island 5, with Yunior travelling
- **WHEN** the storm key loads
- **THEN** the caulking recipe, the son's photo and the uncle's watch lie beside the wreck field, each once

#### Scenario: Two hundred keys
- **GIVEN** run seeds 1 to 200 at island 5
- **WHEN** each storm key is generated
- **THEN** none falls back to the fallback island (measured by hand and recorded in the change's design)

### Requirement: A chain variant's own POIs and routes
A chain variant MAY list POIs and route rows of its own and the number of routes its islands offer, and MAY name route rows of the chain its islands leave out (`absent_route_ids`: the family's boat on the hotel, whose family is not there). On an island that draws it, the generator SHALL place the variant's POIs as well as the chain's, each required and checked against its walk band as a guaranteed POI is; the rows it names are taken out of the chain's table, its own route rows join that table and its route count replaces the chain's. Everything else is the chain's, and the variant draw is unchanged. A standard island is generated exactly as before. Solo: the same island.

#### Scenario: The resort's own POIs and routes are generated
- **GIVEN** the shipped `storm_family` chain and a run seed whose island 5 draws the hotel
- **WHEN** the island is generated
- **THEN** it holds the pool and the generator shed besides the chain's guaranteed POIs, and its route table holds the almendrón and the board besides the raft, the tarp sail and the wreck route, and not the family's boat

#### Scenario: A standard storm key is unchanged
- **GIVEN** run seeds whose island 5 draws the standard storm key
- **WHEN** their islands are generated
- **THEN** each has the family's house, no `variant` line, and the same text and island hash as the island generated with no variant at all

### Requirement: What the hotel holds instead of the family
On the hotel Rosita and her family SHALL NOT stand, so the weather window's countdown and each player's own warning line tell the storm. Its own POIs are the old swimming pool and the generator shed (2 to 4 55-gallon drums, 1 or 2 fuel jugs and, half the time, a botija: la-botija, as `docs/ISLANDS.md` §7's escape routes give it). It offers 3 to 4 routes: the raft and the tarp sail always, Papo's launch at half as on the standard, and the almendrón (weight 0.8) and the board (1.0) rolled. The family's boat is not offered: the family is not there. The rest is the standard's. Exactly 1 player can still build a raft.

#### Scenario: Solo, landing at the hotel
- **GIVEN** exactly one offline player whose run's storm key draws the hotel
- **WHEN** they land on it
- **THEN** the map page names it "El hotel a medio hacer", their player says the hotel's line once, the hotel's shell, the pool and the generator shed stand, and Rosita is not on the island

#### Scenario: The hotel generates without the fallback
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 40
- **THEN** none uses the chain's fallback island, every one holds the shell, the pool and the generator shed inside their walk bands, and each offers 3 or 4 routes with the raft and the tarp sail among them (2, only when a rolled route's starter finds no place) and never the family's boat

#### Scenario: The shed's botija comes half the time
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 80
- **THEN** the generator shed holds a botija on 30% to 70% of them, and never more than one
