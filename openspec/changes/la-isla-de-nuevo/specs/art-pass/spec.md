## ADDED Requirements

### Requirement: Ground painted on the world
A ground's tile SHALL say only where the ground is: its shape, its edge line and one flat key colour inside. What the ground is made of SHALL come from a 64×64 seamless fill of its own, laid from the island's origin by a shader that replaces the key colour and leaves every other colour alone, so a ground runs on from tile to tile and shows no grid. Every ground SHALL have two fills, the second shown in broad patches with ragged edges chosen by a smooth noise of the position. The bush drawn over a player who stands in it SHALL take the same leaves as the ground round it. The fills are painted by a tool from no outside pack. Every colour is on the master palette. Nothing of play reads it, and a solo player sees the same ground every build.

#### Scenario: A solo island is filled from where it stands
- **GIVEN** the coast cay built for one offline player
- **WHEN** its sand, dune, plain and brush layers are read
- **THEN** all four share one fill material whose origin is the island's own, and no pixel of a key colour is left on the screen

#### Scenario: Every ground has two looks
- **GIVEN** the sheet of fills
- **WHEN** each ground's two pieces are read
- **THEN** they differ, neither has a hole, and no two grounds share a key colour

#### Scenario: The bush in front of a player matches
- **GIVEN** a solo player crouched in scrub that rustles
- **WHEN** the bush in front of them is drawn
- **THEN** its leaves are the ground's own at that place, moved with the rustle

### Requirement: The sea deepens in bands
The sea SHALL show its depth in five steps: a lagoon along the land, the shallows, the drop past the shallows' edge, the deep, and the mangrove's brackish water, each a ramp of its own on the master palette. The step between the shallows and the drop SHALL be the only one that follows the depth rule of play, and the clearest; the lagoon's and the drop's far edges are looks, set by the distance to the land and to the shallows, and never follow the cells' squares. Broad patches of the sea SHALL lie calm, drifting with the water, so the open sea is not one even pattern; on a crossing the patches never jump when the sea's scroll wraps. A solo player sees the same sea.

#### Scenario: From the beach to the deep
- **GIVEN** the coast cay built for one offline player
- **WHEN** the sea is read along a line from a beach out to deep water
- **THEN** it passes the lagoon, the shallows, the drop and the deep in that order, each darker than the one before

#### Scenario: The rule's edge is the depth's
- **GIVEN** a deep cell beside a shallows cell
- **WHEN** the lagoon's and the drop's reach are changed
- **THEN** the line between shallow and deep colours does not move

#### Scenario: The scroll wraps on a solo crossing
- **GIVEN** a solo player on a crossing whose sea is about to wrap its scroll
- **WHEN** it wraps
- **THEN** the calm patches go on by as many pixels as the water did

### Requirement: Drawing rules in one place
The repository SHALL hold one page of drawing rules (`docs/ART_RULES.md`): the picture's size and scale, the tile, how big people, doors, buildings, trees, boats and items are beside each other, where the light comes from, which outlines a family takes, how many colours there are and how a picture is judged before it goes in. A new picture follows it, solo or co-op.

#### Scenario: A new house
- **GIVEN** somebody drawing a house for an island
- **WHEN** they open the page
- **THEN** it tells them the size of a doorway beside a person, the footprint, the light's side and the outline colours

## MODIFIED Requirements

### Requirement: Land and water read apart by value
The beach and the dune SHALL stand apart from the shallows by value, not by hue alone: the mean colour of the sand ground and of the dune ground SHALL each reach a contrast ratio of at least 1.45:1 with the mean colour of the shallows, and the coast itself SHALL be a line that parts them: the sand's last pixel is its tan lip, darker than the sand and the lagoon, and the first water pixel beside it carries white or pale foam in every frame; the shallows SHALL stay lighter than deep water and brackish water lie between them, every colour on the master palette. The sand's 1 px wet lip SHALL show at the water's edge below the foam. The threshold is art tuning data, and a solo player sees the same coast.

#### Scenario: The coast reads in greyscale
- **GIVEN** the art tuning's ground means for sand, dune, shallows, brackish and deep
- **WHEN** their contrast ratios are computed
- **THEN** sand and dune each reach at least 1.45:1 against the shallows, shallows against brackish at least 1.4:1, and deep is darker than brackish and brackish darker than the shallows

#### Scenario: The wet lip shows below the foam
- **GIVEN** the straight sand edge tiles and their foam pieces
- **WHEN** each of the 8 foam frames is laid over its sand tile
- **THEN** the sand's last opaque row, its lip, is covered by no foam pixel in at least 2 of the 8 frames, the ones where the wave has drawn back, while the foam still touches the sand in every frame (on the lip or the water pixel beyond it)

#### Scenario: A solo player's beach on the sandbar
- **GIVEN** the sandbar built for one offline player
- **WHEN** the sea's shallows step and the sand tiles under its shore cells are read
- **THEN** every colour is on the master palette, and the swimmer's and the fin's contrast checks against shallows and deep still pass

### Requirement: The beach shows no grid
The beach SHALL be drawn from one fill laid by the world's position ("Ground painted on the world"), without stripes, its marks (grains, ripples, bits of shell) close to the sand's own tone and scattered with no line or lattice between them, and its second look, a shade darker, in broad soft patches. No whole beach cell carries a pick of its own any more. The dune's lip stays 1 px. A solo player sees the same beach every build.

#### Scenario: One piece of beach
- **GIVEN** the sandbar built for one offline player
- **WHEN** two sand cells side by side are drawn
- **THEN** the marks of the fill run on across the border between them, and two cells far apart do not show the same marks in the same place

#### Scenario: No stripes
- **GIVEN** the sand tiles of every mask
- **WHEN** their fill pixels are read
- **THEN** each is the beach's one key colour, so nothing repeats with the tile

### Requirement: Dune corners are rounded
The dune layer's corner tiles SHALL be rounded like the beach's. An outer dune corner ends in a quarter arc round its dune corner; an inner corner, and each side of a diagonal, ends in a rounded bite as deep as the straight edges allow. Neighbouring dune tiles join without a jog. The straight edges wave by at most a pixel or two and keep a rim of dry grass. A solo player sees the same dune.

#### Scenario: Dune corners have no stair step
- **GIVEN** the dune tiles of the outer corners, the inner corners and the two diagonals
- **WHEN** their pixels are read
- **THEN** each outer corner's dune lies on a quarter ellipse round its dune corner, reaching along the two border strips as far as today's straight edges do, at most 4 px off it; and each inner corner and diagonal side ends in a bite at least 2 px deep along the diagonal
- **AND** every pair of dune tiles that can sit side by side meets at the cell border without a jog

#### Scenario: The sandbar's dunes, solo
- **GIVEN** the sandbar built for one offline player
- **WHEN** the dune tile of each dune cell with a corner or diagonal mask is read
- **THEN** it is one of the rounded tiles, and its four corner pixels still say which of its corners are dune

### Requirement: Scrub varies
Whole scrub cells whose four corners all carry a bush SHALL show one of several bush picks chosen by the cell's hash, whose edges meet every other pick's so neighbours join, with no sand showing between the lobes; the other whole scrub cells SHALL show the thicket's tile for the corners that do ("Ground that does not repeat"), so the ground's outline is bushes and its inside is undergrowth with clumps; shore scrub cells SHALL show one of two or three whole bushes chosen the same way, each placed on the sand as wave 1's fit places it. Every pick is on the master palette with a 1 px outline. A solo player sees the same picks every build.

#### Scenario: A block of scrub is not wallpaper
- **GIVEN** the secret cay's (`cayo_sin_norte`) scrub block built for one offline player
- **WHEN** the brush tile of each whole scrub cell is picked
- **THEN** the leaves come from the scrub's own fill and run on from cell to cell
- **AND** the inside of the block uses the thicket's sheet

#### Scenario: Shore bushes vary and stay whole
- **GIVEN** the sandbar's shore scrub cells
- **WHEN** their brush shore tiles are read
- **THEN** at least two different whole bushes are used, and every bush pixel lies on the sand under it

#### Scenario: No hole in a bush
- **GIVEN** every brush pick
- **WHEN** its pixels inside the bush's outline are read
- **THEN** none is transparent and none is a sand colour
