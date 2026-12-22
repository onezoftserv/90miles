## ADDED Requirements

### Requirement: An item is told by its picture
A redrawn item icon SHALL show what the item is without its name: a silhouette that fills the box's whole height or width, at least four tones besides the outline lit from the top left, and one detail no other item has. Items of one kind SHALL share their build and materials and be told apart by what is in them, their colour or their state: drinking water in one glass, a jerrycan shut or open, a lamp lit or dry, a book by its cover, a raw animal and its cooked one by colour. The flint and its steel SHALL have ground between them, and a tube SHALL show at least 6×3 px of ground through its middle. An icon stands on one line with the others and is never taller than half a person. It carries no lettering that reads, no logo and no brand. It is drawing only, and a solo player sees the same picture on the ground, over the hands and in the bag.

#### Scenario: Solo, from the sand to the bag
- **GIVEN** one offline player and a rag, a piece of driftwood and a cup of boiled water lying on the sand
- **WHEN** they look at each and pick it up
- **THEN** the picture on the ground, at its own size, is the picture in the strip's slot

#### Scenario: No flat icon
- **GIVEN** the redrawn icons
- **WHEN** their colours besides the outline are counted
- **THEN** each has at least four, and at least 80 pixels are drawn

#### Scenario: Two waters
- **GIVEN** a cup of boiled water and a cup of swimming-pool water
- **WHEN** a player sees them side by side
- **THEN** the glass is the same, one holds clear blue water that steams and the other green water with a leaf

#### Scenario: A tube is a ring
- **GIVEN** the truck's inner tube and the bicycle's on the sand
- **WHEN** a player sees them
- **THEN** the sand shows through the middle of each, 6×3 px of it or more

#### Scenario: Raw and cooked
- **GIVEN** the crab, the fish and the iguana, raw and cooked
- **WHEN** each pair's colours are compared
- **THEN** no more than half of them are shared

### Requirement: The bag's icons are drawn by a tool from no pack
The redrawn icons SHALL be painted from rows of palette letters by a tool in the repository that reads no outside pack and writes the same bytes on every run. It SHALL refuse a drawing larger than the 14×14 box, off the master palette, more than half outline or with another icon's silhouette, and its check SHALL fail when a tracked icon differs from what it draws. The folder's licence note names each of them as own work, and the credits stop naming a pack for an icon it no longer gives.

#### Scenario: Drawn again
- **WHEN** the tool runs twice on a checkout with no packs
- **THEN** both runs write the tracked icons byte for byte, the ones a solo player sees

#### Scenario: An icon edited by hand
- **GIVEN** a tracked icon changed outside the tool
- **WHEN** the tool's check runs
- **THEN** it fails and names the icon

## MODIFIED Requirements

### Requirement: Item icons read at a glance
Every solid part of an item icon SHALL be at least 3 px thick with its outline, so the outline never swallows it, and outline pixels are at most half of an icon's opaque pixels. A wire, a string, a cable or a wisp of steam MAY be a bare black line of 1 px instead. The nails, the tarp, the cooked crab, the cooked hutía and the cooked iguana are redrawn to meet it, and the dry-grass sheaf is kept. A solo player sees the same icons.

#### Scenario: Thick enough to read
- **GIVEN** every item icon
- **WHEN** its opaque and outline pixels are counted
- **THEN** no icon is more than half outline, and no two icons share a silhouette

#### Scenario: A thin line stays thin
- **GIVEN** the cooking pot's wire handle and the steam of the boiled water
- **WHEN** their icons are drawn
- **THEN** each is one black line of 1 px, with no outline of its own

#### Scenario: A solo player picks up nails
- **GIVEN** a solo player on the coast cay's post
- **WHEN** they pick up the nails
- **THEN** the redrawn nails icon shows on the ground and then in their strip slot

### Requirement: The bale's icon and the owners' look
The bale SHALL have its own hand-drawn 16×16 icon in the master palette with a black outline: a squat bundle in black plastic with tan packing tape crossing it, a pale wet sheen on its top, no lettering, no logo and a silhouette no other item's icon shares. At sea it floats as every item piece does, its icon cut at its waterline with the ring of foam, bobbing 1 px. The bale's owners SHALL have a look of their own made of the built parts (a man's body, a cap or bare head, clothing colours unlike the run's smugglers'), and their go-fast boat is drawn beached beside them as the smugglers' is, shown and gone with them. No other new picture is made. Drawing never changes the simulation. A solo player sees the same.

#### Scenario: The bale's icon
- **GIVEN** the item icons
- **WHEN** the bale's icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo sees it float
- **GIVEN** one offline player on a crossing whose plan carries the bale
- **WHEN** its beat is on the sea
- **THEN** it is drawn with the bale's icon cut at its waterline and the ring of foam

#### Scenario: Their boat beside them
- **GIVEN** one offline player on an island where the bale's owners stand
- **WHEN** they come ashore at night
- **THEN** their figure shows with the go-fast boat beached beside it, and both are hidden by day
