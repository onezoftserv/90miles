## MODIFIED Requirements

### Requirement: The hotel
The coast cay SHALL list the variant `veintiseis_palmas` with weight 0.6 against the standard's 1.0 and the village's 0.8, so one coast cay in four is the all-inclusive hotel. It is drawn whole, as `map.md` of the change `veintiseis-palmas` has it: the coast cay's own coast, landing cells and raft place; in the place of the lagoon a pool with a paved rim (shallows, closed off from the sea); a main building whose porch is the lobby; four bungalows, a ranchón, a tool shed, thatched umbrellas, a lifeguard's chair on the beach at (10,32) and a clothesline; a paved walk that goes from the pedal boats to a guard's booth on the point; and south of it a causeway with a stop of Ruta 90 at its end. The bench stands at the shed's door and the raft's place is the seventh in the row of pedal boats.

It holds what the standard holds, and seven towels over it ("The hotel's towel" of `crafting-inventory`), each thing as a hotel has it ("A pick-up's look"): 8 driftwood (the poles of the beach umbrellas), 2 inner tubes (air mattresses by the pool), 4 rope (a curtain cord on each bungalow), 4 nails in the shed, 1 mirror, 2 plastic jugs (detergent, by the clothesline), 1 lighter, 4 aloe and 2 dry grass (swept leaves), none of which ever comes back by itself, because the beach is raked (what "The sea brings what the next raft needs" lays for whoever stays behind still comes, with its look); 10 coconuts on 5 palms; and 3 grapefruit at the ranchón, which come back each dawn. Seven of those rows are the hotel's own, group `hotel`: the wood, the tubes, the rope, the nails, the mirror, the jugs and the towels, one on each lounge chair but the one at (13,30) ("What goes back to the hotel"). Parties get the extras every island gives, with the same looks. Its one drinking place is a tap behind the main building: good water, 10 thirst and 2 s a drink as at the lagoon, with nothing taken back afterwards, drunk there and not carried off. Its routes are the raft (guaranteed) and Ramón's cove (rolled at 0.4, as on the standard). It is dressed from the run's number as the coast cay is, with the three small places `colonia`, `diente_de_perro` and `monte`, never on the paving, and none within 5 tiles of a roof, a sign, a pick-up or anything else of the hotel's that stands. It has no tide cave: its roofs stand on paving, not on rock.

Its buffet is under the ranchón, with the counter at (27,17) and a table at (25,17). It is named "El hotel todo incluido" ("The all-inclusive hotel") with its own description, and each player says one line on landing (`lines.md`). Tania, whose story is the post, does not stand on it. El Chino, Ramón, the other balseros, those with the engine and the man in yellow stand where their own rules put them. With exactly 1 player, offline, the same island is drawn, and one player can build the raft from what it holds.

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
