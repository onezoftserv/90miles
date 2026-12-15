# Spec Delta

## ADDED Requirements

### Requirement: A chain variant's own generation
A chain variant MAY name its own signature POI and walk bands for its own POIs. On an island that draws such a variant, the generator SHALL place the variant's signature POI in place of the chain's (first, and required, as the chain's would be) and check it against the variant's walk band; every other POI, the ground rule, the island's size at its ramp stage, its shape, the landing, the routes and the creatures' spawn rules stay the chain's, and the island keeps its chain id. The variant applies after the ramp stage, so a chain's growth rows cannot drop it, and before the shape, so the shape family scales its walk band as it scales the chain's. The draw is the one the chain variants already make (its own dice), so which variant an island gets does not change. A standard island is generated exactly as before: its rows, places, text and island hash do not change. A variant that names no signature POI changes nothing about the generation. With exactly 1 player, offline, the same island is generated.

#### Scenario: The quarry stands where the colony would
- **GIVEN** the shipped `rock_colony` chain and a run seed whose island 4 draws the quarry
- **WHEN** the island is generated
- **THEN** it has the POI `cantera` and no `colonia_de_aves`, and its radio cave, cairn, rock pools and flotsam line stand as on a standard rocky key

#### Scenario: A standard rocky key is unchanged
- **GIVEN** run seeds whose island 4 draws the standard rocky key
- **WHEN** their islands are generated
- **THEN** each has the bird colony, no `variant` line, and the same text and island hash as before variants could change the generation

#### Scenario: The quarry generates without the fallback
- **GIVEN** the shipped `rock_colony` chain with the quarry pinned
- **WHEN** island 4 is generated for 200 run seeds
- **THEN** none uses the chain's fallback island and every one passes its checks, the quarry inside its walk band from the landing

### Requirement: The quarry
The rocky key (`rock_colony`) SHALL list the variant `cantera` (the quarry) with weight 0.5 against the standard's 1.0, so about one rocky key in three is the quarry (`docs/ISLANDS.md` "Chain variants", rocky key Variant B). The quarry island is named "La cantera" ("The quarry") with its own description, and each player says "Bloques corta'os... Esto fue una cantera. Por ahí tiene que haber agua." ("Cut blocks... This was a quarry. There's got to be water somewhere.") once on landing. Its signature POI is the old quarry with its flooded pit, in place of the bird colony: no gull colonies roost on the rock round it and no bird eggs are laid (a colony may still nest on the pebble beach, as on any island from the second on). Four to six scorpions stand among the loose stones within 5 tiles of the quarry (creatures-ai "The scorpion under the stone"). With exactly 1 player, offline, the island is the same.

#### Scenario: Solo, landing on the quarry
- **GIVEN** exactly one offline player whose run's rocky key draws the quarry
- **WHEN** they land on it
- **THEN** the map page names it "La cantera", their player says the quarry's line once, the quarry stands with its pit, and no gull colony roosts on the rock

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `rock_colony` chain (standard 1.0, the quarry 0.5)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the quarry comes on 25% to 42% of them and the standard on the rest

### Requirement: The quarry's flooded pit
The quarry's pit SHALL hold 20 cups of fresh water (rain cups), drawn at the pit itself, not lying as a pick-up. A player who holds interact at the pit for 1 s takes one cup into their inventory (a player with no room takes nothing and the cup stays), and can draw the next at once. After the 20th cup the pit is dry for the rest of the stay: it looks dry, its prompt says no water is left, and a press takes nothing; no squall fills it again. The 20 cups are the party's, shared, whatever its size, and the island's ramp stage does not thin them. The host keeps the cups left; every client in the run sees each draw and the dry pit, and a joiner reads the cups left with the join state. A lone player draws the same 20 cups.

#### Scenario: Solo, twenty cups and dry
- **GIVEN** exactly one offline player at the quarry's pit with room for every cup
- **WHEN** they draw 21 times
- **THEN** they hold 20 rain cups, the 21st press takes nothing, the pit looks dry and its prompt says no water is left

#### Scenario: A client sees the pit go dry
- **GIVEN** a host and a client on the quarry, the pit with 1 cup left
- **WHEN** the client's player draws it
- **THEN** the host and the client both see the pit dry and the client's player holds the cup

#### Scenario: A joiner reads a dry pit
- **GIVEN** a quarry whose pit the party has drawn dry
- **WHEN** a player joins the run on that island
- **THEN** the joiner's pit is dry and a press there takes nothing
