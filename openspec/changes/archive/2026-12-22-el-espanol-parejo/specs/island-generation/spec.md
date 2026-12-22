## MODIFIED Requirements

### Requirement: The quarry
The rocky key (`rock_colony`) SHALL list the variant `cantera` (the quarry) with weight 0.5 against the standard's 1.0, so about one rocky key in three is the quarry (`docs/ISLANDS.md` "Chain variants", rocky key Variant B). The quarry island is named "La cantera" ("The quarry") with its own description, and each player says "Bloques cortaos... Esto fue una cantera. Por ahí tiene que haber agua." ("Cut blocks... This was a quarry. There's got to be water somewhere.") once on landing. Its signature POI is the old quarry with its flooded pit, in place of the bird colony: no gull colonies roost on the rock round it and no bird eggs are laid (a colony may still nest on the pebble beach, as on any island from the second on). Four to six scorpions stand among the loose stones within 5 tiles of the quarry (creatures-ai "The scorpion under the stone"). With exactly 1 player, offline, the island is the same.

#### Scenario: Solo, landing on the quarry
- **GIVEN** exactly one offline player whose run's rocky key draws the quarry
- **WHEN** they land on it
- **THEN** the map page names it "La cantera", their player says the quarry's line once, the quarry stands with its pit, and no gull colony roosts on the rock

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `rock_colony` chain (standard 1.0, the quarry 0.5)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the quarry comes on 25% to 42% of them and the standard on the rest

### Requirement: The chair on the family's porch
A POI whose data names a stay SHALL stand an empty chair beside it on every peer, on the first of its listed cells that is dry open ground with nothing on it. The storm key's family's house names one; the resort has no family and no chair. The chair SHALL offer nothing until the run holds every flag its data asks for: the hurricane has passed (`huracan_paso`) and a player of the run has slept a day in the family's bed (`cama_familia_dormida`). Then it SHALL offer any living, standing, free player on the island "Quedarse a vivir aquí (se acaba el viaje)", a 4 s hold, so nobody ends a run by a stray press. Solo: one player's hold ends the run.

#### Scenario: Solo, closed until the storm and the bed
- **GIVEN** one offline player at the chair while the hurricane is warned
- **WHEN** the hurricane passes and later they sleep a day in the bed
- **THEN** the chair offers nothing before the storm has passed, nothing between the two, and the stay after both

#### Scenario: Open ground on every key
- **GIVEN** the storm keys of run seeds 1 to 100
- **WHEN** each is laid
- **THEN** the chair stands beside the house on dry open ground a player can walk to from the landing

#### Scenario: Never forced
- **GIVEN** one offline player standing by the open chair
- **WHEN** they do not hold interact on it
- **THEN** the run goes on and every route off the key works as before
