## ADDED Requirements

### Requirement: The hotel
The coast cay SHALL list the variant `veintiseis_palmas` with weight 0.6 against the standard's 1.0 and the village's 0.8, so one coast cay in four is the all-inclusive hotel. It is drawn whole, as `map.md` of this change has it: the coast cay's own coast, landing cells and raft place; in the place of the lagoon a pool with a paved rim (shallows, closed off from the sea); a main building whose porch is the lobby; four bungalows, a ranchón, a tool shed, thatched umbrellas and a clothesline; a paved walk that goes from the pedal boats to a guard's booth on the point; and south of it a causeway with a stop of Ruta 90 at its end. The bench stands at the shed's door and the raft's place is the seventh in the row of pedal boats.

It holds what the standard holds, no more and no less, each thing as a hotel has it ("A pick-up's look"): 8 driftwood (the poles of the beach umbrellas), 2 inner tubes (air mattresses by the pool), 4 rope (a curtain cord on each bungalow), 4 nails in the shed, 1 mirror, 2 plastic jugs (detergent, by the clothesline), 1 lighter, 4 aloe and 2 dry grass (swept leaves), none of which ever comes back by itself, because the beach is raked (what "The sea brings what the next raft needs" lays for whoever stays behind still comes, with its look); 10 coconuts on 5 palms; and 3 grapefruit at the ranchón, which come back each dawn. Six of those rows are the hotel's own, group `hotel`: the wood, the tubes, the rope, the nails, the mirror and the jugs ("What goes back to the hotel"). Parties get the extras every island gives, with the same looks. Its one drinking place is a tap behind the main building: good water, 10 thirst and 2 s a drink as at the lagoon, with nothing taken back afterwards, drunk there and not carried off. Its routes are the raft (guaranteed) and Ramón's cove (rolled at 0.4, as on the standard). It is dressed from the run's number as the coast cay is, with the three small places `colonia`, `diente_de_perro` and `monte`, never on the paving, and none within 5 tiles of a roof, a sign, a pick-up or anything else of the hotel's that stands. It has no tide cave: its roofs stand on paving, not on rock.

It is named "El hotel todo incluido" ("The all-inclusive hotel") with its own description, and each player says one line on landing (`lines.md`). Tania, whose story is the post, does not stand on it. El Chino, Ramón, the other balseros, those with the engine and the man in yellow stand where their own rules put them. With exactly 1 player, offline, the same island is drawn, and one player can build the raft from what it holds.

#### Scenario: Solo, landing at the hotel
- **GIVEN** exactly one offline player whose run's coast cay draws the hotel
- **WHEN** they land on it
- **THEN** the map page names it "El hotel todo incluido", their player says one of the hotel's landing lines, once, the raft lies seventh in the row of pedal boats, and Tania is not on the island

#### Scenario: The hotel loads
- **GIVEN** the hotel's layout
- **WHEN** the island is built
- **THEN** no problem is reported and no walkable cell is out of reach of the landing; it has 5 palms with 10 coconuts, the pick-ups listed above, 7 signs, one drinking place at (23,15), the bench at (16,39), the raft's place at (19,45) with the raft on rows 45 to 47, the arrow post at (18,40), and a roof on four bungalows

#### Scenario: Solo, a raft from nothing
- **GIVEN** exactly one offline player who reached the hotel without a raft
- **WHEN** they gather what lies there
- **THEN** 6 driftwood, 2 inner tubes and 3 rope can be put into a raft at number 7's place, with 2 driftwood and 1 rope left over

#### Scenario: Solo, the tap
- **GIVEN** one offline player at the tap at thirst 50 with thirst drain stopped
- **WHEN** they hold interact there for 2 s
- **THEN** their thirst is 60, and still 60 thirty seconds later

#### Scenario: Solo, raked every day
- **GIVEN** one offline player who took a pole, an air mattress and a grapefruit
- **WHEN** a squall ends and then a dawn comes
- **THEN** the grapefruit is back, and the pole and the mattress are not

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped coast cay (standard 1.0, the village 0.8, the hotel 0.6)
- **WHEN** the variant is drawn at island index 2 for run seeds 1 to 4,000
- **THEN** the hotel comes on 23% to 27% of them, the village on 31% to 36%, and run seed 0 is the standard

#### Scenario: Dressing keeps off the hotel
- **GIVEN** the hotel dressed for run seeds 1 to 200
- **WHEN** each is compared with the hotel as drawn
- **THEN** every one has an island hash and three small places, no cell of the paved walk, a roof, a sign or a pick-up is another, and nothing was laid within 5 tiles of a roof, a sign, a pick-up or a place by name

### Requirement: Paved ground
`PAVED` SHALL be a terrain kind appended to the terrain list, so every saved terrain number stays the same. It is dry, walkable land and not water: a body walks on it and never swims there, a person, a point of interest or a set piece may stand on it, and a fire may be lit on it. Nothing grows on it, nothing is dug there and nothing is dressed over it, the tide does not start from it, and a roof over it is no sea cave. The arrow post of a fork ahead never stands on it, nor on the raft's bed beside it; a drawn island may name the post's cell among its own (`flecha` in `poi_cells`), and then it stands there. It has its own tiles and the step sound of a hard floor. In an island's text it has a glyph of its own. With exactly 1 player nothing differs.

#### Scenario: Solo, down the causeway
- **GIVEN** exactly one offline player on the hotel's paved walk
- **WHEN** they walk from the pedal boats to the stop
- **THEN** they walk all the way, never swim, and their meters run as on any dry land

#### Scenario: Solo, the shovel
- **GIVEN** one offline player with a shovel on paved ground
- **WHEN** they look for a place to dig
- **THEN** none is offered

### Requirement: What a face leaves out
A variant drawn whole SHALL be able to name the creatures (`absent_creature_ids`) and the set pieces (`absent_set_piece_ids`) that never come to its island, whatever their own rules say, as it can name people. No peer places them, whichever keeper stands them, nothing calls them there (an informer included), and every other island is dealt as before: a creature or a piece left out takes no draw from anybody else's dice. What tells beforehand what a run number brings ("What a run number brings") leaves them out as well. The content check SHALL refuse an id that is no creature or no set piece. The hotel leaves out the patrol boat, the jet-ski and the manchineel, and the others' fire, the patrol's dinghy, the patrol that stops and the dominoes night: whoever is thrown out of a hotel is not arrested, and nobody lights a fire on its beach to call one. With exactly 1 player, offline, the same.

#### Scenario: Solo, no patrol
- **GIVEN** one offline player at the hotel for a whole day and night
- **WHEN** the island's creatures are listed
- **THEN** there is no patrol boat, no squad and no jet-ski, and a launch by day is seen by nobody

#### Scenario: Solo, the coast cay keeps them
- **GIVEN** run seeds 1 to 200 whose coast cay is the standard or the village
- **WHEN** their creatures and set pieces are placed with the hotel listed and without it
- **THEN** they are the same

### Requirement: A pick-up's look
A pick-up's row on a drawn island SHALL be able to name a `look`: the picture it is drawn with, and the name its prompt gives it with the item's own in brackets (`lines.md`), while it lies where the island laid it. The look goes with the thing's spawn, so every peer and every joiner sees the same. In the bag, in a recipe, dropped again or in anybody's hand it is the plain item, with its own picture and name. A row with no look, or a look the art does not have, is drawn as its item, and a look with no name in `lines.md` keeps the item's. A tall picture in front of it opens round what is drawn of the look and no more. A pick-up that has a look and is taken in part keeps it. With exactly 1 player the same.

#### Scenario: Solo, an umbrella pole
- **GIVEN** one offline player beside a beach umbrella
- **WHEN** they take its pole
- **THEN** the prompt said "Palo de sombrilla (madera)", the umbrella is gone from its cell, and their bag has 1 driftwood

#### Scenario: Dropped again
- **GIVEN** the same player
- **WHEN** they drop it
- **THEN** a piece of driftwood lies there, and no umbrella

#### Scenario: Back at the beach
- **GIVEN** a host and a client at the hotel who took three of the ten poles a party of two gets, and the client's connection drops
- **WHEN** the client comes back
- **THEN** both show the same umbrellas on the same cells, and nobody sees plain driftwood on any of them

#### Scenario: Somebody new
- **GIVEN** one player alone at the hotel, with every pole on its cell
- **WHEN** a second one joins
- **THEN** the wood a bigger party gets is umbrellas too, on both screens

## MODIFIED Requirements

### Requirement: What a chain variant changes
A chain variant SHALL change only what it lists: the island's name and description, the NPCs who do not stand on it, the creatures and set pieces that do not come to it ("What a face leaves out"), the standing fittings that start broken, and a line each player says on landing; and what other data names it for: a point of interest's generator that stands only on it, found pages laid only on it, and people whose rule names it ("A person of one face" of `npcs-dialogue`). Everything else the chain gives (its POIs, routes, creatures, weather, boss and pick-ups) is the same as on the standard island. With exactly 1 player the same holds.

#### Scenario: The dark lighthouse keeps the chain's places
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island is built
- **THEN** the keeper's house, the tower, the well, the dock and the old garden stand, the house's rope lies within 3 tiles of it, the island offers its chain's routes, and the map page names the island "El faro a oscuras"

### Requirement: The fishing village
The coast cay SHALL list the variant `caserio` with weight 0.8 against the standard's 1.0 and the hotel's 0.6 ("The hotel"), so about one coast cay in three is the fishing village (`docs/ISLANDS.md` "Chain variants", coast cay Variant B). It is drawn whole: the coast cay's own coast, lagoon, dunes, landing, workbench, raft site, palms, aloe, rope cache, flotsam line, driftwood and dry grass, with the observation post gone from the rocky point and the village standing there instead. The village is three fishermen's houses down the point, each a 3×3 roof (the island's only shade, its shelter and its hiding places), each with a wall slogan that has a reply written under it and a grapefruit that comes back each dawn; between them they hold 2 bicycle tubes, 2 55-gallon drums, the signal mirror and, in the third house with the drums, a botija (la-botija: always, since a drawn island lays what it draws; `docs/ISLANDS.md` §2's fishermen's houses gave it 30%, and the village itself comes on about one coast cay in three), and in the middle house the VHF handset (el-canal-68). The rusted well among the houses is a drinking spot with the lagoon's brackish water. The dock on the bay holds a fuel jug. Behind the houses, on the point's east shore, lie the almendrón's parts (pliers, the propeller, 6 nails, 2 drums and 2 rope). Its routes are the raft (guaranteed), Ramón's cove (rolled at 0.4, as on the standard) and the almendrón (rolled at 0.6; offered, its car waits on the water beside its parts). The island is named "El caserío" ("The fishing village") with its own description, and each player says one line on landing. Tania, whose story is the post, does not stand on it. Counts are fixed, not scaled by party size, and exactly 1 player can build the raft from what it holds.

#### Scenario: Solo, landing in the village
- **GIVEN** exactly one offline player whose run's coast cay draws the village
- **WHEN** they land on it
- **THEN** the map page names it "El caserío", their player says the village's line once, three houses stand on the rocky point, no observation post stands, and Tania is not on the island

#### Scenario: The village loads
- **GIVEN** the village's layout
- **WHEN** the island is built
- **THEN** it has 5 palms holding 10 coconuts, its pick-ups are 3 grapefruit, 2 bicycle tubes, 2 drums, 1 mirror, 1 botija and 1 VHF handset in the houses, 1 fuel jug on the dock, the pliers, the propeller, 6 nails, 2 drums and 2 rope behind the houses, 4 aloe, 4 rope and 1 lighter in the cache, 2 inner tubes and 2 plastic jugs on the flotsam line, 8 driftwood and 2 dry grass by the workbench; it has 4 signs (three slogans in the houses and the crossed sticks), two drinking spots (the lagoon and the well), one raft build site, and the houses' cells are its only shaded cells

#### Scenario: Solo, drinking at the well
- **GIVEN** one offline player at the village's well at thirst 50 with thirst drain stopped
- **WHEN** they hold interact there for 2 s
- **THEN** their thirst is 60 at once and 55 thirty seconds later, as at the lagoon

#### Scenario: Solo, the grapefruit comes back
- **GIVEN** one offline player who took the grapefruit from a house in the village
- **WHEN** the next dawn comes
- **THEN** a grapefruit lies in that house again

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped coast cay (standard 1.0, the village 0.8, the hotel 0.6)
- **WHEN** the variant is drawn at island index 2 for run seeds 1 to 400
- **THEN** the village comes on 25% to 42% of them, and the standard or the hotel on the rest

#### Scenario: The almendrón rolls in the village
- **GIVEN** the village drawn for run seeds 1 to 200
- **WHEN** each island's routes are rolled
- **THEN** every one offers the raft, and the almendrón is offered on 45% to 75% of them
