## ADDED Requirements

### Requirement: Boats are as big as the people who ride them
Every boat and ship SHALL be drawn at the size of a person of 16×28 px: its deck is long enough for its crew side by side, its cabin has a person's door, a ship is longer than a launch, a launch than a fishing boat, and a fishing boat than a dinghy. The fishing boat, the 68 boat and the stranded launch SHALL be at least 80 px long; the family's boat at least 72; the skiff, the rowboat and the dinghy at least 44; the patrol launch at least 96; the smugglers' boat at least 80; the cutters at least 144; the jet ski at least 32, with a saddle for two. Each animation holds at most four frames. All of them come from one painter in the repository that needs no outside pack and gives the same bytes each run. Drawing only: no cell, reach, row of hits, light or speed follows a boat's picture. The same holds with exactly 1 player.

#### Scenario: A crew of three fits
- **GIVEN** the fishing boat's frames and a standing person of 16×28
- **WHEN** the boat's opaque width is measured in every frame
- **THEN** three people fit on it side by side with room for its cabin

#### Scenario: Ships, launches and dinghies
- **GIVEN** the frames of the jet ski, the dinghy, the skiff, the family's boat, the fishing boat, the patrol launch and the cutter
- **WHEN** their opaque widths are compared in that order
- **THEN** each is at least as long as the one before it

#### Scenario: A solo player hails from the same place
- **GIVEN** exactly one player, offline, on the shore where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** the place it is hailed and boarded from is the cell it always was, whatever the size of its picture

### Requirement: A boat lies in the water
A boat drawn on the water SHALL be placed by its water line, a row of its frame named in the art data: the rows under it are cut and the ripple is drawn on it. It SHALL be sorted by where it floats, and SHALL turn see-through round a player or a creature behind it, from the first pixel past its foot, since nothing solid lies under it. The patrol launch, its dinghy, the jet ski, the smugglers' boat, the boats called from the shore and the cutter all follow it. A dinghy drawn up on the sand is drawn whole, with its shadow. A boat that keeps off the beach SHALL also keep clear of a dock, so it lies along the dock with its hull in view. Drawing only, and the same for a solo player.

#### Scenario: The rowboat beside the lighthouse's dock
- **GIVEN** one offline player at the lighthouse's dock with the rowboat moored
- **WHEN** the dock and the boat are drawn
- **THEN** the boat's hull lies on the water with the dock hiding no more than a brush of it

#### Scenario: A solo swimmer behind a hull
- **GIVEN** one offline player swimming past the far side of the fishing boat
- **WHEN** the boat is drawn over them
- **THEN** the boat turns see-through round them

#### Scenario: Solo, the patrol launch passes over a swimmer
- **GIVEN** one offline player swimming between the launch's searchlight and its water line
- **WHEN** the launch is drawn
- **THEN** they are behind its hull, which turns see-through round them, and not on its deck

### Requirement: A dock runs out over the water
A dock SHALL be drawn from its decor cell out over the side the nearest water is on, on a shore that faces any of the four sides, with boards at least as deep as a person is tall. Each side SHALL have a picture of its own, so the light falls on it from the same corner, and piles SHALL stand only under the part over the water. Its boards throw a hard shadow on that water. Its land end lies flat under everybody's feet; the part over the water stands on piles, sorts with the people round it and turns see-through round a swimmer anywhere under it. The cells under it stay what the island made them. Drawing only, the same with exactly 1 player.

#### Scenario: Every shore
- **GIVEN** a dock on a cell whose nearest water lies one, two or three tiles to the east, to the west, to the north or to the south
- **WHEN** it is drawn
- **THEN** it crosses the shore line on that side, with its far end over the water

#### Scenario: The light stays where it is
- **GIVEN** one offline player at a dock whose water lies to the west
- **WHEN** it is drawn
- **THEN** its picture is not the eastern one mirrored, no pile stands on the sand, and its boards' shadow lies on the water and not on its land end

#### Scenario: A solo swimmer under the boards
- **GIVEN** one offline player swimming where the dock is drawn
- **WHEN** they pass under it
- **THEN** they are not stopped, and the dock turns see-through round them

### Requirement: A wrecked boat has a deck
A wrecked boat that lies on an island for good (the sunk tour boat, the river's passenger boat, the wreck field) SHALL be drawn in two parts: its hull and deck flat under everybody's feet, and what stands on the deck upright from its own foot. What lies on its cells is drawn on its boards. It blocks nobody and moves nothing. The same holds with exactly 1 player.

#### Scenario: A solo player aboard the tour boat
- **GIVEN** one offline player on the mangrove key, standing where the sunk tour boat lies with its cooler beside them
- **WHEN** it is drawn
- **THEN** the player and the cooler are drawn over its deck, and its awning behind them

## MODIFIED Requirements

### Requirement: Outlines
Every character, creature, item and structure frame SHALL have a closed 1 px outline: each opaque pixel that touches a transparent pixel on one of its four sides is one of the palette's outline colours. A piece gets it from the pipeline's rim step, not by hand: the step recolours the piece's own edge pixels to outline colours, and grows a 1 px ring only round a piece with no edge ring of its own. Terrain tiles, water, foam, shadows and decals have no outline. Foam, mud and steel rails one pixel thick that are part of a boat's or a dock's own sheet have none either: the sheet's recipe SHALL name each such part by its rows and its colours, and only those colours on those rows may touch a transparent pixel.

#### Scenario: A hand-made icon without its rim
- **GIVEN** a new item icon whose edge pixels are its fill colour
- **WHEN** the outline check runs
- **THEN** it fails and names the file, and after the rim step it passes

#### Scenario: A piece with its own edge keeps its size
- **GIVEN** a MetroCity frame whose edge ring is a light skin colour
- **WHEN** the rim step runs
- **THEN** the edge pixels become outline colours and the figure's bounding box does not grow

#### Scenario: A layered look is outlined as composed
- **GIVEN** a solo player's look whose hair part, alone, has open edges where the body covers it
- **WHEN** the outline check runs on the composed frames of that look
- **THEN** every composed frame has a closed outline and the check passes

#### Scenario: A wake in a launch's sheet
- **GIVEN** the patrol launch's sheet, whose recipe names the rows and colours of its foam
- **WHEN** the outline check runs, and runs again with one pixel of foam moved above those rows
- **THEN** it passes the first time, and the second time it fails and names the pixel

### Requirement: Patrol boat and dinghy look
Every peer SHALL draw the patrol boat, while it is in sight, as a launch whose opaque bounds are wider and taller than the raft's frame, seen side-on and mirrored by its heading, with its searchlight starting at the lamp on a post amidships, so the place its light is measured from is over the middle of its hull. Its dinghy, while out, SHALL show with oars: rowed between the boat and the landing by two soldiers in the guard's own looks who sit in it, and lying empty on the landing beach while the squad is ashore, sorted by its own place on the beach. Both are outlined in black.

#### Scenario: The boat is bigger than the raft
- **GIVEN** the boat's frames and the raft's frames
- **WHEN** their opaque bounds are measured
- **THEN** the boat's are wider and taller than the raft's in every frame

#### Scenario: A solo player sees the dinghy land
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the dinghy reaches the landing and the squad steps ashore
- **THEN** the dinghy shows two soldiers rowing on the way in, then lies empty on the landing beach with its oars in, and a player walking past it sorts in front of or behind it by foot position

#### Scenario: A client sees the dinghy beached
- **GIVEN** a host and a client on the sandbar with a squad ashore
- **WHEN** both peers draw the island
- **THEN** both show the dinghy lying at the same landing cell and the boat docked offshore, and drawing them changes no synced value

### Requirement: Wreck sighting look
The lancha varada of the wreck-repair route SHALL be drawn at its sighting from its own sheet: half sunk until bailed, bailed with holes in its side while its care steps go in, mended with plank patches once it takes riders, and nothing once gone. Each look SHALL bob over two frames the size of the fishing boat's and float by its own water line. Drawing only: each peer draws the care stage it holds. The same holds with exactly 1 player.

#### Scenario: A lone player watches the wreck mended
- **GIVEN** exactly one player, offline, and the lancha varada's sighting
- **WHEN** it is bailed, then given every care step, then sailed
- **THEN** its look plays sunk, then bailed, then mended, then hides

### Requirement: The village's dock
The fishing village's dock SHALL be drawn as a wreck that runs from the sand out over the bay on its piles, boards missing, over whoever swims under it ("A dock runs out over the water"). No cell under it changes: the water stays water. Solo, offline, it is the same.

#### Scenario: It reaches the sea
- **GIVEN** one offline player in the fishing village at any tide
- **WHEN** the dock is drawn
- **THEN** its near end lies on the sand by the fuel jug and its far end stands in the water

### Requirement: A carrier keeps off the beach
A route's carrier that swims, sails or floats (the fishing boat, the dolphins, the stranded launch, the skiff, the rowboat, the family's boat) SHALL be drawn out from the shore cell it is called from, by the shortest step up to its own reach that leaves what floats of it wholly on water, or the one that leaves least of it ashore when none does: a boat's hull round its water line, a swimmer's whole picture. A carrier that lies on the shore (a turtle being tended, the car on its drums) SHALL not move. The cell it is called from, and every rule read from it, SHALL stay the same. Drawing only.

#### Scenario: Solo, the boat off a straight beach
- **GIVEN** one offline player on a beach whose last cell of water is where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** all of its hull is drawn on the water, and it is called from the same place
