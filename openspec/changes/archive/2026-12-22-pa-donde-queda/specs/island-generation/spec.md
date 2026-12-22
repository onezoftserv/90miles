## MODIFIED Requirements

### Requirement: The quarry
The rocky key (`rock_colony`) SHALL list the variant `cantera` (the quarry) with weight 0.5 against the standard's 1.0, about one rocky key in three. It is named "La cantera" ("The quarry"), and each player says so on landing (ui-shell "The way to the place"). Its signature POI is the old quarry with its flooded pit in the bird colony's place: no gulls roost on the rock and no eggs are laid. Four to six scorpions stand among the loose stones within 5 tiles of it. The same with exactly 1 player, offline.

#### Scenario: Solo, landing on the quarry
- **GIVEN** exactly one offline player whose run's rocky key draws the quarry
- **WHEN** they land on it
- **THEN** the map page names it "La cantera", their player says the quarry's line once, the quarry stands with its pit, and no gull colony roosts on the rock

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `rock_colony` chain (standard 1.0, the quarry 0.5)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the quarry comes on 25% to 42% of them and the standard on the rest
