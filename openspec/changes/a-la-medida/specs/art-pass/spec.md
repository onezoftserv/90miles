## ADDED Requirements

### Requirement: Buildings at people's size
Every building SHALL be drawn beside a grown person of 28 px and as tall as it is: a house at least two and a half people high with a doorway a grown person walks through, the lighthouse at least six, the hotel several open floors, each at a person's height. A building SHALL stand on the back edge of its roofed cells, centred on them, its foot on that edge; how tall or wide its picture is never changes a cell, a roof or a wall. A coat or a state of one building (painted blue, shut up, its wall down, its lamp dark) SHALL keep that building's size and foot. Buildings are painted by a tool from the master palette, from no outside pack. A solo player sees the same buildings.

#### Scenario: A door beside a solo player
- **GIVEN** a solo player standing on the porch of the family's house
- **WHEN** the house is drawn
- **THEN** its door is taller than they are and its roof far above their head

#### Scenario: Lit or dark, one tower
- **GIVEN** the lighthouse with its keeper and the one with nobody
- **WHEN** their towers are read
- **THEN** both pictures are one size and stand on one foot

### Requirement: Nobody is lost behind a building
A picture of a building or of standing scenery taller than 40 px SHALL turn see-through, down to about a third, in a soft round hole at each player, creature, person and pick-up that stands behind it and that this peer may see, and SHALL be whole everywhere else and whenever nobody is behind it. A creature or a thing the rules hide stays hidden: the picture opens for nothing this peer is not shown. A lower picture never does. It is drawing only.

#### Scenario: A solo player behind the hut
- **GIVEN** a solo player on the sandbar one and a half tiles behind the hut
- **WHEN** the hut is drawn
- **THEN** its wall is see-through round them, and whole again when they walk out to its front

#### Scenario: A bench hides nobody
- **GIVEN** a workbench
- **WHEN** a player stands behind it
- **THEN** it is drawn whole

### Requirement: A porch under every roof
The roofed three by three cells before a house SHALL be drawn with a floor of their own over the ground and under every shadow and actor: planks at the family's and the fishermen's, worn chequered tiles at the lighthouse keeper's, cracked cement at the hotel's. The floor is drawing only.

#### Scenario: Caridad's porch
- **GIVEN** the lighthouse key built for one offline player
- **WHEN** the keeper's house is drawn
- **THEN** worn tiles lie on its nine roofed cells, under whoever stands there

## MODIFIED Requirements

### Requirement: Lean-to over the hut
The sandbar's hut SHALL be drawn as a hut of driftwood posts under a palm-frond roof, standing on the hut's back edge, its roof rising over the rows north of it, so everything on the hut's cells, its pick-ups and whoever stands there, draws in front of it and only what is north of the hut goes behind it ("Nobody is lost behind a building"). The hut reads as a frond shelter: a ragged eave whose frond tips hang below it, a closed roof with nothing showing through, and one shadow along its foot. The hut's shade is darkest at its north edge, under the roof, and fades south, and every shaded cell keeps its shade. Which layouts get a shelter, and which shelter, is art data: the sandbar and the hidden cay get the lean-to, and the coast cay's watch post gets a ruined garita ("A garita over the watch post"). A solo player in the hut stays visible.

#### Scenario: Standing in the hut
- **GIVEN** a solo player standing on the hut's back row beside its tarp and driftwood
- **WHEN** the hut is drawn
- **THEN** the player, the tarp and both driftwood are drawn in front of the lean-to, on the shade decal

#### Scenario: Behind the roof
- **GIVEN** a solo player one tile north of the hut
- **WHEN** the hut is drawn
- **THEN** the lean-to is drawn over them, see-through round them

#### Scenario: The shade is darkest under the roof
- **GIVEN** the sandbar built for one offline player
- **WHEN** the shade decals of the hut's shaded cells are read
- **THEN** all 12 shaded cells have a shade decal, and on each the shade's alpha is highest on its north rows and falls toward the south

#### Scenario: A closed roof
- **GIVEN** the lean-to's frame
- **WHEN** its pixels are read
- **THEN** the frame is 80×72, no transparent pixel lies inside the roof's outline, and the eave's lowest row is not one straight run across the frame

### Requirement: A garita over the watch post
The coast cay's watch post SHALL be drawn as an open-front, ruined concrete garita standing on the post's back edge over its shaded cells, with a faded slogan band and no legible letters. Everything on the post's cells draws in front of it, and only what is north of the post goes behind it ("Nobody is lost behind a building"). It is drawing only: no cell becomes solid. A solo player at the post stays visible.

#### Scenario: A solo player inside the garita
- **GIVEN** the coast cay built for one offline player, standing on the post's back row beside its nails, its mirror and the radio
- **WHEN** the post is drawn
- **THEN** the garita is drawn behind the player, the pick-ups and the signs, and every post cell is as walkable as with no art

#### Scenario: The garita's look
- **GIVEN** the garita's frame, 96×80
- **WHEN** its pixels are read
- **THEN** it has concrete walls a sentry stands behind, a rusted tin roof with a sagging edge, a dark window hole and a red slogan band

#### Scenario: Behind the garita's roof
- **GIVEN** the coast cay built for one offline player, standing one tile north of the post
- **WHEN** the post is drawn
- **THEN** the garita is drawn over them, see-through round them

### Requirement: Storm key art
The storm key's standing POIs SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the family's house (80×84: a house of wreck planks and sheet metal with a porch, standing at the back of its roofed 3×3), the casuarina grove (three tall, wispy casuarinas leaning west) and the wreck field (broken planks, a hull rib, a buoy and rope on the sand). Their sources are own files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The house stands over its room
- **GIVEN** island 5 of `storm_family` for a 1-player run
- **WHEN** it is drawn
- **THEN** the family's house is drawn at the back of its roofed cells with its porch floor on them, the grove and the wreck field at their cells, each in master palette colours

### Requirement: The resort's art
The hotel's shell (128×144, three bare concrete floors at a person's size, standing at the back of its roofed 3×3), the pool (green water in a cracked tiled rim) and the generator shed (a rusted generator under a sheet-metal lean-to) SHALL be own-work art in the master palette, rimmed by the structure builder, and the two cups get 16×16 icons. Their sources sit in the art fixes folder with licence blocks in both licence files. Drawing only: the simulation reads none of it. Solo: the same.

#### Scenario: The resort stands drawn
- **GIVEN** island 5 of `storm_family` drawing the hotel, for a 1-player run
- **WHEN** it is drawn
- **THEN** the hotel's shell is drawn at the back of its roofed cells and the pool and the generator shed at their cells, each in master palette colours

### Requirement: The village's art
The fishing village's standing pieces SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the fishermen's house (80×84: a plank house with a patched zinc roof, an open dark doorway and a net hung on its side, in three coats by "No two houses alike", the middle one faded sea green, drawn standing at the back of its roofed 3×3 like the family's house, one over each of the village's three roofs; the island's shelter art for the coast cay's `caserio`, whose roofs take the hut shade) and the rusted well (24×24: the lighthouse well's stone ring with a rust-red frame, a broken crank and murky water, an upright decor). The dock on the bay has a picture of its own ("The village's dock"). The grapefruit, the grapefruit steak and the bicycle tube get their own icons (16×16). Their sources are own files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The village stands drawn
- **GIVEN** island 2 drawing the village, for a 1-player run
- **WHEN** it is drawn
- **THEN** a fishermen's house is drawn at the back of each of its three roofs, the rusted well and the dock at their cells, and no watch post, each in master palette colours

#### Scenario: The bunker keeps its post
- **GIVEN** island 2 drawing the standard coast cay
- **WHEN** it is drawn
- **THEN** the watch post is drawn over its block and no fishermen's house stands

### Requirement: The living-room raft's house
The village house that holds the living-room raft SHALL be drawn with the raft's padded end jammed in its door and its tubes in the window while the piece is open, with its front wall down and the empty room showing after the wall, and as drawn after the other two choices, on every peer from the piece's state, by changing the house's own picture only. Both pictures are the fisherman's house in its size, its palette and its outline, and pass the art check. Solo: the same.

#### Scenario: The house follows the piece
- **GIVEN** the village with the living-room raft open
- **WHEN** the island loads, then the wall is knocked down
- **THEN** the middle house shows the raft in its door, then its wall down

#### Scenario: The pictures pass the art check
- **GIVEN** `casa_pescador_balsa.png` and `casa_pescador_tumbada.png`
- **WHEN** `tools/art/check.py` runs
- **THEN** it reports no problem for either
