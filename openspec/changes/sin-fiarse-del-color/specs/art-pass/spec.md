## MODIFIED Requirements

### Requirement: An unknown plant looks like a plant
The looks of a plant that is not identified SHALL be five shapes, a round fruit, a bunch of berries, a mushroom, a leaf and a tuft of grass, each shaded in at least four tones inside a closed black outline. Looks of one kind SHALL share one silhouette, so that only the colour, the marks inside it (specks, down, ribs, crowns, veins) and its name tell two of them apart, and no two SHALL be one picture to anybody who cannot tell some colours. A solo player sees the same.

#### Scenario: Two fruits
- **GIVEN** one offline player holding a red fruit and a green one, neither identified
- **WHEN** their icons are compared
- **THEN** their outlines are the same and their colours are not

#### Scenario: The poison and its double, without green
- **GIVEN** a solo player, offline, who cannot tell green from orange, with the green fruit and the orange one lying on the sand
- **WHEN** they look at the two
- **THEN** the orange one has dark ribs from stalk to foot and the green one is plain

### Requirement: An item is told by its picture
A redrawn item icon SHALL show what the item is without its name: a silhouette that fills the box's whole height or width, at least four tones besides the outline lit from the top left, and one detail no other item has. Items of one kind SHALL share their build and materials and be told apart by what is in them, their colour or their state: drinking water in one glass, a jerrycan shut or open, a lamp lit or dry, a book by its cover, a raw animal and its cooked one by colour and by the marks of the fire. The flint and its steel SHALL have ground between them, and a tube SHALL show at least 6×3 px of ground through its middle. An icon stands on one line with the others and is never taller than half a person. It carries no lettering that reads, no logo and no brand. It is drawing only, and a solo player sees the same picture on the ground, over the hands and in the bag.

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

#### Scenario: Done, whatever the eyes
- **GIVEN** any two pictures of the bag with one outline, a raw crab and a roasted one among them
- **WHEN** they are drawn as somebody sees them who has no red, no green or no blue
- **THEN** enough of their pixels and of the lines inside them differ to tell the two
