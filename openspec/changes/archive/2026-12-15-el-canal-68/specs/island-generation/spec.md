## ADDED Requirements

### Requirement: The buoy's lamp
On the buoy (the final approach's variant `boya`), the mast SHALL stand as a fitting whose lamp burns fuel, as the resort's generator does ("The resort's generator"), with these differences:
- a start with a dry lamp is offered only to a player holding a fuel jug in hand: holding interact 6 s pours the whole jug in (75 s of burning for each use it had left: a full jug burns a whole night) and lights it; a player without a jug in hand reads the mast's sign as before;
- once lit it burns until its fuel is gone and cannot be put out; while it burns the mast offers nothing but its sign, and when its fuel is gone everyone on the island reads so and it is dry again;
- at night it is a fixed light on the mast's cell (4.5 tiles), drawn as a flame at the mast's top;
- nothing cuts it (no apagón).

The first moment it burns at night, the host SHALL set the run flag `pescador_farol` (the fisherman, out in the Strait, sees it), and every player reads that a boat far off flashed its lights three times (coop-networking "A flag's line on every peer"). The mast's description says its lamp still has its wick. Nothing the buoy draws or lays changes: its island text gains the mast's standing line. Solo: the same with one player.

#### Scenario: Solo, the lamp at night
- **GIVEN** one offline player on the buoy at night holding a full fuel jug
- **WHEN** they hold interact at the mast for 6 s
- **THEN** the jug is gone, the lamp burns with 300 s of fuel, a fixed light stands on the mast, `pescador_farol` is set and the player reads the boat's line

#### Scenario: Lit by day
- **GIVEN** the lamp lit by day with 300 s of fuel
- **WHEN** 60 s pass, still by day
- **THEN** no light stands and the flag is not set; it is set the first step it burns at night

#### Scenario: No jug in hand, the sign
- **GIVEN** one offline player at the mast carrying a fuel jug in their bag but holding nothing
- **WHEN** they press interact
- **THEN** the mast's sign opens and the lamp stays dry

#### Scenario: Burnt out
- **GIVEN** the lamp burning with 10 s of fuel left
- **WHEN** 11 s pass
- **THEN** it is dry, its light is gone and everyone on the island reads that the lamp went out

### Requirement: The radio in the village
The coast cay's fishing village (`el-caserio`) SHALL lay the VHF handset in its middle house, under the roof with the house's other finds, on every visit to that island as drawn; it is laid once and never grows back. No other island holds one. Solo: the same with one player.

#### Scenario: The handset in the middle house
- **GIVEN** the coast cay drawn as the village
- **WHEN** the island is built
- **THEN** one VHF handset lies on a roofed cell of the middle house

## MODIFIED Requirements

### Requirement: The fishing village
The coast cay SHALL list the variant `caserio` with weight 0.5 against the standard's 1.0, so about one coast cay in three is the fishing village (`docs/ISLANDS.md` "Chain variants", coast cay Variant B). It is drawn whole: the coast cay's own coast, lagoon, dunes, landing, workbench, raft site, palms, aloe, rope cache, flotsam line, driftwood and dry grass, with the observation post gone from the rocky point and the village standing there instead. The village is three fishermen's houses down the point, each a 3×3 roof (the island's only shade, its shelter and its hiding places), each with a wall slogan that has a reply written under it and a grapefruit that comes back each dawn; between them they hold 2 bicycle tubes, 2 55-gallon drums, the signal mirror and, in the third house with the drums, a botija (la-botija: always, since a drawn island lays what it draws; `docs/ISLANDS.md` §2's fishermen's houses gave it 30%, and the village itself comes on about one coast cay in three), and in the middle house the VHF handset (el-canal-68). The rusted well among the houses is a drinking spot with the lagoon's brackish water. The dock on the bay holds a fuel jug. Behind the houses, on the point's east shore, lie the almendrón's parts (pliers, the propeller, 6 nails, 2 drums and 2 rope). Its routes are the raft (guaranteed), Ramón's cove (rolled at 0.4, as on the standard) and the almendrón (rolled at 0.6; offered, its car waits on the water beside its parts). The island is named "El caserío" ("The fishing village") with its own description, and each player says one line on landing. Tania, whose story is the post, does not stand on it. Counts are fixed, not scaled by party size, and exactly 1 player can build the raft from what it holds.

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
- **GIVEN** the shipped coast cay (standard 1.0, the village 0.5)
- **WHEN** the variant is drawn at island index 2 for run seeds 1 to 400
- **THEN** the village comes on 25% to 42% of them and the standard on the rest

#### Scenario: The almendrón rolls in the village
- **GIVEN** the village drawn for run seeds 1 to 200
- **WHEN** each island's routes are rolled
- **THEN** every one offers the raft, and the almendrón is offered on 45% to 75% of them
