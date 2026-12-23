## ADDED Requirements

### Requirement: Trees at people's size
Trees and plants SHALL be drawn to the size of the people beside them. A palm is about three people tall (77 to 91 px beside a person of 28) on a trunk no wider than 12 px at a person's chest, under a crown three to four tiles wide. A tree of the growth is at least two people tall and its tallest over 64 px; a shrub is at least a person tall; the manchineel is two people tall. Each SHALL stand on the bottom row of its frame, in the cell it stood on, and SHALL keep its footprint of one tile or none: size is drawing only, and nothing of play reads it. A low plant stays inside its cell, has no closed dark line round it and no black, and SHALL NOT look like something to pick up: a fallen trunk keeps to the dark tones of the ground it lies on. The pictures are painted by a tool from no outside pack, in the master palette, the same bytes every run. A solo player sees the same trees.

#### Scenario: A palm beside a person
- **GIVEN** the three palm looks
- **WHEN** each is measured beside a person of 28 px
- **THEN** each is about three people tall, stands on its frame's bottom row, and its trunk is no wider than 12 px at a person's chest

#### Scenario: The mangrove stands over a solo player
- **GIVEN** one offline player in the mangrove
- **WHEN** they walk among the trees
- **THEN** every tree is at least twice their height, and none blocks a cell that was free before

#### Scenario: A fallen trunk is not hardwood
- **GIVEN** a solo player in the mangrove, a fallen trunk and a piece of hardwood on the same screen
- **WHEN** they look for wood
- **THEN** the hardwood has a black line round it and the trunk has none and is darker, so only one of them says "pick me up"

#### Scenario: The painter gives the same trees
- **GIVEN** the painter run twice with no pack on the machine
- **WHEN** its pictures are compared with the tracked ones
- **THEN** every byte is the same

### Requirement: A gull comes down from the crown
A gull that leaves or takes its perch SHALL be drawn gliding between the crown and its flying height in about a third of a second, never jumping from one to the other. Its place in play does not change, on the host, on a client or for a solo player.

#### Scenario: A solo player scares a gull
- **GIVEN** one offline player under a nest palm with a gull on it
- **WHEN** the gull flees
- **THEN** the next pictures show it lower each time until it flies at its own height, and its shadow follows its synced position

## MODIFIED Requirements

### Requirement: Palms
A palm SHALL be drawn with its trunk base at its position and its crown rising over the rows above it, showing as many coconuts as it holds up to three, each one told from the others and from the trunk, and with a gull nest in its crown when the island layout lists it as a nest palm. The coconuts shown on a peer follow the count that peer holds. A solo player sees each climb take a coconut off the palm.

#### Scenario: A solo climb
- **GIVEN** a solo player under a nest palm holding 2 coconuts
- **WHEN** they climb it once
- **THEN** the palm shows its nest and 1 coconut

### Requirement: Palms vary
Each palm SHALL be drawn in one of several looks picked from a hash of the layout and its cell, never from a random generator the simulation uses, so every peer and every rebuild shows the same palm. Every look keeps its trunk base on the palm's position and its shade under it. A look's trunk leans its own way, so each look SHALL have a crown point of its own in the art data, and the coconuts, the nest and a perched gull SHALL be drawn on it. A solo player sees the same palms.

#### Scenario: The sandbar's palms, solo
- **GIVEN** the sandbar built for one offline player, twice
- **WHEN** its six palms are drawn
- **THEN** more than one look is used, every palm has the same look both times, and every nest lies in its own palm's crown

#### Scenario: A gull perches on any look
- **GIVEN** a solo player near a nest palm of each look
- **WHEN** a gull perches
- **THEN** it stands on the crown's nest point of that look, drawn over the crown

### Requirement: Tide pools and contact shade
Tide pools SHALL be drawn as rock-pool tiles on their cells, which the sand layer and the shoreline count as land, so a pool gets no foam ring; and the ground at the foot of each palm and each tree, the workbench and a layout's shaded cells (under the sandbar's lean-to, round the coast cay's watch post) SHALL get a soft shade decal, so tall things sit on the ground: two tiles wide and a little to the right under a palm or a tree, one tile under the workbench. It is not the shade of play: a palm gives none, so its crown SHALL NOT be drawn as a shadow a player could stand in. The raft site's shade comes with its stage ("Raft site and raft"), never from a decal on bare sand. Decals never block or change movement. A solo player sees the same pools and shade.

#### Scenario: Pools and shade on the sandbar
- **GIVEN** the sandbar's three tide pools and six palms
- **WHEN** the island is drawn
- **THEN** each pool cell shows a rock-pool tile and each palm base has the wide shade decal under it

#### Scenario: No shade on an empty raft site
- **GIVEN** the sandbar built for one offline player, its raft site only marked
- **WHEN** the decals are built
- **THEN** no shade decal lies on or beside the raft site's cells, and the workbench's cell still has its shade

### Requirement: Trees and plants on the ground
Grounds SHALL carry trees, shrubs and low plants of their own kind (red mangroves on prop roots in the mangrove, almácigo and mahogany in the hammock, sea grape, guano palm, hibiscus and buttonwood in the scrub, boulders and tufts on the rock), placed by the layout's hash on the island as it was built. They are drawing only: they block nothing, hide nobody, give nothing and burn nothing. None SHALL stand on a cell the island was drawn with, and no piece higher than its cell SHALL stand where it would cover one, up to three rows behind it. The tide SHALL not move them; a trail cut through a cell SHALL clear it.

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
A piece higher than its cell, a palm (its coconuts and nest with it) and a creature that is a tree SHALL be sorted by its foot with the players, and SHALL be drawn nearly clear in a circle around the feet of every player, creature, person, companion, loose item and structure that stands behind it, on this peer's own screen. A gull drawn up in a palm SHALL open with that palm's crown, so it is never seen standing on air. A creature this peer is not shown SHALL open no circle, nor SHALL a gull up in its palm, whose position is the trunk's foot. A solo player always sees their own body.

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
