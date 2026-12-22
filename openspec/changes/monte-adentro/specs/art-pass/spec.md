# Spec delta: art-pass

## ADDED Requirements

### Requirement: Ground that does not repeat
The inside of scrub, mangrove and hammock SHALL be drawn from a sheet of its own (undergrowth with clumps of bushes, mud with black standing water, leaf litter with drifts) whose tile is chosen by the four corners of the cell, each corner carrying the feature or not by a smooth noise over the layout's id. Neighbours share their corners, so a feature runs over many cells with no straight cut. The choice is the same on every peer and every build and never uses the simulation's dice. A ground's outline keeps its own tiles. Solo, offline, the ground is the same as a host's.

#### Scenario: A wide ground is not wallpaper
- **GIVEN** a 14 by 14 block of each of the three grounds
- **WHEN** its cells are drawn
- **THEN** more than five different corner shapes and every variant of the sheet are used, and each cell agrees with its east and south neighbours about the corners they share

#### Scenario: No water ends in a straight cut
- **GIVEN** two mud tiles that agree about their shared corners
- **WHEN** they stand side by side
- **THEN** black water meets black water along the seam but for the bank's pixels

### Requirement: Trees and plants on the ground
Grounds SHALL carry trees, shrubs and low plants of their own kind (red mangroves on prop roots in the mangrove, almácigo and júcaro in the hammock, sea grape and guano palm in the scrub, boulders and tufts on the rock), placed by the layout's hash on the island as it was built. They are drawing only: they block nothing, hide nobody, give nothing and burn nothing. None SHALL stand on a cell the island was drawn with, and no piece higher than its cell SHALL stand where it would cover one. The tide SHALL not move them; a trail cut through a cell SHALL clear it.

#### Scenario: The mangrove has mangroves
- **GIVEN** the mangrove, the lighthouse key, the storm key and the reef built for one offline player
- **WHEN** their ground is worked out twice
- **THEN** both times give the same pieces, between 2 and 10 tall ones for every hundred green cells, each on its own ground, none on or in front of a structure, a creature's place, a plant or an item of the layout

#### Scenario: The tide comes in
- **GIVEN** the same mangrove with some of its cells flooded
- **WHEN** the ground is drawn again, or for a player who joins then
- **THEN** the trees are the same

#### Scenario: The machete
- **GIVEN** a solo player who cuts a trail through a cell with a tree
- **WHEN** the cell is cut
- **THEN** that tree is gone and no other

### Requirement: Nobody is lost behind a tree
A piece higher than its cell SHALL be sorted by its foot with the players, and SHALL be drawn nearly clear in a circle around the feet of every player, creature, person, companion, loose item and structure that stands behind it, on this peer's own screen. A creature this peer is not shown SHALL open no circle. A solo player always sees their own body.

#### Scenario: A solo player behind a tree
- **GIVEN** one offline player one cell north of a mangrove
- **WHEN** the island is drawn
- **THEN** the player's feet are among the points the wood is opened for

#### Scenario: A hidden thing stays hidden
- **GIVEN** a creature whose look is not shown to this peer, behind a tree
- **WHEN** the island is drawn
- **THEN** no circle opens there

## MODIFIED Requirements

### Requirement: Scrub varies
Whole scrub cells whose four corners all carry a bush SHALL show one of several bush picks chosen by the cell's hash, which share their four corner quarters with the plain full tile so neighbours join and differ only inside, with no sand showing between the lobes; the other whole scrub cells SHALL show the thicket's tile for the corners that do ("Ground that does not repeat"), so the ground's outline is bushes and its inside is undergrowth with clumps; shore scrub cells SHALL show one of two or three whole bushes chosen the same way, each placed on the sand as wave 1's fit places it. Every pick is on the master palette with a 1 px outline. A solo player sees the same picks every build.

#### Scenario: A block of scrub is not wallpaper
- **GIVEN** the secret cay's (`cayo_sin_norte`) scrub block built for one offline player
- **WHEN** the brush tile of each whole scrub cell is picked
- **THEN** the cells with a bush on every corner use more than one pick, and every pick's four corner quarters are identical to the full tile's
- **AND** the inside of the block uses the thicket's sheet

#### Scenario: Shore bushes vary and stay whole
- **GIVEN** the sandbar's shore scrub cells
- **WHEN** their brush shore tiles are read
- **THEN** at least two different whole bushes are used, and every bush pixel lies on the sand under it

#### Scenario: No hole in a bush
- **GIVEN** every brush pick
- **WHEN** its pixels inside the bush's outline are read
- **THEN** none is transparent and none is a sand colour

### Requirement: Cover over a crouched body
A player on a scrub cell SHALL be drawn with that cell's bush in front of their body: the brush layer's exact tile at their cell, variant included, drawn over the body sprite at the cell's place and showing only the bush's front rows. On a ground whose tile is opaque (the thicket) the cover SHALL come from that ground's front sheet, the same tile with tall grass below and clear above, so the ground is never drawn over a body. Anything sorted in front of the player still draws over it; off scrub nothing is drawn. Every peer draws it, and the hidden state and its mark are unchanged. A solo player sees it on themself.

#### Scenario: A solo player crouches in scrub
- **GIVEN** a sandbar built for one offline player, the player crouched on a scrub cell
- **WHEN** they are drawn
- **THEN** the bush front is shown with the same tile, atlas coordinates and alternative as the brush layer at that cell, it is drawn after the body sprite, and a palm one cell south is drawn after both

#### Scenario: Off scrub
- **GIVEN** the same solo player
- **WHEN** they walk onto sand and then swim
- **THEN** no bush front is drawn

#### Scenario: A teammate in scrub
- **GIVEN** a host and a client, the client's player standing on a scrub cell
- **WHEN** both peers draw it
- **THEN** both show the bush front with the same tile at the same place

#### Scenario: A solo player in the undergrowth
- **GIVEN** the lighthouse key built for one offline player, the player standing on a thicket cell
- **WHEN** they are drawn
- **THEN** the cover is the front sheet's tile for that cell, with grass from side to side at the feet and nothing over the head unless a bush stands on that corner
