# Spec Delta

## ADDED Requirements

### Requirement: A chain variant's own POIs and routes
Besides its own signature POI, a chain variant MAY list POIs and route rows of its own and the number of routes its islands offer. On an island that draws such a variant, the generator SHALL place the variant's POIs as well as the chain's, each required as a guaranteed POI is and checked against its walk band, and the island's POI count rises by their number. The variant's route rows join the chain's table, and the island offers the variant's number of routes in place of the chain's. Everything else is the chain's: its ground rule, its size at its ramp stage, its shape, its other POIs and routes, its creatures' spawn rules, and its id. The draw is the one the chain variants already make, so which variant an island gets does not change. A standard island, and a variant that lists none of these, are generated exactly as before: same text, same island hash. With exactly 1 player, offline, the same island is generated.

#### Scenario: The resort's own POIs and routes are generated
- **GIVEN** the shipped `storm_family` chain and a run seed whose island 5 draws the hotel
- **WHEN** the island is generated
- **THEN** it holds the pool and the generator shed besides the chain's guaranteed POIs, and its route table holds the almendrón and the board besides the raft, the tarp sail and the wreck route

#### Scenario: A standard storm key is unchanged
- **GIVEN** run seeds whose island 5 draws the standard storm key
- **WHEN** their islands are generated
- **THEN** each has the family's house, no `variant` line, and the same text and island hash as before a variant could add POIs or routes

### Requirement: The half-built hotel
The storm key (`storm_family`) SHALL list the variant `hotel` with weight 0.5 against the standard's 1.0, so about one storm key in three is the half-built hotel (`docs/ISLANDS.md` "Chain variants", storm key Variant B). The island is named "El hotel a medio hacer" ("The half-built hotel") with its own description, and each player says one line on landing. Its signature POI is the hotel's concrete shell in place of the family's house: a 3×3 roofed floor on the lee side at least 4 tiles from the water, which shelters whoever stands under it from the hurricane, the wind and lightning as the house does. It has no bed and lays no cups or coconuts. Rosita and her family do not stand on it, so nobody calls the party in: the weather window's countdown and each player's own warning line tell the storm. Its own POIs are the old swimming pool (a fresh-water source to boil) and the generator shed (2 to 4 55-gallon drums and 1 or 2 fuel jugs). It offers 3 to 4 routes (the standard 2 to 3): the raft and the tarp sail always, Papo's launch rolled at half as on the standard, and the almendrón (weight 0.8, its beached car) and the board (weight 1.0, the rental shack) rolled (`docs/ISLANDS.md` storm key "Escape routes"). The casuarina grove, the wreck field, the flotsam line, the driftwood, the hurricane and the creatures' posts are the standard's. Exactly 1 player can still build a raft from what it holds after the hurricane.

#### Scenario: Solo, landing at the hotel
- **GIVEN** exactly one offline player whose run's storm key draws the hotel
- **WHEN** they land on it
- **THEN** the map page names it "El hotel a medio hacer", their player says the hotel's line once, the hotel's shell, the pool and the generator shed stand, and Rosita is not on the island

#### Scenario: Solo, the hurricane under the hotel's roof
- **GIVEN** exactly one offline player standing under the hotel's roof when the hurricane comes in
- **WHEN** it blows
- **THEN** the wind neither pushes nor hurts them, and no lightning strikes them

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `storm_family` chain (standard 1.0, the hotel 0.5)
- **WHEN** the variant is drawn at island index 5 for run seeds 1 to 400
- **THEN** the hotel comes on 25% to 42% of them and the standard on the rest

#### Scenario: The hotel generates without the fallback
- **GIVEN** the shipped `storm_family` chain with the hotel pinned
- **WHEN** island 5 is generated for run seeds 1 to 40
- **THEN** none uses the chain's fallback island, every one holds the shell, the pool and the generator shed inside their walk bands, and each offers 3 or 4 routes with the raft and the tarp sail among them (2, only when a rolled route's starter finds no place)

### Requirement: The resort's pool
The hotel's swimming pool SHALL be a fresh-water source drawn at the pool itself, not lying as a pick-up. A player who holds interact at the pool for 1 s takes one cup of pool water into their inventory (a player with no room takes nothing), and can draw the next at once. It never runs dry, the island's ramp stage does not thin it, and a party draws at the same pace as a lone player. Every client in the run sees each draw. A lone player draws from it as a party does.

#### Scenario: Solo, scooping the pool
- **GIVEN** exactly one offline player at the pool with room in their bag for 3 cups
- **WHEN** they hold interact for 1 s four times in a row
- **THEN** they hold 3 cups of pool water, the fourth press took nothing, and the pool is as it was

#### Scenario: A client scoops the pool
- **GIVEN** a host and a client at the hotel
- **WHEN** the client's player draws from the pool
- **THEN** the cup of pool water is in the client's player's bag on the host and the client
