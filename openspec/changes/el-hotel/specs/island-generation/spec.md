# Spec Delta

## ADDED Requirements

### Requirement: A chain variant's own POIs and routes
A chain variant MAY list POIs and route rows of its own and the number of routes its islands offer. On an island that draws it, the generator SHALL place the variant's POIs as well as the chain's, each required and checked against its walk band as a guaranteed POI is; its route rows join the chain's table and its route count replaces the chain's. Everything else is the chain's, and the variant draw is unchanged. A standard island is generated exactly as before. Solo: the same island.

#### Scenario: The resort's own POIs and routes are generated
- **GIVEN** the shipped `storm_family` chain and a run seed whose island 5 draws the hotel
- **WHEN** the island is generated
- **THEN** it holds the pool and the generator shed besides the chain's guaranteed POIs, and its route table holds the almendrón and the board besides the raft, the tarp sail and the wreck route

#### Scenario: A standard storm key is unchanged
- **GIVEN** run seeds whose island 5 draws the standard storm key
- **WHEN** their islands are generated
- **THEN** each has the family's house, no `variant` line, and the same text and island hash as before a variant could add POIs or routes

### Requirement: The half-built hotel
The storm key (`storm_family`) SHALL list the variant `hotel` with weight 0.5 against the standard's 1.0, so about one storm key in three is the half-built hotel, "El hotel a medio hacer" ("The half-built hotel"). Its signature POI is the hotel's concrete shell in place of the family's house: a 3×3 roofed floor on the lee side at least 4 tiles from the water that shelters from the hurricane, the wind and lightning as the house does, with no bed, cups or coconuts. Solo: the same.

#### Scenario: Solo, the hurricane under the hotel's roof
- **GIVEN** exactly one offline player standing under the hotel's roof when the hurricane comes in
- **WHEN** it blows
- **THEN** the wind neither pushes nor hurts them, and no lightning strikes them

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `storm_family` chain (standard 1.0, the hotel 0.5)
- **WHEN** the variant is drawn at island index 5 for run seeds 1 to 400
- **THEN** the hotel comes on 25% to 42% of them and the standard on the rest

### Requirement: What the hotel holds instead of the family
On the hotel Rosita and her family SHALL NOT stand, so the weather window's countdown and each player's own warning line tell the storm. Its own POIs are the old swimming pool and the generator shed (2 to 4 55-gallon drums and 1 or 2 fuel jugs). It offers 3 to 4 routes: the raft and the tarp sail always, Papo's launch at half as on the standard, and the almendrón (weight 0.8) and the board (1.0) rolled. The rest is the standard's. Exactly 1 player can still build a raft.

#### Scenario: Solo, landing at the hotel
- **GIVEN** exactly one offline player whose run's storm key draws the hotel
- **WHEN** they land on it
- **THEN** the map page names it "El hotel a medio hacer", their player says the hotel's line once, the hotel's shell, the pool and the generator shed stand, and Rosita is not on the island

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
