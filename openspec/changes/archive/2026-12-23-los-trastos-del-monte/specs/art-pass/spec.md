## ADDED Requirements

### Requirement: The places of the wild at a person's size
Every place and thing found on an island that is not a building SHALL be drawn as big as it is beside a person of 16×28: the almendrón over three people long; the billboard as wide as four people lying down; the billboard, the antenna and the dead light nearly three people tall or more; the bus stop, the generator, the comité's porch, the wedding's arch, the radio's cave and the wells' frames tall enough to stand under or behind; the wells' curbs up to the waist; the pool, the quarry, the hideout and the rock pools wide enough to hold people. The bird colony SHALL stay as low as a person's chest, because somebody lives behind it. The pictures SHALL be own work painted by one script (`tools/art/monte.py`) that writes the same bytes on every run, in the master palette. What stands SHALL have its own closed dark outline; what lies in the ground (the pool, the quarry's pit, the rock pools, the turtle's nest) SHALL have none, and ends where the ground begins. No picture SHALL move the cells a place blocks, the point it is used from, its reach, its loot or its shade. Drawing only: the simulation reads none of it, and with exactly 1 player nothing differs.

#### Scenario: Beside a person
- **GIVEN** the tracked sheets of these places
- **WHEN** each is measured beside a person of 28 px
- **THEN** the car is over 84 px long, the billboard over 112 px wide, and nobody who stands at the bus stop is taller than its roof

#### Scenario: A solo player uses what they used
- **GIVEN** one offline player at the hotel's pool
- **WHEN** they stand where water was drawn before the picture changed
- **THEN** they can draw it, and no cell round the pool blocks that did not

#### Scenario: A hole in the ground
- **GIVEN** the tracked pictures of the pool, the pit, the rock pools and the turtle's nest
- **WHEN** the pixels on their edge are read
- **THEN** no closed dark line runs round any of them

#### Scenario: The script is the source
- **GIVEN** the tracked hand sources of these pictures
- **WHEN** the script paints them again
- **THEN** every file comes out byte for byte the same

### Requirement: A pit lies in the ground
A place that is looked down into (the hotel's pool, the quarry's pit) SHALL be drawn under every person, creature and thing, whichever side of it they stand on, by its own data (`PoiData.fitting_flat`), and nothing that grows SHALL be drawn on the cells its picture covers. A place that stands, like a well, SHALL go on being sorted by its foot. Drawing only.

#### Scenario: Round the pool, solo
- **GIVEN** one offline player who walks round the hotel's pool
- **WHEN** they stand north of it and then south of it
- **THEN** they are drawn whole over it both times

#### Scenario: No bush in the water
- **GIVEN** the hotel's pool standing in the bush
- **WHEN** the growth of the island is drawn
- **THEN** no tree, shrub or low plant stands on a cell the pool's picture covers

#### Scenario: Behind a well
- **GIVEN** a player one cell north of the lighthouse's well
- **WHEN** it is drawn
- **THEN** the well is drawn before them, as before

### Requirement: The almendrón shows its care
The almendrón SHALL have a picture for each step of its care: beached, a rusted wreck with no tyres; bailed, the same wreck with its drums tied to its sides; mended, painted, with a deck of planks over its back and a propeller. The car seen adrift SHALL draw the mended one, and the endings' pictures that one or one of its two worn pictures. On the crossing the same red car on the same drums is seen from behind, its bow north, its riders SHALL stand on the same deck as before, and the sea SHALL cut it at the row its sheet names (`water_row`). Every peer reads the step from the synced state, and a solo player sees the same.

#### Scenario: Three steps on the beach
- **GIVEN** the beached almendrón
- **WHEN** it is bailed and then mended
- **THEN** it is drawn with a different picture each time, and the last is the one that sails

#### Scenario: One player drives it out
- **GIVEN** one offline player on a crossing in the almendrón
- **WHEN** the crossing is drawn
- **THEN** the deck they walk on is the 64×32 it was, inside the car's picture, and the sea covers the car below its water row

### Requirement: What lies behind a big picture shows
A picture that turns see-through round whoever stands behind it SHALL do the same round a sign, a chest, a box of dominoes and a heavy find, and round what lies on its own row inside its width. The hole SHALL be cut on the pixel grid in two hard steps, with no fade: three tenths of the picture left inside, and a closed edge of one pixel in the outline's tone where the picture is, one edge for holes that meet. Round a find it SHALL be no bigger than the find's own picture and its edge. What is concealed SHALL open nothing. A lower picture that still hides the ground behind it (24 to 40 px tall) SHALL open round loose items and those same things only, never round a person, who shows over it. The beached car, the shrine and the other Ánimo places, the comité's porch, a well that stands, the wedding's arch and a sign 40 px tall or more SHALL turn see-through as the places do, each sorted with the people by its foot; the comité's light lies on the ground under them, and the promise's candle is drawn before the shrine. Each peer reads its own screen, nothing hidden from a peer opens a circle, and it changes nothing of play.

#### Scenario: The bus stop's sign, solo
- **GIVEN** one offline player and a sign one cell behind the bus stop
- **WHEN** the island is drawn
- **THEN** the bus stop is opened round the sign, by a hole as big as the sign's picture and one pixel more on each side

#### Scenario: Somebody behind the bird colony
- **GIVEN** a person and a loose egg behind the bird colony
- **WHEN** it is drawn
- **THEN** it is opened round the egg and not round the person

#### Scenario: Solo behind the shrine
- **GIVEN** one offline player at the Virgencita's shrine who has made their promise
- **WHEN** they walk round behind it
- **THEN** the shrine is drawn over them and opened round them, and the burning candle is seen before its stones

## MODIFIED Requirements

### Requirement: The resort's art
The hotel's shell (128×144, three bare concrete floors at a person's size, standing at the back of its roofed 3×3), the pool (100×70, green water and a beach ball inside a tiled deck, lying in the ground) and the generator shed (68×60, a rusted generator under a sheet-metal lean-to a person fits under) SHALL be own-work art in the master palette, rimmed by the structure builder, and the two cups get 16×16 icons. Their sources sit in the art fixes folder with licence blocks in both licence files. Drawing only: the simulation reads none of it. Solo: the same.

#### Scenario: The resort stands drawn
- **GIVEN** island 5 of `storm_family` drawing the hotel, for a 1-player run
- **WHEN** it is drawn
- **THEN** the hotel's shell is drawn at the back of its roofed cells and the pool and the generator shed at their cells, each in master palette colours

### Requirement: The village's art
The fishing village's standing pieces SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the fishermen's house (80×84: a plank house with a patched zinc roof, an open dark doorway and a net hung on its side, in three coats by "No two houses alike", the middle one faded sea green, drawn standing at the back of its roofed 3×3 like the family's house, one over each of the village's three roofs; the island's shelter art for the coast cay's `caserio`, whose roofs take the hut shade) and the rusted well (48×60: a stone curb up to a person's waist under a rust-red frame that goes over their head, a broken crank and murky water, an upright decor). The dock on the bay has a picture of its own ("The village's dock"). The grapefruit, the grapefruit steak and the bicycle tube get their own icons (16×16). Their sources are own files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The village stands drawn
- **GIVEN** island 2 drawing the village, for a 1-player run
- **WHEN** it is drawn
- **THEN** a fishermen's house is drawn at the back of each of its three roofs, the rusted well and the dock at their cells, and no watch post, each in master palette colours

#### Scenario: The bunker keeps its post
- **GIVEN** island 2 drawing the standard coast cay
- **WHEN** it is drawn
- **THEN** the watch post is drawn over its block and no fishermen's house stands

### Requirement: Nobody is lost behind a tree
A piece higher than its cell, a palm (its coconuts and nest with it) and a creature that is a tree SHALL be sorted by its foot with the players, and SHALL be drawn nearly clear in a circle around the feet of every player, creature, person, companion, loose item and structure that stands behind it, on this peer's own screen. The circle SHALL be cut on the pixel grid in the two hard steps of "What lies behind a big picture shows": what is left of the piece inside, and a closed edge of one pixel in the outline's tone. A gull drawn up in a palm SHALL open with that palm's crown, so it is never seen standing on air. A creature this peer is not shown SHALL open no circle, nor SHALL a gull up in its palm, whose position is the trunk's foot. A solo player always sees their own body.

#### Scenario: A solo player behind a tree
- **GIVEN** one offline player one cell north of a mangrove
- **WHEN** the island is drawn
- **THEN** the player's feet are among the points the wood is opened for

#### Scenario: A solo player behind a palm
- **GIVEN** one offline player a cell north of a nest palm on the sandbar, a gull in its nest
- **WHEN** the island is drawn
- **THEN** the palm, its coconuts, its nest and the gull in it open round the player's feet, and the gull opens nothing

#### Scenario: The gull leaves
- **GIVEN** the same player and the same palm
- **WHEN** the gull flies down
- **THEN** it is solid again as soon as it is out of the crown

#### Scenario: A hidden thing stays hidden
- **GIVEN** a creature whose look is not shown to this peer, behind a tree
- **WHEN** the island is drawn
- **THEN** no circle opens there
