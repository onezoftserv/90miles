## MODIFIED Requirements

### Requirement: The solar still
The solar still (`destilador.tres`) SHALL be a ground recipe: 1 plastic jug and 1 nailon, 3 s, offered while either is in hand, on the packed kit's ground (beach, dune, rock, scrub or shingle), with no bench. It counts sun only while the sun is up (the dawn, day and dusk phases), with no rain falling, under no norte's grey sky (`weather-daynight` "The norte's grey sky") and on a cell with no shade; night, rain, the grey sky and shade pause it and keep what it counted. A press takes the cups that fit. Its cups SHALL reach every client.

#### Scenario: Solo sets up a still on a reef and drinks from it
- **GIVEN** one offline player on a reef with no workbench, carrying a plastic jug in hand and a nailon, at the start of the day phase
- **WHEN** they hold interact 3 s on open beach and 150 s of clear day pass
- **THEN** a still stands on their cell, the jug and the nailon are gone, it holds 1 still cup, and a press puts the cup in their bag

#### Scenario: Night, rain and shade do not distil
- **GIVEN** a still that has counted 100 s of sun
- **WHEN** 300 s of night pass, then 120 s of squall in the day phase
- **THEN** it holds no cup, and 50 s of clear day after that give it 1

#### Scenario: Two at most
- **GIVEN** a still nobody empties
- **WHEN** 600 s of clear day pass
- **THEN** it holds 2 still cups

#### Scenario: A still in the shade
- **GIVEN** a still standing on a shaded cell (a reef's cave)
- **WHEN** 300 s of clear day pass
- **THEN** it holds no cup

#### Scenario: Under the norte's grey sky
- **GIVEN** one offline player's still on a reef whose norte level has reached the cloud level (2)
- **WHEN** 300 s of clear day pass
- **THEN** it holds no cup and shows no drops

### Requirement: Drying rack
The drying rack (`tendedero.tres`) SHALL be a ground recipe: 2 driftwood, 6 s, offered while raw fish, lobster or crab is in the player's hand, on any land, with no bench. A player with an item that dries (`dries_into`) in hand SHALL hang that stack on it by interacting, up to the tuning's 4 units of one item. While it is day, no wet weather (the squall) falls and no norte's grey sky (`weather-daynight` "The norte's grey sky") covers it, the hung food dries for the item's `dry_time_s`; adding more restarts that time. Night, rain and the grey sky SHALL NOT dry it. What hangs keeps spoiling until it is dry, and food that rots first never dries. A player with nothing to hang takes what hangs: the dried item once dry, else the food as it is. The rack's item, count and dried state SHALL reach every client. Solo: one offline player builds, hangs and collects alone.

#### Scenario: Solo dries the catch on a reef
- **GIVEN** one offline player on a reef with no workbench, carrying 2 driftwood and 2 raw fish in hand
- **WHEN** they hold interact 6 s, hang the fish, and 180 s of clear day pass
- **THEN** the rack holds 2 dried fish, and taking them gives 2 salted catch

#### Scenario: Night and rain do not dry
- **GIVEN** a rack with 2 raw fish hung
- **WHEN** 180 s of night pass, then 180 s of day under a squall
- **THEN** the fish is not dry

#### Scenario: The grey sky does not dry
- **GIVEN** a rack with 2 raw fish hung on a reef at the norte's cloud level
- **WHEN** 180 s of clear day pass
- **THEN** the fish is not dry
