# Spec Delta

## ADDED Requirements

### Requirement: A chain variant's generation overrides
A chain variant MAY set fields of the generator's copy of its chain by name (`generation_overrides`), after its own signature POI, POIs and routes are applied. Any field may be set: its layout rule (so another painter draws the island), its size, its land, its landing and its walk bands. The island keeps the chain's id, family, routes table (with the variant's rows), run fields and everything the variant does not list. A key that names no field of `ChainData`, or a value whose type differs from the field's, SHALL be reported by the content check. A standard island, and a variant with no overrides, are generated exactly as before: same text, same island hash. With exactly 1 player, offline, the same island is generated.

#### Scenario: An override reaches the generator
- **GIVEN** a chain variant whose overrides set `layout_rule` to `BUOY` and `land_cells` to (29, 45)
- **WHEN** the generator's copy of the chain is made for an island that drew it
- **THEN** the copy's layout rule is `BUOY`, its land cells are (29, 45), and its id is the chain's

#### Scenario: A wrong override is reported
- **GIVEN** a chain variant whose overrides name a key `land_cels`, or give `land_cells` a float
- **WHEN** the content is checked
- **THEN** each is reported as a problem of the chain

#### Scenario: A standard final bar is unchanged
- **GIVEN** run seeds whose island 6 draws the standard final bar
- **WHEN** their islands are generated
- **THEN** each has no `variant` line and the same text and island hash as before a variant could set overrides

### Requirement: The landing terrain
A chain SHALL name the terrain its party lands on and its raft site stands on (`landing_terrain`, beach unless a chain says otherwise). The generator places the landing on cells of that terrain beside shallows on the lee coast, and the raft site on a cell of it in the raft's walk band (beside the shallows when the chain says so, `raft_site_beside_water`). The island's text gives the landing and raft site that terrain. The validator checks the landing against it. Every shipped chain keeps beach and its raft site's rule, so its islands are generated exactly as before.

#### Scenario: Every shipped chain still lands on beach
- **GIVEN** every shipped chain
- **WHEN** its `landing_terrain` is read
- **THEN** it is beach, and the islands of run seeds 1 to 40 keep their text and island hash

### Requirement: The steel deck
`STEEL_DECK` SHALL be a terrain kind appended to the terrain list, so every saved terrain number stays the same. It is dry, walkable land and not water: a body walks on it and never swims there, a POI may stand on it, an NPC may stand on it, and a fire may be lit on it. Nothing grows on it and nothing is dug there. In an island's text it has a glyph of its own.

#### Scenario: Solo, walking the deck
- **GIVEN** exactly one offline player on a cell of steel deck
- **WHEN** they walk across the deck
- **THEN** they walk, never swim, and their meters run as on any dry land

### Requirement: The buoy painter
The layout rule `BUOY` SHALL be painted by a painter of its own: a disc of steel deck whose cell count lies in the chain's `land_cells`, centred within 3 tiles of the grid's middle, a skirt of shallows `shallows_width_tiles` wide round it, and deep water everywhere else. The coast facing the chain's lee is where the party lands. It uses integer maths only, from the island's own dice, so every peer paints the same buoy.

#### Scenario: A buoy is a disc in deep water
- **GIVEN** the buoy's overrides and run seeds 1 to 200
- **WHEN** the BUOY painter paints island 6
- **THEN** each island has between 29 and 45 deck cells in one body, every other cell within 1 tile of the deck is shallows, and every cell farther out is deep water

### Requirement: The buoy
The final approach (`final_sandbar`) SHALL list the variant `boya` with weight 0.5 against the standard's 1.0, so about one final island in three is the buoy (`docs/ISLANDS.md` "Chain variants", final approach Variant B). The island is named "La boya" ("The buoy") with its own description, and each player says one line on landing. It is painted by the BUOY painter: a deck of 29 to 45 cells in open water, with the landing on the deck's lee edge and the raft site on the deck's rim, a few steps from the landing, so the raft's work point is never the mast's cell. Its signature POI is the buoy's mast in the middle of the deck (at least 3 tiles from the water): a sign that shows the fisherman's VHF channel painted on it. Its own POI is the buoy's wrack: 6 driftwood caught on the deck, never refilled. No piling stands there. Its routes (the raft, the tarp sail and the Gulf Stream), its kit for a party with no raft, its time limit and its last tide are the chain's. It is the same at any index. Exactly 1 player can still leave it on the raft they brought, or on the kit's raft finished with the wrack's sticks.

#### Scenario: Solo, landing on the buoy
- **GIVEN** exactly one offline player whose run's final island draws the buoy
- **WHEN** they land on it
- **THEN** the map page names it "La boya", their player says the buoy's line once, they stand on the deck, the mast stands in the middle of the deck and reads the painted channel, and six driftwood lie on the deck

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `final_sandbar` chain (standard 1.0, the buoy 0.5)
- **WHEN** the variant is drawn at the final island's index for run seeds 1 to 400
- **THEN** the buoy comes on 25% to 42% of them and the standard on the rest

#### Scenario: The buoy generates without the fallback
- **GIVEN** the shipped `final_sandbar` chain with the buoy pinned
- **WHEN** the final island is generated for run seeds 1 to 200
- **THEN** none uses the chain's fallback island, every one has the mast and the wrack inside their walk bands, no piling, and the raft, the tarp sail and the Gulf Stream as its routes

#### Scenario: Ramón waits on the deck
- **GIVEN** a run in which Ramón waits on the journey's last island and the final island draws the buoy
- **WHEN** the island is built
- **THEN** Ramón stands on a cell of the deck
