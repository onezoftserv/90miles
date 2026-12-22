## MODIFIED Requirements

### Requirement: Land edges
A land layer's tile SHALL be picked from the state of its cell's four corners, a corner counting as land when all four cells that share it are land, so straight shores, outer and inner corners, diagonal touches and a lone land cell all join without gaps. On the sand and the dune, a cell on a one-cell stair SHALL instead take one of eight 45° slope pieces whose ends meet the corner tiles' crossing points, so the stair draws as one straight diagonal: a cell with land at one corner alone when both diagonal neighbours its line runs between are in the layer, and a cell with water at one corner alone beside such a step. Only bare ground slopes: sand with no upper layer on it and no tide pool, and dune on whole sand with no brush on it. Slopes are drawing only; the grid is unchanged. A land tile's water side is transparent over the sea, with no water or foam of its own. Each layer counts its own kinds and those of the layers on it as land: sand every land kind, dune both dune and scrub, brush scrub only.

#### Scenario: Inner corner
- **GIVEN** a land cell whose only water neighbour is to its north-west
- **WHEN** its tile is picked
- **THEN** it gets the inner-corner tile with water at its north-west corner

#### Scenario: Lone land cell
- **GIVEN** a land cell with water on all eight sides
- **WHEN** its tile is picked
- **THEN** it gets the islet tile, land inside the cell and water at all four corners

#### Scenario: Scrub inside a dune
- **GIVEN** a scrub cell whose eight neighbours are all dune
- **WHEN** its dune and brush tiles are picked
- **THEN** the dune layer gives it the full tile and the brush layer the islet tile

#### Scenario: No water in land tiles
- **GIVEN** every tile of the sand, dune and brush corner sets
- **WHEN** the art check reads their pixels
- **THEN** none holds an opaque colour of the sea or foam ramps

#### Scenario: Coast corners are rounded
- **GIVEN** the sand tiles of an outer corner (one land corner), an inner corner (one water corner) and a diagonal (two opposite water corners)
- **WHEN** their pixels are read
- **THEN** the outer corner's sand ends in a quarter arc round its land corner, and each water corner of the others is a rounded bite about 4 px deep, with no right-angle step inside the tile
- **AND** each tile's sand meets the cell's border where the straight edge tiles' sand meets it, so neighbouring tiles join without a jog

#### Scenario: A walkable cell's middle is drawn as land
- **GIVEN** the sandbar built for one offline player
- **WHEN** the sand tile of each of its shore cells is read
- **THEN** the pixel of the tile's centre four that lies toward the cell's land is drawn, so no walkable cell's middle shows the sea
- **AND** a stair step's slope piece is the one exception: its line passes just past the middle, within 2 px of it

#### Scenario: The beach has the same lip on every side
- **GIVEN** the sand tiles of the four straight edges and of the corners
- **WHEN** the sand pixels beside the sea are read
- **THEN** every side ends in the same 1 px lip colour, and no side ends in a darker ledge band

#### Scenario: A bush on a shore cell is drawn whole
- **GIVEN** a scrub cell on the sandbar's shore, built for one offline player
- **WHEN** its brush tile is drawn
- **THEN** the bush is whole, every one of its pixels on the sand under it, with no straight cut line and no dark rim on its water side
- **AND** where the small bush cannot fit on the sand, a smaller hand-drawn tuft stands there, whole

#### Scenario: A stair draws as a 45° line
- **GIVEN** a beach whose edge steps down one cell per row, inside the sea
- **WHEN** its sand tiles are picked
- **THEN** each step takes the slope piece of its land corner and the cell beside it the slope piece of its water corner, and the foam over each takes the matching slope row of the foam sheets

#### Scenario: A block corner stays square
- **GIVEN** a square block of beach
- **WHEN** its corner cells' tiles are picked
- **THEN** each keeps its corner tile, since its outer diagonal neighbours are sea

#### Scenario: A solo sandbar's stairs slope
- **GIVEN** the sandbar built for one offline player
- **WHEN** its view draws the sand and the foam
- **THEN** its stair cells draw slope pieces, each with its slope foam
