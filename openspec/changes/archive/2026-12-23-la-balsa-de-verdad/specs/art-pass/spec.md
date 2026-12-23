## ADDED Requirements

### Requirement: The raft is as big as the people on it
Every vessel's deck at sea (the balsa, the fishing boat, the mended launch, the skiff, the rowing boat, the family's boat, the guard's dinghy, the almendrón on its drums and the turtle's back) SHALL be drawn at people's size: at least four people wide, the balsa at least five, with its bow to the north, the way it sails. The 4×2-tile deck of the crossing's rules SHALL lie in the very middle of the picture, which reaches past it to the sides and to the south; it never reaches north over the head of a swimmer holding on at the deck's north edge. Every boat SHALL end north in a point, and water aboard a worn or breaking boat SHALL show the boards under it. Every rider's feet SHALL be on drawn boards in each of the three states, and whole, worn and breaking SHALL differ in more than one drawn pixel in twenty. A deck's sheet says in its own data what of it touches the water and how high the sea comes up; one that says neither is drawn as its deck rect. Drawing only: the deck's rect, the seats, the reach of each point aboard, the hold cells and the lanes are the crossing's own. With exactly 1 player, offline, the same is drawn.

#### Scenario: Solo on a balsa of their own
- **GIVEN** one offline player on a raft crossing at integrity 100
- **WHEN** the deck is drawn, and then again at 50 and at 20
- **THEN** a 96×64 frame is centred on the crossing's deck, whole, then worn, then breaking, and the player's place on the deck, its 64×32 rect and every rule are what they were

#### Scenario: Solo, a site on a north shore or on a strip of sand
- **GIVEN** one offline player at a raft site with water to its north, or with one tile of sand to its west and the island to its east
- **WHEN** the site, the raft or a fitting is drawn
- **THEN** it leans to the side with the better ground, up to two rows south, so that at least half of the picture lies on land, and its prompt stays on the site

#### Scenario: Solo, the tide goes out under a beached raft
- **GIVEN** one offline player and a raft, or its site, on any island
- **WHEN** the tide goes down and comes back
- **THEN** it is drawn on the same tiles all the time, and a player who joins at any tide has it on the same ones

#### Scenario: Solo, a mast or a palm beside the site
- **GIVEN** one offline player on an island where something that stands for good is on one side of the raft's site
- **WHEN** the raft is drawn
- **THEN** it lies on the other side or south of it when there is room, and no bush or tree is drawn growing through its deck

#### Scenario: Four aboard
- **GIVEN** four players on each vessel with a deck of its own
- **WHEN** it is drawn whole, worn and breaking
- **THEN** all eight feet are on opaque pixels of the deck

#### Scenario: A head in the water to the north
- **GIVEN** a swimmer who holds on at the north edge of any of these decks
- **WHEN** the deck is drawn over them
- **THEN** at least the top 8 rows of their head are not covered by it

### Requirement: What goes by a hull is drawn beside it
A vessel's picture reaches past the deck of the rules, and what is in the water beside it SHALL still be seen. A rider in the water at the deck's edge SHALL be drawn at the picture's edge, and at their own place 48 px off it, with no jump between; to the north they go under it. Flotsam, another raft and a sight that go by SHALL be drawn clear of the hull. While something that comes down the lanes is behind the sail's cloth or the awning, both SHALL be see-through, and whole again once it is past. No part of the turtle SHALL be drawn where a shark's fin circles beside her. A tow line SHALL be drawn over the sail and under its mast, and the float of a line that is hauled in stays in the water astern. Drawing only: bodies, lanes, reaches and the time each thing takes are what they were. With exactly 1 player, offline, the same is drawn.

#### Scenario: Solo under sail with a rock ahead
- **GIVEN** one offline player on a balsa with a sail and an awning, and a rock in the middle lane
- **WHEN** the rock comes down behind the cloth
- **THEN** both cloths are see-through while it is behind them, and whole again after it has passed

#### Scenario: Solo in the water
- **GIVEN** one offline player who fell in on the east side of any vessel with a deck
- **WHEN** they hold on at the deck's edge
- **THEN** they are drawn at the edge of the picture and their body has not moved

#### Scenario: A coconut goes by
- **GIVEN** flotsam in the lane beside the deck
- **WHEN** it is level with the vessel
- **THEN** it is drawn beside the hull and not under it, and it can be grabbed from where it could be before

### Requirement: A raft ashore is underfoot
A raft, its build site and the other balseros' raft SHALL be drawn over the sand and under every person, creature, item and shadow, so nobody who walks by or over them is hidden. What is built on a beached raft lies on it and under people too. The other balseros' raft SHALL lie on five by three tiles of free ground of their camp with no palm in front of it when the camp has such a place, else as near to that as it has, with nobody standing on it and nothing growing through it. Drawing only; interaction and collisions do not move. The same holds with exactly 1 player, offline.

#### Scenario: A solo player walks behind their raft
- **GIVEN** one offline player and a built raft on the sandbar
- **WHEN** they stand north of it, where its picture is
- **THEN** they are drawn whole, over its boards

### Requirement: What other people sailed is told apart
The rafts and gear left ashore SHALL be drawn at people's size and tell their story without a sign: the blue raft with a house door for a deck and something nailed to it (96×64), the empty raft with a white sheet of plywood and a mast's stump (96×64), the same raft with a wide orange cross sprayed on it, a bicycle bolted over two drums (72×56), a skiff's upturned bow under cut branches, tied to its stake, with an oar and a bailing tin (56×32), and three rollers with a coil of rope and a tin of tar (72×40). Drawing only, and the same for one offline player.

#### Scenario: Solo finds the marked raft
- **GIVEN** one offline player who has seen the empty raft
- **WHEN** they come to one the patrol has marked
- **THEN** it is the same raft with an orange cross of more than 150 px over it

## MODIFIED Requirements

### Requirement: Raft site and raft
The raft build site SHALL show its stage: a rope round four stakes while empty, the deposited materials once any are in (tubes, a drum, planks and a door), and a half-built frame from half its work; once built, the raft replaces it. The raft SHALL be one 96×64 sprite set, a home-made balsa of inner tubes, drums, planks and a door under two poles, used on the beach, a beached raft included, and as the crossing deck: whole above 66 integrity, worn from 66, breaking from 33; at 0 the deck is gone from the crossing at once and what is drawn is the raft going down ("A broken vessel goes down in stages"). On the beach, the site's frames and the raft are drawn shifted toward the land beside the site by an art-data offset, so the hull rests on the sand, and the half-built frame and the raft have a wide soft shadow under the hull while the marked site and its materials have none; the structure itself, its interaction and the crossing deck do not move. On a crossing the deck's picture rides the sea ("The vessel rides the sea"); the deck itself stays on its rect. With exactly 1 player the same stages show.

#### Scenario: A solo build
- **GIVEN** a solo player at the empty raft site
- **WHEN** they deposit every material, work half the build and then finish it
- **THEN** the site shows the outline, then the materials, then the half-built frame, and then the whole raft in its place

#### Scenario: Damage states
- **GIVEN** a raft on the crossing at integrity 100
- **WHEN** it drops to 60, to 30 and to 0
- **THEN** the deck shows worn, then breaking, and then no deck, because it sank, its two halves going under where it was

#### Scenario: The hull rests on the sand
- **GIVEN** the sandbar and the coast cay built for one offline player, each with a built raft at its site
- **WHEN** the raft's look is drawn
- **THEN** its frame is moved toward the land beside the site by the art data's offset, the opaque pixels of its bottom rows lie over land cells, and the structure's own position is unchanged

#### Scenario: The shadow follows the stage
- **GIVEN** a solo player's raft site
- **WHEN** it is marked, holds materials, is half built and is built
- **THEN** it has no shadow while marked or holding materials, and the wide shadow under the hull once half built and once it is the raft

#### Scenario: The crossing deck does not move
- **GIVEN** a solo raft crossing
- **WHEN** the deck is drawn
- **THEN** its node stands on the crossing's deck rect exactly as before, with no beach offset, and its picture is moved from there only by the ride's step

### Requirement: Life on the open sea
The crossing SHALL draw crests on its sea in the deep water's own colours, never white, so none reads as a fin; a wake at the bow and stern of the hull as it is drawn, for the shared vessel and for each intact board, none for a sunk deck or a swimmers' route. A wake trails along the track the vessel left on the water, so it leans to the side the vessel came from and straightens on a straight course. And each flotsam piece as its item riding a waterline, or as a plank, readable as loot. All of it follows the scroll and lateral position every peer receives, and nothing is synced. A solo crossing looks the same.

#### Scenario: A solo raft crossing has crests and a wake
- **GIVEN** one offline player on a raft crossing at integrity 100
- **WHEN** the crossing is drawn
- **THEN** crests are shown on the sea under the wake, every crest pixel a deep-ramp colour or the deep glint, none white, and a wake is shown at the north and south edges of what the raft's picture has in the water, under the deck

#### Scenario: No wake when there is no vessel
- **GIVEN** one offline player on a swimmers' route, and later a raft crossing whose deck has sunk
- **WHEN** each crossing is drawn
- **THEN** no wake is shown in either

#### Scenario: A solo player sees a coconut to grab
- **GIVEN** one offline player on a raft crossing whose plan carries a coconut down lane 3
- **WHEN** the coconut is in view
- **THEN** it is drawn from the coconut's own icon with at least 9 of its rows above its waterline and a ring at the line, and its grab point is where the piece is

#### Scenario: Same sea on every peer
- **GIVEN** a host and a client in a raft crossing
- **WHEN** both draw it at the same plan time, scroll and lateral position
- **THEN** both show the same crests and the same wake

#### Scenario: A lone rower's wake leans
- **GIVEN** one offline player on a raft on a straight course, its wake straight behind it
- **WHEN** they row east for a second, and then stop
- **THEN** the wake bends west, farther the farther astern, by whole pixels and never past the deck's sides, and is straight again once the turn is astern

### Requirement: Patrol boat and dinghy look
Every peer SHALL draw the patrol boat, while it is in sight, as a launch whose opaque bounds are wider and taller than the raft's 64×32 deck, seen side-on and mirrored by its heading, with its searchlight starting at the lamp on a post amidships, so the place its light is measured from is over the middle of its hull. Its dinghy, while out, SHALL show with oars: rowed between the boat and the landing by two soldiers in the guard's own looks who sit in it, and lying empty on the landing beach while the squad is ashore, sorted by its own place on the beach. Both are outlined in black.

#### Scenario: The boat is bigger than the raft's deck
- **GIVEN** the boat's frames and the crossing's 4×2-tile deck
- **WHEN** their opaque bounds are measured
- **THEN** the boat's are wider and taller than the deck in every frame

#### Scenario: A solo player sees the dinghy land
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the dinghy reaches the landing and the squad steps ashore
- **THEN** the dinghy shows two soldiers rowing on the way in, then lies empty on the landing beach with its oars in, and a player walking past it sorts in front of or behind it by foot position

#### Scenario: A client sees the dinghy beached
- **GIVEN** a host and a client on the sandbar with a squad ashore
- **WHEN** both peers draw the island
- **THEN** both show the dinghy lying at the same landing cell and the boat docked offshore, and drawing them changes no synced value

### Requirement: Crossing rocks and debris look
The crossing SHALL draw each rock and each piece of debris on the sea from its own hand-drawn art: an outlined body exactly as wide as the lane it hits, at the vessel's pixel scale, standing in its lane with its waterline half a tile south of the place the crossing gives it, whatever its height, with a foam collar at its waterline that reaches at most 2 px past it a side. Each outline ring and collar reaches 3:1 on the deep ground, and no hazard uses the fin's white foam. A rock is at least 24 px tall, nearly a person. One whose lane meets the vessel falls behind its place over the last 4 s before its time, so that it is drawn touching the front edge of the hull's picture in the moment in which the crossing counts the hit ("Blows and what they throw up"). One that the crossing lets by is drawn on its place, or, where the hull's picture is wider than its deck and it would slide over it, drifts clear of the picture over those 4 s, by a pixel a step at most, and back once it is astern. A solo crossing draws the same.

#### Scenario: A solo raft crossing's rock and debris
- **GIVEN** one offline player on a raft crossing whose plan brings a rock in one lane and debris in another
- **WHEN** both are on the sea
- **THEN** each is drawn from its art, in its lane, its bottom row 8 px south of the place the crossing gives it, its outlined body exactly its lane's width, with a collar at its waterline in light foam colours that are not white

#### Scenario: Readable on deep water
- **GIVEN** the rock, the debris and their collars
- **WHEN** their contrast is measured against the deep ground
- **THEN** each outline ring and each collar reaches at least 3:1

#### Scenario: Solo, a rock that only just goes by
- **GIVEN** one offline player on the balsa and a rock in the lane beside the deck, which the crossing lets by
- **WHEN** it comes level with the raft and goes on
- **THEN** it is never drawn over the raft's tubes, it has moved aside by whole pixels and never by a jump, it is back on its place when it leaves the raft astern, and the raft lost nothing

### Requirement: Raft fittings and the sail are drawn as themselves
Each fitting shown on a raft, beached or at sea, SHALL be drawn from its own frame of the raft fittings sheet (the toldo's awning over the crew's heads, the defensas' old tyres, the clavazón's planks, the float drum and the stuffed tube), never from the icon of the item it is made from; a fender on the deck's right half is drawn mirrored. The tarp sail SHALL be drawn from a frame of the sail sheet for its state: set, furled or ripped, and nothing when the vessel has no sail or has sunk; pieces of that frame are moved by whole pixels as cloth ("The sail is cloth"), and it is never repainted. The mast SHALL be drawn on the deck, under the riders; the yard and its cloth, a frame of their own, behind the deck, and the awning and the stuffed tube behind the deck too, so a sail as wide as the raft never covers its crew or a swimmer at its edge. The awning SHALL be drawn behind the sail's cloth and in another colour, so the sail's state is seen on a raft that has both. A sail a bolt has set alight burns along its yard, over the crew's heads and never on them. Fittings, mast, sail, stove and all else on the planks take the ride's step. Drawing never changes the raft, the crossing or the sail, and the same holds with exactly 1 player, offline.

#### Scenario: A raft fitted for the crossing
- **GIVEN** a beached raft with the toldo, the defensas, the clavazón, the drum and the stuffed tube
- **WHEN** it is drawn
- **THEN** it shows seven frames of the fittings sheet, the right fender mirrored, and no item icon

#### Scenario: The sail through a squall
- **GIVEN** a raft at sea with the tarp sail
- **WHEN** the sail is set, then furled, then ripped
- **THEN** the mast draws `set`, `furled` and `ripped` in turn, and behind the deck its cloth draws the frame of the same state

#### Scenario: A solo crossing under sail
- **GIVEN** a single offline player on a raft with the toldo, the defensas and the tarp sail
- **WHEN** the crossing is drawn and the sail is furled
- **THEN** the deck shows the awning and two fenders, the mast draws the furled sail with its cloth in front of the awning, and the sail, the integrity and the fittings are unchanged by drawing

### Requirement: The title screen shows a raft
The title screen SHALL show the game's raft from the side under a patched sail, with four people aboard who can be told apart and the light behind them, on the sea, clear of the menu and the description panel and never taking a click, swapping between two frames of 176×108 of the raft on the swell. Swapping frames on one title screen never changes another's.

#### Scenario: The raft bobs
- **GIVEN** the title screen
- **WHEN** its raft shows frame 0 and then frame 1
- **THEN** its texture window moves from the first frame to the second and the image changes, while a second title screen still shows frame 0
