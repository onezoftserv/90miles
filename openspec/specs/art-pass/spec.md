# art-pass Specification

## Purpose
How 90 Millas is drawn in art direction C ("GBA tropic"): tracked, licensed and credited art on one master palette, terrain tile layers over a scrolling sea, player, creature, item and structure art driven by data and by state the host already replicates, readable at 640×360, and never able to change the simulation.

## Requirements

### Requirement: Tracked art with its licence
Every image the game draws SHALL come from a tracked folder under `game/assets/art/` holding a `License.txt` with one block per source, each with a licence line and a source line: a pack's block also names the pack and its author, and its source is the pack's page (not a licence deed); an own-work block's source is 90 Millas. Only files the game uses are copied there: each is referred to by a scene, a resource or the credits. Solo, offline, the game draws the same art.

#### Scenario: Licence beside every copy
- **GIVEN** the tracked art folders
- **WHEN** the art check walks `game/assets/art/`
- **THEN** every folder holding a PNG has a `License.txt` whose every block has a licence line and a source line (a pack page, or 90 Millas for own work), and every PNG is referred to by at least one scene or resource

#### Scenario: A copy without its licence
- **GIVEN** a PNG copied into a tracked art folder that has no `License.txt`
- **WHEN** the art check runs
- **THEN** it fails and names the folder

#### Scenario: A licence deed is not a source
- **GIVEN** a `License.txt` block whose only address is the CC0 deed `http://creativecommons.org/publicdomain/zero/1.0/`
- **WHEN** the art check runs
- **THEN** it fails and names the folder and the block's pack

### Requirement: Credits list every pack used
`game/assets/CREDITS.md` and the game's credits data SHALL list every pack and recording whose files are tracked, with pack, author, licence, source and whether the files were modified, and no pack whose last file left, and the data SHALL list the engine. Each CC-BY pack SHALL carry its required wording: "DawnLike" by DragonDePlatino with the palette by DawnBringer; "Tiny, Tiny Heroes - Animals" by Kacper Woźniak (thkaspar).

#### Scenario: Every CC-BY pack credited
- **GIVEN** tracked files from DawnLike and Tiny, Tiny Heroes - Animals
- **WHEN** the credits check compares the `License.txt` files with the credits data and `CREDITS.md`
- **THEN** each of the two has an entry in both with its author, "CC BY 4.0" and its source page, and the check passes

#### Scenario: A CC-BY pack without its credit
- **GIVEN** a tracked folder whose `License.txt` says CC BY and no credits entry for that pack
- **WHEN** the credits check runs
- **THEN** it fails and names the pack

#### Scenario: The recordings
- **GIVEN** the three Freesound recordings the game plays
- **WHEN** the credits check reads the sounds' `License.txt` files
- **THEN** each has an entry with its author and its page

### Requirement: Credits screen
The title screen SHALL offer *Créditos*, a screen that shows every credits entry in the shown language, the CC-BY entries first, then the CC0 packs and the OFL font. Each CC-BY entry gives its author, "CC BY 4.0" and its source page, under a heading that gives the licence's address once (`https://creativecommons.org/licenses/by/4.0/`). The text is the small font at 8 px, readable at 640×360. The list scrolls when longer than the screen, with a cue while more of it lies below, and the screen returns to the title on back or Esc. It needs no network: a solo player, offline, reaches it from the title.

#### Scenario: A solo player reads the credits
- **GIVEN** the title screen, offline, with no session
- **WHEN** the player presses *Créditos*
- **THEN** the screen lists DawnLike (DragonDePlatino, paleta de DawnBringer) and Tiny, Tiny Heroes - Animals (Kacper Woźniak), each with "CC BY 4.0" and its source page, under a heading with the licence's address, above the CC0 packs; no network port is opened, and Esc returns to the title

#### Scenario: The address once
- **GIVEN** the credits screen
- **WHEN** its text is read top to bottom
- **THEN** `https://creativecommons.org/licenses/by/4.0/` appears exactly once

#### Scenario: More below
- **GIVEN** the credits screen at the top of a list longer than its view
- **WHEN** it is drawn
- **THEN** "▼ Más abajo" shows under the list, and it is gone once the list is scrolled to its end

### Requirement: Re-fetchable packs
`tools/fetch_assets.py` SHALL know every downloaded art pack (the nine in `docs/ASSETS.md`, tracked or not): its page, licence wording, folder under `game/assets/` and archive type. On a fresh checkout it fetches each pack it can download without a login, writes the pack's `License.txt` with the source and the date read, and for a pack it cannot fetch (a click-through page, or a RAR without 7-Zip) prints the page and the folder to unpack into.

#### Scenario: Fresh checkout
- **GIVEN** a checkout with none of the downloaded packs
- **WHEN** the fetch script runs
- **THEN** each pack it can download lands in its folder with a `License.txt`, each other pack prints its page and target folder, and the script exits non-zero while any manual step remains

#### Scenario: Listing the packs
- **WHEN** the fetch script runs with `--list`
- **THEN** it prints all nine downloaded packs, each with its folder and licence, and downloads nothing

### Requirement: Master palette
Every tracked image under `game/assets/art/`, the UI window kit in `art/ui/` included, SHALL use only master palette colours (at most 64: DawnBringer's 32-colour palette plus the tropical, sea and skin ramps the packs need), each pixel fully opaque or fully transparent. Only drop shadows and shade decals, kept in `shadows/` and `decals/`, may use the darkest colour at partial alpha; pack art loses its baked half-transparent shadows.

#### Scenario: Off-palette pixel
- **GIVEN** a tracked creature frame with one pixel not in the master palette
- **WHEN** the palette check runs
- **THEN** it fails and names the file and the pixel

#### Scenario: Partial alpha outside shadows
- **GIVEN** a tracked item icon with a half-transparent pixel
- **WHEN** the palette check runs
- **THEN** it fails, while the same alpha in a file under `shadows/` or `decals/` passes

#### Scenario: A UI piece off the palette
- **GIVEN** a window piece in `art/ui/` with one pixel not in the master palette
- **WHEN** the palette check runs
- **THEN** it fails and names the file and the pixel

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

### Requirement: Pixel-exact import
Every tracked image SHALL import lossless and without mipmaps and be drawn with nearest filtering at a whole-number scale, so each art pixel covers a whole number of screen pixels at 640×360 with the *Nítido* pixel filter.

#### Scenario: A lossy import
- **GIVEN** a tracked PNG whose import uses lossy compression or mipmaps
- **WHEN** the import check runs
- **THEN** it fails and names the file

### Requirement: Terrain tile layers
The island SHALL draw its terrain as tile layers built from its terrain grid, for every layout (the sandbar, the coast cay), giving each cell the same tile, variant and foam phase offset on every peer. Every land terrain kind SHALL have a tile, and every water kind (deep, shallows, brackish) a step of the sea's depth mask, so no cell shows a fallback colour. Drawing reads the grid, never writes it and blocks nothing. Solo, offline, the island looks as it does for a host.

#### Scenario: Host and client draw the same island
- **GIVEN** a host and one client on the sandbar
- **WHEN** both build the island's tile layers
- **THEN** every cell has the same source, tile, variant and foam phase offset on both

#### Scenario: Every terrain kind has a tile
- **GIVEN** a grid holding one cell of each of the 18 terrain kinds
- **WHEN** its tile layers and its sea mask are built
- **THEN** each of the 15 land cells gets a tile from the terrain art data, each of the 3 water cells its own step of the depth mask, and none is drawn in a fallback colour

#### Scenario: Tiles never block
- **GIVEN** the sandbar and the coast cay built for a solo player
- **WHEN** their tile layers are inspected
- **THEN** every tile set has no physics, navigation or occlusion layer, and the player walks across land tile edges exactly as before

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

### Requirement: Scrolling sea
Water cells SHALL show one moving sea under the land layers: a seamless water texture drifting at a steady speed, with shallows drawn a palette step lighter than deep water and brackish water in a step of its own, every colour on the master palette. A weather's presentation data may change that speed, and may name one for while it is only warned (the hurricane's sea goes slack before it); the change eases in and out, so the water never jumps. The steps SHALL meet in a curved line that does not follow the cell squares, and each water cell's centre is drawn in its own step while the line is at rest. The sea's motion comes from its own clock, which keeps running under a solo pause, and never from simulation state; only the current or the warned weather's pace sets how fast that clock runs.

#### Scenario: Shallows read lighter than deep water
- **GIVEN** a shallows cell beside a deep cell
- **WHEN** the sea is drawn
- **THEN** the shallows cell's colours are the lighter step and the deep cell's the darker one, both from the master palette

#### Scenario: The sea moves on its own
- **GIVEN** a solo game on the sandbar with the player standing still
- **WHEN** two frames are drawn a second apart
- **THEN** the water texture has moved and no cell has changed its terrain

#### Scenario: The deep edge is soft and every cell keeps its step
- **GIVEN** the sandbar and the coast cay built for one offline player
- **WHEN** the sea's depth mask is read at each water cell's centre, with the line at rest
- **THEN** every deep, shallows and brackish cell's centre shows its own step
- **AND** between a deep cell and a shallows cell beside it the mask is graded, not a step at the cell border, so the line rounds the corners of the coast instead of copying them

#### Scenario: A squall speeds the sea without a jump
- **GIVEN** a solo game on the sandbar in calm weather, its sea clock running at pace 1
- **WHEN** a squall starts and the sea is stepped every frame
- **THEN** the sea clock's pace rises to the squall's sea pace over the ease time, and in no frame does the clock advance more than that pace times the frame time

#### Scenario: The sea keeps moving under a solo pause
- **GIVEN** one offline player on the sandbar who pauses the game
- **WHEN** a second passes while paused
- **THEN** the sea's and the foam's clocks have advanced, and the day clock has not

### Requirement: Shoreline overlay
Every shore cell, a land cell whose sand tile has at least one water corner, SHALL get a foam overlay picked by the same corner state and drawn on the line where its sand tile meets the sea, so each shore has exactly one foam line and it touches the sand. Water cells get no foam. Where the shore meets open water, a water body that holds a deep cell, the foam is animated: it cycles through 8 frames, each cell starting at its own frame, so the shore never pulses all at once. Where every water cell beside a shore cell belongs to still water, a body with no deep cell such as an enclosed lagoon, the cell gets a still piece instead: a thin wet line on the same edge that does not move.

#### Scenario: Edges and corners
- **GIVEN** three land cells: one with water only on its three southern neighbours, one with water only at its south-east diagonal, and one with land only to its north, north-west and west
- **WHEN** the shoreline overlay is built
- **THEN** the first gets a straight foam edge on its south side, the second a concave foam corner at its south-east, the third a convex foam corner facing south-east, and no water cell gets foam

#### Scenario: Foam meets the sand
- **GIVEN** the straight sand edge tile and the straight foam edge on the same cell
- **WHEN** they are drawn
- **THEN** the foam starts on the row where the sand ends, with no gap and no second foam line

#### Scenario: Corner foam is no heavier than a straight run
- **GIVEN** the foam of every corner and diagonal tile, in every frame
- **WHEN** the white pixels in each 8×8 patch of a frame are counted
- **THEN** no patch is whiter than the whitest patch of a straight edge's foam, an inner corner's patches are at most half white and an outer corner's about half
- **AND** where the shore turns the foam fades from its second step out, and the straight edges' foam is unchanged

#### Scenario: A still lagoon has a still edge
- **GIVEN** the coast cay built for one offline player, and its brackish lagoon found from the layout as a water body with no deep cell
- **WHEN** the shoreline overlay is built
- **THEN** every shore cell whose water neighbours all lie in the lagoon gets the still piece, whose frames are all the same, and every shore cell beside the open sea keeps the animated foam
- **AND** the number of shore cells on each island is unchanged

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

### Requirement: Seeded cosmetic variants
Decorative variants (sand speckles, shell tufts, foam starting frames) SHALL be chosen from a hash of the island layout's id and the cell, never from a random generator the simulation uses, so every peer and every rebuild of the same layout shows the same variants and drawing never shifts a simulation roll.

#### Scenario: Same layout, same variants
- **GIVEN** the sandbar built twice in one process and once on a client
- **WHEN** the variants are compared
- **THEN** every cell has the same variant all three times, and the creature spawner's next roll is the same as with no art built

#### Scenario: Neighbouring cells are not striped
- **GIVEN** a 16×16 block of cells of one layout, each picking one of four variants
- **WHEN** each cell's pick is compared with its north-east neighbour's, and cell (x, y)'s with cell (y, x)'s
- **THEN** fewer than 40% of the cells share their north-east neighbour's pick, and the mirrored pairs do not always share theirs

### Requirement: Player frames and anchor
A player SHALL be drawn from 32×32 frames holding a figure about 16 px wide and 28 px tall, centred on the body's position, with every frame placed on one feet line (the bottom edge of the standing frame's lowest opaque row) 4 px below it, so the walk keeps its bob and the head rises about one tile into the row above. The body's collision shape and position rules do not change. Every peer draws every player this way, and a solo player is drawn the same.

#### Scenario: A solo player standing
- **GIVEN** a solo player standing still at (100, 100)
- **WHEN** their body is drawn
- **THEN** the frame is centred on x 100, its lowest opaque row ends at y 104, every other frame of the sheet is placed at the same offset, and the collision shape is still the 6 px circle at (100, 100)

### Requirement: Player facing
A player SHALL face down, up or sideways (the side frames mirrored for left), chosen on each peer, the host included, from the change of the drawn position over a short window: the larger of the horizontal and vertical motion wins, a tie faces sideways, and a body slower than a small dead zone keeps its last facing. What carries a body is not its step: the wind's push is taken out of the motion first ("The wind is not a walk"), and a body that lies SHALL keep the side it had when it went down until it gets up, whatever pulls it. Facing is never sent over the network. A solo player faces where they move.

#### Scenario: Mostly up
- **GIVEN** a solo player moving 1 tile/s right and 3 tiles/s up
- **WHEN** their body is drawn
- **THEN** they face up

#### Scenario: A teammate stops
- **GIVEN** a client drawing a teammate who walked left and then stopped
- **WHEN** the teammate stands still
- **THEN** the client keeps drawing them facing left, with the side frames mirrored

#### Scenario: A client's intents arrive in bursts
- **GIVEN** a host drawing a client's player whose intents arrive in bursts with gaps of up to 100 ms
- **WHEN** the player walks steadily right
- **THEN** the host draws them facing right throughout, without turning during the gaps

#### Scenario: Pulled by the arm
- **GIVEN** a solo test of a downed body that fell to the right
- **WHEN** it is pulled to the left, up and down
- **THEN** it lies to the right throughout, and turns with its own first step once it is up

### Requirement: Player poses
A player SHALL be drawn in the pose for the state every peer already receives: idle, walk (6 frames), run (6 frames of its own, leaning into the way they go), crouch (also used while crawling), swim (4 frames, an arm forward and then the other) and float (treading water when they hold still), dive, sitting, asleep, downed, dragged (the downed frames, on the side they fell to) and dead. The steps of a walk SHALL keep pace with the body: slower when it moves slower. Every peer picks the same pose from the host's movement, stealth, rest and downed states, and the owning client from its predicted state. A solo player sees their own poses.

#### Scenario: Poses follow the replicated state
- **GIVEN** a host and one client, the client's player swimming
- **WHEN** the client's player dives, surfaces, crouches on the beach and is then downed
- **THEN** both peers draw it in the dive, swim, crouch and downed poses in that order

#### Scenario: Dead is not downed
- **GIVEN** a solo player whose last stand ends in death
- **WHEN** their body is drawn
- **THEN** it shows the dead pose, which has no breathing frame, not the downed pose

#### Scenario: A slow walk steps slowly
- **GIVEN** a solo player dragging a drum at half their walking speed
- **WHEN** they walk
- **THEN** their legs step at half the rate of a free walk

### Requirement: Crouch pose
While crouching, a player SHALL be drawn in the crouch pose at full width with the feet where they were, and the hidden mark sits just above the crouch pose's head anchor, or above the name tag while it shows ("Head anchor"). Teammates see the same pose. A solo player sees their own crouch pose.

#### Scenario: A solo player crouches in brush
- **GIVEN** a solo player standing in brush
- **WHEN** they crouch until hidden
- **THEN** the crouch frames are drawn at their full 32×32 size with the feet line unchanged, and the hidden mark sits just above the crouch head anchor

### Requirement: Swimmers at the water line
A swimming or floating player in water too deep to stand in SHALL be drawn sunk so the water line lies on the feet line, with the rows above it at full opacity and the rows below it not drawn, an animated ripple ring (a dashed light oval wider than the shoulders) round the body at the line, and no drop shadow; a moving swimmer's arms reach over the water in turn, and one who holds still treads water in place, but for one who keeps up with a vessel ("A swimmer keeps up with the vessel"); a diving player SHALL duck under the line and then show only a small ripple ring where they are. In the shallows off a beach the figure stands ("Wading"). A solo swimmer looks the same, and teammates see the same ring.

#### Scenario: Swim and dive
- **GIVEN** a solo player swimming in deep water
- **WHEN** they swim, then dive
- **THEN** while swimming only their upper body is drawn, the ripple ring marks the line and no shadow is drawn; while diving, once they have ducked, only the dive ripple ring is drawn

#### Scenario: The line is a cut, not a painted row
- **GIVEN** a solo player built for one offline player, swimming
- **WHEN** their frame is drawn through the player material
- **THEN** no texel on the water line is turned to the foam colour, every row below the line is clear, and the ring is its own sprite drawn under the body sprite

#### Scenario: A swimmer bobs
- **GIVEN** the composed look of slot 0
- **WHEN** its two swim frames of a facing are compared above the water line
- **THEN** they differ, and the swim head anchor is the same as before

#### Scenario: A solo swimmer's arms
- **GIVEN** a solo player swimming east
- **WHEN** they swim for a second and then stop
- **THEN** one arm and then the other reaches ahead and enters the water, and when they stop they tread water where they are

### Requirement: Layered player look
The player SHALL be drawn from layers on one frame grid, back to front: body (its skin-tone row), outfit, hair and one signature item, all from a `PlayerLookData` resource of part ids, so a new hair, outfit or item is data and never a script edit. A part SHALL have a frame for every pose it shows in, or it is not offered. This pass ships four looks, one per look slot, picked by the slot alone on every peer for whoever picked none of their own ("A picked look"), but for a hair somebody aboard already has (coop-networking "Nobody is dealt a friend's hair"); a solo player who picked none draws slot 0's look.

#### Scenario: A look built from parts
- **GIVEN** a solo offline game whose look is skin row 2, hair 0, the default outfit and no item
- **WHEN** the player walks, crouches, swims and is downed
- **THEN** every drawn frame stacks those layers with matching poses, and changing the look's hair id in data changes only the hair layer

#### Scenario: Four slots, four looks
- **GIVEN** a host and three clients in look slots 0 to 3, none of whom picked a look
- **WHEN** each peer draws the four players
- **THEN** slots 0 and 2 show the man's body and slots 1 and 3 the woman's, the four hairs differ, every peer draws a given slot with the same parts, and no look data beyond the slot is sent

### Requirement: Player look slots
When a player body spawns, the host SHALL give it the lowest look slot (0–3) that no other body holds, one that waits for nobody who is away while there is one (coop-networking "Each friend keeps their place"), and send it with the spawn, so every peer and every late joiner draws the same slot; if all four are held (a dropped body still waiting out its 90 s), it takes the lowest slot a dropped body holds. A rejoiner who reclaims their body keeps its slot; a removed player's slot waits for them while there is another. A rematch keeps each player's slot ("Look slots in a rematch"), and whoever comes from the lobby, comes back to a run they were in or has played with this host before has their own slot while no other body holds it and, for a friend of another evening, nobody of this party who is away had it (coop-networking "Each friend keeps their place" and "Whoever comes back looks the same"). A solo player is slot 0. The slot changes only drawing.

#### Scenario: Join, removal and a new joiner
- **GIVEN** a host in slot 0 and two clients who joined in that order and got slots 1 and 2
- **WHEN** the first client is removed and a third client joins
- **THEN** the third client gets slot 3 and the second client keeps slot 2, and a fourth gets the freed slot 1

#### Scenario: A joiner while a dropped body waits
- **GIVEN** four players in slots 0 to 3
- **WHEN** the client in slot 2 drops and a new client joins within 90 s
- **THEN** the new client gets slot 2 while the dropped body is still drawn in slot 2, and no other body changes slot

#### Scenario: A rejoin keeps the slot
- **GIVEN** a client in slot 1 who drops and rejoins within the downed window
- **WHEN** they reclaim their body
- **THEN** it is still drawn in slot 1 on every peer

#### Scenario: Solo
- **WHEN** a solo player starts a run offline
- **THEN** their body is slot 0

### Requirement: Clothing colours
Each look slot SHALL recolour only the clothing ramp of the player frames to its own ramp of the master palette; skin, hair and outlines keep their colours. The four slots' mid tones SHALL differ in hue and in brightness (a contrast ratio of at least 1.3:1 between any two) so teammates read apart with red-green colour blindness. The recolour keeps the day and night tint and holds while swimming. A solo player wears slot 0's colours (azul).

#### Scenario: Night tint still applies
- **GIVEN** a solo player in slot 0 at night
- **WHEN** their body is drawn
- **THEN** its clothing shows slot 0's ramp darkened by the same night tint as the sand around them

#### Scenario: A swimmer keeps its colours
- **GIVEN** a solo player in slot 0 swimming
- **WHEN** their body is drawn
- **THEN** the clothing above the water line shows slot 0's ramp, never the key ramp

#### Scenario: Four slots read apart
- **WHEN** the four slot ramps are compared
- **THEN** every pair of mid tones differs in hue and has a contrast ratio of at least 1.3:1

### Requirement: Head anchor
Each player pose SHALL have a head anchor, the point just above the top of the head. The teammate name tag SHALL sit on it, and the hidden mark, the interact prompt and the quick-chat speech bubble over a player stack upward from just above it, or from above the name tag while it shows, in that order, so none overlaps another and all follow the head as it crouches, swims, dives or lies downed. A solo player has no name tag and no quick chat; their own marks use the same anchor.

#### Scenario: The tag follows a crouch into brush
- **GIVEN** a client drawing a hurt teammate standing on brush, so the name tag shows on the standing anchor
- **WHEN** the teammate crouches until hidden
- **THEN** the name tag moves down to the crouch anchor and the hidden mark stays just above the tag

#### Scenario: A solo player's mark
- **GIVEN** a solo player crouching in brush until hidden
- **WHEN** the HUD draws their mark
- **THEN** it sits just above the crouch anchor and no name tag is drawn

#### Scenario: The prompt over a downed teammate
- **GIVEN** a co-op player within reach of a downed teammate whose name tag shows
- **WHEN** the interact prompt is drawn
- **THEN** the tag sits on the teammate's downed head anchor and the prompt just above the tag, overlapping it nowhere

### Requirement: Creature frames from data
A creature SHALL be drawn from its data's sprite frames, playing the animation named after its current behaviour state in lower case (such as `circle`, `swoop` or `pinch`), else `move` while it moves, else `idle`; side-on frames are mirrored while it faces left. A one-shot in the art data may show a state left within a tick. A new creature whose frames are named after its states is drawn with no script edited. Clients draw from the synced state and facing.

#### Scenario: State names pick the animation
- **GIVEN** a reef shark whose frames have `patrol`, `circle`, `strike` and `move` and no `retreat`, and whose art data plays `strike` once on entering `retreat`
- **WHEN** it circles, strikes and then retreats while moving
- **THEN** it plays `circle`, then `strike` once as it turns away, then `move`

#### Scenario: A new creature needs no script
- **GIVEN** a valid creature file `tiburon_prueba` with behaviour `patrol_circle_strike` and frames named `patrol` and `circle`
- **WHEN** it is spawned on the host and drawn on a client
- **THEN** both peers play `patrol` and then `circle` with no script added or edited

### Requirement: Creature motion on every peer
A creature SHALL count as moving while its drawn position changed within the last 0.15 s, so a moving creature plays one steady animation on the host and on clients alike, a late state of the host's included. A solo player sees the same.

#### Scenario: A client's crab scuttles steadily
- **GIVEN** a client whose drawing of a walking crab stands still for 0.1 s at a time, waiting for a late state
- **WHEN** it draws 60 frames a second for 1 s
- **THEN** the crab plays `move` on every frame, and `idle` once 0.15 s pass with no new position

### Requirement: Facing variants for creatures
When a creature's frames have facing variants of an animation (`<name>_down`, `<name>_up`, `<name>_side`), the variant for its synced facing SHALL play, the larger of the horizontal and vertical facing winning; side variants are mirrored while it faces left. Frames without variants play as they are.

#### Scenario: A gull flying north
- **GIVEN** a test creature with the seagull's behaviour whose frames have `swoop_down`, `swoop_up` and `swoop_side`
- **WHEN** it swoops facing mostly up
- **THEN** it plays `swoop_up`, and so does the shipped seagull, whose flight frames have `swoop_*`, `flee_*` and `return_*` facings, while frames with only `idle_*` and `move_*` play `move_up`

### Requirement: The sandbar's creatures
The reef shark SHALL be drawn as a dorsal fin above the surface over its body seen dark through the water below the line, the crossing's passing shark too; the land crab as a side-on crab that scuttles and raises its claws when it steals or pinches; the seagull standing in its nest palm's crown while perched, and flying, with its shadow on the ground below it, while it swoops, flees or returns. The same holds with exactly 1 player.

#### Scenario: A solo player meets all three
- **GIVEN** a solo sandbar run with a swimmer near the shark, a crab at night and a gull by day
- **WHEN** the shark circles, the crab pinches and the gull swoops
- **THEN** the shark shows its fin above the water and its body as a dark shape under it, the crab raises its claws, and the gull flies with its shadow below it on the ground

#### Scenario: A perched gull sits in the crown
- **GIVEN** a host and a client, a gull perched on its nest palm
- **WHEN** both draw it
- **THEN** on both peers it stands on the crown's nest point, drawn over the crown, with no shadow of its own on the sand

#### Scenario: The crossing's shark
- **GIVEN** a solo raft crossing whose shark pass comes
- **WHEN** the shark passes beside the raft
- **THEN** it is drawn as its fin over the crossing sea, playing the same animation on the host and on any client

### Requirement: Item icons
Every item SHALL have a 16×16 icon with the item inside the 14×14 box one pixel in from each edge, and no two items' icons SHALL share a silhouette. The same icon is drawn on the ground, raised 3 px above its position (5 px for an item under 8 px tall) with a small shadow, and in the inventory strip. A pick-up that another capability conceals (secret-cay) draws no icon while concealed. A solo player sees the same icons.

#### Scenario: A coconut on the beach
- **GIVEN** a solo player near a coconut pick-up
- **WHEN** they look at it and then pick it up
- **THEN** the coconut icon is drawn raised above the pick-up's position (3 px, or 5 px if it is under 8 px tall) with a shadow, and then in the player's inventory strip slot

#### Scenario: Two items with one silhouette
- **GIVEN** two item icons whose opaque pixels are the same shape
- **WHEN** the icon check runs
- **THEN** it fails and names both items

#### Scenario: A concealed pick-up
- **GIVEN** a pick-up whose look is marked concealed
- **WHEN** it is drawn
- **THEN** neither its icon nor its shadow is drawn, and both return once the mark is cleared

### Requirement: Art coverage
Every item in the content folders SHALL have an icon, and every creature that is not a weather or crossing boss proxy SHALL have sprite frames with an `idle` animation or a full set of `idle_down`, `idle_up` and `idle_side`; content without its art fails the art check, named by file. Adding the art is part of adding the content and never needs a script edit.

#### Scenario: An item without an icon
- **GIVEN** a new valid item file with no icon
- **WHEN** the art check runs
- **THEN** it fails and names the file

#### Scenario: A boss proxy needs no frames
- **GIVEN** a weather boss proxy creature with no sprite frames
- **WHEN** the art check runs
- **THEN** it passes for that file

#### Scenario: Facing variants count as idle
- **GIVEN** the seagull, whose frames have `idle_down`, `idle_up` and `idle_side` and no plain `idle`
- **WHEN** the art check runs
- **THEN** it passes for that file, while a creature with only `idle_side` fails

### Requirement: Palms
A palm SHALL be drawn with its trunk base at its position and its crown rising over the rows above it, showing as many coconuts as it holds up to three, each one told from the others and from the trunk, and with a gull nest in its crown when the island layout lists it as a nest palm. The coconuts shown on a peer follow the count that peer holds. A solo player sees each climb take a coconut off the palm.

#### Scenario: A solo climb
- **GIVEN** a solo player under a nest palm holding 2 coconuts
- **WHEN** they climb it once
- **THEN** the palm shows its nest and 1 coconut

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

### Requirement: Camp structures
The workbench, the fire, the rain catcher and the island signs SHALL each be drawn from their own sprites, their look following the state that peer holds: the fire a flickering flame while lit and embers once out; the rain catcher with water showing while it holds at least one cup. The lagoon's drink spots draw nothing of their own: the brackish water shows where to drink. A solo player sees the fire they built light up.

#### Scenario: A solo fire
- **GIVEN** a solo player who finishes building a fire
- **WHEN** it lights and later burns out
- **THEN** it shows the flickering flame and then the embers

### Requirement: Raft site and raft
The raft build site SHALL show its stage: until half its work, a rope round four stakes with the raft drawn in the sand inside it, a place for each thing it asks for (two tubes, six boards, three ropes), and in those places as many of each thing as have been put in, no more and no fewer (a party's raft asks for more: its first places hold two, one on top of the other, each filled before the next is begun, so an empty place always says that something is missing), each of them there once it has flown in ("What is put in goes out of the hands"), wobbling with the work like the rest of the site, a rope and a tube in the colours they have in the hand; then a half-built frame, which lands under a puff of dust as a finished build does on every peer that saw the stage before it; once built, the raft replaces it. The raft SHALL be one 96×64 sprite set, a home-made balsa of inner tubes, drums, planks and a door under two poles, used on the beach, a beached raft included, and as the crossing deck: whole above 66 integrity, worn from 66, breaking from 33; at 0 the deck is gone from the crossing at once and what is drawn is the raft going down ("A broken vessel goes down in stages"). On the beach, the site's frames and the raft are drawn shifted toward the land beside the site by an art-data offset, so the hull rests on the sand, and the half-built frame and the raft have a wide soft shadow under the hull while the marked site and its materials have none, and a shadow is under its thing in the first frame in which it shows, whatever the work shakes then; the structure itself, its interaction and the crossing deck do not move. On a crossing the deck's picture rides the sea ("The vessel rides the sea"); the deck itself stays on its rect. With exactly 1 player the same stages show.

#### Scenario: A solo build
- **GIVEN** a solo player at the empty raft site
- **WHEN** they deposit every material, work half the build and then finish it
- **THEN** the site shows the outline, then the materials, then the half-built frame, and then the whole raft in its place

#### Scenario: Solo, what is still missing
- **GIVEN** exactly one player offline who has put one tube, four boards and one rope in the site
- **WHEN** they come back to it
- **THEN** they see one tube, four boards and one coil of rope in it, and the places of the other tube, two boards and two ropes scratched in the sand

#### Scenario: Two players, six boards are not all
- **GIVEN** a party of two, whose raft asks for eight boards and four ropes, with six boards, two tubes and three ropes in the site
- **WHEN** either of them looks at it
- **THEN** the places of two boards and one rope are still empty, and they fill with the last of each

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

#### Scenario: Solo, half way
- **GIVEN** a solo player working the raft's site, a stroke short of half its work
- **WHEN** the work passes half
- **THEN** the half-built raft stands there in a ring of dust as wide as it is, squashed and springing back in its place, with its shadow under it from its first frame

#### Scenario: Half built before you came
- **GIVEN** a raft's site past half its work
- **WHEN** a client joins
- **THEN** the half-built raft is there with no puff

### Requirement: Crossing look
The crossing SHALL draw the same sea in its deep-water step, scrolling with the crossing's own scroll and sliding sideways, in whole pixels, as the vessel is rowed or drifts, under everything in the crossing; the raft deck by its integrity, above the sea and under every rider; and riders in the water cut at the water line. A swimmer north of a drawn deck's or board's top edge, within its span, SHALL be drawn under that deck, so only their head shows above the planks; a swimmer beside it or south of it is drawn over it. A client and a late joiner draw it from the crossing state they already receive. A solo crossing looks the same.

#### Scenario: A solo raft crossing
- **GIVEN** a solo player who launched the raft
- **WHEN** the crossing runs and a squall throws them in
- **THEN** the open sea scrolls with the crossing, the deck shows the raft at its integrity, and the player is drawn over the sea, cut at the water line beside it

#### Scenario: Riders and the shark over the sea and the deck
- **GIVEN** a host and a client in a raft crossing with one rider aboard, one thrown in and the shark passing that swimmer
- **WHEN** both draw the crossing
- **THEN** on both peers the rider aboard is drawn over the deck, and the swimmer and the shark over the sea

#### Scenario: A solo swimmer north of the deck
- **GIVEN** a 1-player raft crossing, offline, whose player swims 1 px north of the deck's top edge, within its span
- **WHEN** the crossing is drawn
- **THEN** the player is drawn after the sea and before the deck, and once they swim to 1 px east of the deck, or climb aboard, they are drawn after it again

#### Scenario: A lone rower sees the sea slide
- **GIVEN** one offline player on a raft who rows east for a second
- **WHEN** the crossing is drawn
- **THEN** the sea and its crests have gone west by as many whole pixels as the vessel went east, as have the rocks on it

### Requirement: Draw order by foot position
Players, creatures, pick-ups, palms and structures SHALL be drawn in order of their foot position, lower on screen in front, without moving any node in the scene tree, while terrain, water, foam and decals stay beneath them. A palm crown or a lean-to roof therefore covers a player standing behind it and not one in front. Whoever is dragged is drawn under whoever and whatever stands there while the rope is on them ("What is dragged has weight"). A solo player is sorted the same.

#### Scenario: Behind and in front of a palm
- **GIVEN** a solo player one tile north of a palm
- **WHEN** they walk to one tile south of it
- **THEN** the crown is drawn over them at first and under them after, and no node changed its parent

### Requirement: Drop shadows
Every player, creature and pick-up on land or in the air SHALL have a soft dark ellipse at its feet, sized to it, drawn over the ground and under every actor; a flying creature's shadow lies on the ground below it, and swimmers, divers, the shark fin, a gull perched in a crown, what lies flat (the boa, the fire ants, the urchins, the crab nest) and a swarm of sand flies or mosquitoes have none. A pick-up that another capability conceals (secret-cay) has no shadow while concealed. A solo player has a shadow.

#### Scenario: Shadows on the sandbar
- **GIVEN** a solo player on the beach, a crab and a flying gull
- **WHEN** they are drawn
- **THEN** each has a shadow under it on the sand, the gull's on the ground below its body, and a swimming player has none

### Requirement: Actors stand out from the ground
Every player, creature and item frame SHALL stand out from each ground it can be on. On land (sand, dune, brush) its closed outline does it: every outline colour SHALL reach a contrast ratio of at least 3:1 with each land ground's mean colour. On water (shallows, deep), where most outline colours do not, a swimmer's frames (counting their ripple) and the fin's SHALL reach 3:1 with the better of their outline ring and their mean colour. The threshold is art tuning data.

#### Scenario: An outline colour that blends in
- **GIVEN** an outline set holding a colour under 3:1 against the brush ground
- **WHEN** the palette check runs
- **THEN** it fails and names the colour and the ground

#### Scenario: A fin that blends in
- **GIVEN** a shark frame whose outline ring and mean colour both reach under 3:1 against deep water
- **WHEN** the contrast check runs
- **THEN** it fails and names the frame and the ground

### Requirement: Frame budget
No actor or structure animation SHALL have more than 6 unique frames per facing or play faster than 12 frames per second; a creature animation SHALL have at most 4 unique frames, and a character's drawn frames at most 48 unique 32×32 frames in all. The body gestures ("Body gestures") are made from those frames, not drawn, and are counted apart, each within the 6 frames and the 12 frames per second. Longer holds repeat frames instead of drawing new ones. Terrain, sea and foam overlays, such as the 8-frame shoreline, are not actor animations and are exempt.

#### Scenario: Too many frames
- **GIVEN** a creature animation with 5 unique frames
- **WHEN** the frame-budget check runs
- **THEN** it fails and names the creature and the animation

#### Scenario: Gestures inside the budget
- **GIVEN** the tracked gestures
- **WHEN** their frames and speeds are read
- **THEN** none has more than 6 frames in a facing or plays faster than 12 frames per second

### Requirement: Drawing never changes the simulation
Art SHALL only read state: no art node writes a synced or simulated value, art adds no replicated property (the player's synchronizer lists the same property paths with every art node present or freed), and a scripted host run on the sandbar gives the same positions, meters, inventories and creature states with the art present or stripped. A solo run is checked the same way.

#### Scenario: Same run with and without art
- **GIVEN** a solo sandbar run with fixed intents for 600 physics frames
- **WHEN** it runs once with every art node and once with them all removed
- **THEN** the players' positions, meters and inventories and every creature's position and state are equal at every frame, and the player's synchronizer lists the same property paths both times

### Requirement: Look slots in a rematch
In a co-op rematch (coop-networking "Rematch with the same party") the host SHALL give each player still connected the look slot their body had when the run ended, whatever order their join requests come in. A player new to the party gets a slot as coop-networking "Each friend keeps their place" says, never one that is kept for a connected player. The slot of a player who disconnects before the run starts waits for them while there is another free, as does that of whoever left before it. Solo has no rematch: a solo player is slot 0.

#### Scenario: The same looks again
- **GIVEN** a host in slot 0 and clients Papo in slot 2 and Dayana in slot 3, after a player who held slot 1 was removed and Dayana joined
- **WHEN** the host picks "Otra vez", Papo and Dayana answer in that order, and the host starts the run
- **THEN** Papo is drawn in slot 2 and Dayana in slot 3 on every peer

#### Scenario: A newcomer to the rematch
- **GIVEN** a rematch lobby where the host keeps slot 0 and Papo keeps slot 1
- **WHEN** a new client joins the lobby before Papo's join request arrives, and the host starts the run
- **THEN** the newcomer gets slot 2 and Papo keeps slot 1

### Requirement: Firelight at night
A lit fire SHALL cast a warm pool of hard concentric rings, drawn 1:1 with the screen, whose outer edge lies exactly at the fire's company radius from the survival tuning. Its strength follows the sky's darkness: none by day, full at night. It flickers with the flame's frames, never by chance, comes up and dies down in a few hard steps, is weaker while the fire burns low, catches or is beaten down by rain, and holds steady while "Reducir destellos" is on. A fire that is out, and every other structure, casts none. The light only draws. A solo player by their fire sees the same pool.

#### Scenario: A solo player by the fire at night
- **GIVEN** one offline player on the sandbar beside a lit fire, at night in calm weather
- **WHEN** the fire is drawn
- **THEN** its look has a light that is on, whose texture is drawn 1:1, whose outer ring's radius is the company radius in pixels (80 px with today's tuning) and whose energy is above 0 and below 1

#### Scenario: No light by day, none once out
- **GIVEN** one offline player beside a lit fire
- **WHEN** it is day, and later the fire has burnt out at night
- **THEN** by day its light is off, and once it is out its light is off within half a second, while a lit rain catcher or workbench never has one

#### Scenario: The light follows the company radius
- **GIVEN** a survival tuning whose company radius is 6 tiles
- **WHEN** a lit fire is drawn at night
- **THEN** its light's outer ring is 96 px from its centre

#### Scenario: Steady with reduced flashes
- **GIVEN** a lit fire at night and "Reducir destellos" on
- **WHEN** its flame plays every frame of its animation
- **THEN** its light's energy is the same on every frame, while with the setting off it follows the flame's frame

### Requirement: Squall on screen
While a weather whose data names an overlay runs, every peer SHALL draw it over the world view, under the name tags and inside the sky's tint. The squall's overlay is rain: thin diagonal streaks in light palette colours in more than one plane, the far ones short, grey and slower, the near ones long, pale and faster, each sliding down its own slant at 200 px a second or more, and covering together at most a quarter of the view, light then heavy. It comes on over about a second and a half and, when the weather ends, thins out over two and a half before it goes. Where a drop lands, a splash is drawn, placed by a hash, never by chance. A weather's pace data speeds the foam, easing in and out so it never jumps. All of it only draws. A solo player sees the same squall.

#### Scenario: A solo squall
- **GIVEN** one offline player on the sandbar in calm weather
- **WHEN** a squall starts, and 120 s later ends
- **THEN** while it runs a rain overlay is shown inside the tinted world, and the sea's and the foam's pace rise to the squall's; once it ends the rain thins out and is gone within three seconds, and both paces ease back to calm's

#### Scenario: Rain stays thin
- **GIVEN** the rain's tiles, light and heavy, a gust's plane with them
- **WHEN** their opaque pixels are counted
- **THEN** the light planes cover at most 12% of the view and all the planes together at most 25%, every pixel a master palette colour, fully opaque or fully transparent

#### Scenario: The foam speeds up without a jump
- **GIVEN** the island's foam clock in calm weather
- **WHEN** a squall starts and every frame is stepped at 60 frames per second
- **THEN** the foam's clock never advances more than the squall's pace times the frame time in one step, and at the end of the ease it advances at the squall's pace

#### Scenario: Rain on the crossing
- **GIVEN** one offline player on a raft crossing when a squall starts
- **WHEN** the crossing is drawn
- **THEN** the rain overlay covers the crossing's view inside the tint, and the crossing's sea runs at the squall's pace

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

### Requirement: Cover over a crouched body
A player on a scrub cell SHALL be drawn with that cell's bush in front of their body: the brush layer's exact tile at their cell, variant included, drawn over the body sprite at the cell's place and showing only the bush's front rows. On a ground whose tile is opaque (the thicket) the cover SHALL come from that ground's front sheet, the same tile with tall grass below and clear above, so the ground is never drawn over a body. Anything sorted in front of the player still draws over it; off scrub nothing is drawn, nor over a body that stands on a floor or under a roof, where no bush grows. Every peer draws it, and the hidden state and its mark are unchanged. A solo player sees it on themself.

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

#### Scenario: Solo, on the porch
- **GIVEN** one offline player who walks along the edge of a hut's floor, with tufts of the island beside it
- **WHEN** they are drawn
- **THEN** no bush front is drawn over them

### Requirement: The fin stays off the deck
While a crossing shark is warned beside a vessel, circles it, rushes it, strikes it or leaves, every pixel its frames draw above the water line SHALL lie outside each intact deck's and board's rect and inside the crossing's sea, but while it is so far under that it is all but out of sight. The body under the line is drawn under the deck, so the boards hide what passes below them. Art never moves the shark: the rules' own shark, its shoo point and its strike are where and when they were, and the drawn one keeps within reach of that place on the side its pass names. A solo crossing looks the same.

#### Scenario: A solo raft crossing's shark pass
- **GIVEN** a 1-player raft crossing, offline, whose shark pass names the east side
- **WHEN** the shark is drawn on every frame from its warning to its retreat
- **THEN** the box of its frame's drawn pixels above the line, where it is drawn, never overlaps the deck's rect and stays inside the sea's rect, and the rules' shark has not moved for it

#### Scenario: A solo board crossing's shark pass
- **GIVEN** a 1-player board crossing, offline, whose shark pass comes
- **WHEN** the shark is drawn from its warning to its retreat
- **THEN** its drawn box above the line never overlaps any intact board's rect

#### Scenario: Between two boards
- **GIVEN** a board crossing with four boards in a row and a pass at the second
- **WHEN** the shark is drawn
- **THEN** it swims up and down the water between two boards and its box touches neither

### Requirement: The shark reads from every side
The reef shark SHALL be drawn as a fin over a tapered body with a tail that sweeps, with the water line marked by the fin's base and by foam broken into dashes that drift along it, never a solid bar, and SHALL have facing variants of its patrol, circle and move animations: side frames, and heading up and down. No frame's drawn pixels reach more than 16 px from its centre on either side, and the fin keeps its contrast on shallows and deep water. A solo player sees the same shark.

#### Scenario: A solo player sees a shark head north
- **GIVEN** a sandbar built for one offline player, its reef shark patrolling and heading mostly north
- **WHEN** it is drawn
- **THEN** it plays `patrol_up`, the fin edge-on, and when it turns east it plays `patrol_side` unmirrored

#### Scenario: No solid foam bar
- **GIVEN** a shark drawn at its water line
- **WHEN** the foam on the line is read
- **THEN** no dash is longer than 6 px, with a gap between two dashes

### Requirement: Crab frames
The land crab SHALL be drawn narrower than its cell (about 12–13 px of its 16), asymmetric with one big claw, its feet on the cell's bottom row and its shell dark red; it idles on frames 0, 1, 0, 2 at 4–5 fps and scuttles on 4 frames at no more than 12 fps, within the creature frame budget. A solo player sees it.

#### Scenario: A solo player watches a crab
- **GIVEN** a sandbar built for one offline player, with a crab standing still and then walking
- **WHEN** it is drawn
- **THEN** it plays `idle` on 3 unique frames in the order 0, 1, 0, 2 at 4–5 fps and then `move` on 4 frames at no more than 12 fps, and no frame has an opaque pixel in its outer columns

### Requirement: Gull flight frames
A flying gull SHALL be drawn from flight frames wider than its 16 px standing cell, with bent wings whose tips never touch the frame's edge, lifted 14–16 px above its shadow, which stays on the ground. Standing and perched frames keep their cells. A solo player sees the same flight.

#### Scenario: A solo player is swooped
- **GIVEN** a sandbar built for one offline player and a gull that swoops
- **WHEN** it is drawn while swooping
- **THEN** it plays a flight animation for its facing, its frame has no opaque pixel in its outer columns, and its feet are 14–16 px above its shadow on the ground

### Requirement: Lying pose
A downed, dragged or dead player SHALL be drawn lying on their back along the ground: the whole standing figure turned on its side, face and all, as long as it stands tall, with no pixel of it left out. It is made by a pose rule from the walk frame so every look part follows with no hand-drawn lying cell. The figure SHALL bend at the neck a pixel at a time, the head lower than the chest, and its far foot SHALL lie apart from the near one; what rests on the line the feet had is the head. There SHALL be no empty column between the feet and the crown for any body, hair, hat and clothes, and a lying shadow as long as the figure SHALL take the place of the standing one and show along its near side. The downed pose keeps its breath frame, which lifts the chest and not the head, and its eyes open; dead keeps no breath frame and shuts its eyes. Who sleeps on the ground sits with their own pose; a thing made to lie on may draw its sleeper lying. A peer that first sees them already lying draws them to the right. A solo player sees their own lying pose.

#### Scenario: A solo player is downed
- **GIVEN** a sandbar built for one offline player
- **WHEN** the player is downed
- **THEN** their body plays the lying downed frames, wider than tall, the shadow under it is the lying size, not the 12×7 standing size, and it is seen below the figure

#### Scenario: Every look part lies the same way
- **GIVEN** every look part sheet
- **WHEN** the lying rule is applied per layer and the layers are composited
- **THEN** the result equals the rule applied to the composite

#### Scenario: Head and shoulders are one figure
- **GIVEN** every body, with every outfit, hair and hat it is worn with
- **WHEN** their lying cells are drawn over one another
- **THEN** no column between the feet and the crown is empty

#### Scenario: Nobody is a head in the sand
- **GIVEN** a solo player, offline, on the beach, with any of the bodies
- **WHEN** they are downed
- **THEN** every pixel of their standing front picture is in the lying one, their eyes one over the other in a face that lies with the body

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

### Requirement: A palm stands in its dune
A palm cell SHALL be drawn on the dune layer when at least 3 of its 4 orthogonal neighbours are dune or scrub, so the dune round it keeps its corners, and SHALL never be drawn on the brush layer. Walking, climbing and hiding treat the palm's cell as before. A solo player sees the same.

#### Scenario: A palm on the dune's edge
- **GIVEN** the sandbar built for one offline player, whose palm at (24, 42) has dune to its north, west and south and beach all along its east
- **WHEN** its dune tile is picked
- **THEN** the palm's cell is on the dune layer with corner mask 5, and the dune cells beside it keep the corner they lost before

#### Scenario: A palm out on the beach
- **GIVEN** a palm with only one dune neighbour
- **WHEN** the dune and brush layers are built
- **THEN** the palm's cell is on neither, and its sand tile is unchanged

#### Scenario: Enclosed palms are whole dune
- **GIVEN** a handmade layout and every palm in it whose eight neighbours are all dune or scrub
- **WHEN** their dune tiles are picked
- **THEN** each takes the full dune tile, mask 15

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

### Requirement: The rocky point has an edge
Rock SHALL be drawn with a dark 1 px outline, its seam with the sand softened by a ragged edge and small pebble decals, a 1 px lit lip on its north edge, and a low face only where it meets the water, lower and lighter than the cliff's, so it reads as a low rock shelf, never a drop. Pebbles never block or change movement. A solo player sees the same point.

#### Scenario: The rock meets the water
- **GIVEN** the coast cay built for one offline player, and a rock cell from its layout with water to its south
- **WHEN** its tile is picked
- **THEN** it takes the plain shore sheet's rock tile, whose rows above the water hold the face, and the face is shorter and lighter than the cliff's

#### Scenario: The seam is not a ruler
- **GIVEN** every sand cell beside rock on the coast cay
- **WHEN** the decals are built
- **THEN** pebble decals lie on some of them, chosen by the cell's hash, no pebble is larger than 8×6, and no cell's terrain or walkability changes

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

### Requirement: Signs show what they are
An island sign SHALL be drawn by its data's optional look: a dead radio on a crate, two crossed sticks in a sand mound, a piece of wall with a painted word, a hand-painted plate, or, with no look or an unknown one, today's board. A new look is an art data entry with no script edit. The coast cay's radio, its two wall slogans and its crossed sticks use their looks. A solo reader sees the same signs.

#### Scenario: The coast cay's signs, solo
- **GIVEN** the coast cay built for one offline player
- **WHEN** its four signs are drawn
- **THEN** the radio sign shows the radio, the two slogans show the slogan fragment, the crossed-stick sign shows the sticks, and reading any of them opens its note as before

#### Scenario: A sign with no look
- **GIVEN** a layout whose sign has no look
- **WHEN** it is drawn
- **THEN** it shows the board

### Requirement: The hidden cay's scenery is drawn
Each scenery cell of a handmade layout SHALL be drawn from art data keyed by its decor id and its terrain: upright pieces as sprites sorted by foot position with the actors, flat pieces under every actor, and a waterline foot on a piece in the shallows. A decor id with no art still draws its layout colour, so a new decor kind stays a data edit. Nothing drawn reads as a grave or a memorial. A solo player sees the same scene.

#### Scenario: A solo player on the hidden cay
- **GIVEN** the hidden cay built for one offline player
- **WHEN** its scenery is drawn
- **THEN** the embers, the smoking stub with its wisp, the drag mark, the cut line, the post with its waterline foot and Platino on the chest's ledge each show their piece, none as a coloured square, and the post and Platino sort with the player by foot position

#### Scenario: A decor kind with no art
- **GIVEN** a layout with a decor id that has a colour and no art entry
- **WHEN** it is drawn
- **THEN** its cell shows its colour square, with no script edited

### Requirement: Outline colour by family
Characters, creatures, item icons and pick-ups SHALL be outlined in the palette's black, the only outline colour that reaches 3:1 against deep water. Structures and scenery SHALL be outlined in one of the palette's dark tones. The art check reads each sheet's family from its folder and names any file and pixel that breaks the rule.

#### Scenario: A plum-rimmed creature
- **GIVEN** a creature sheet whose edge pixels are the plum outline colour
- **WHEN** the art check runs
- **THEN** it fails and names the file and the pixel, while the same plum edge on a structure passes

#### Scenario: The solo player's look
- **GIVEN** the look of a solo player
- **WHEN** its composed frames are checked
- **THEN** every outline pixel is black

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

### Requirement: The rain catcher shows its tarp
The rain catcher SHALL be drawn with a tarp slung over its barrel in every frame, as tall as a person, the water showing in the tarp's mouth while it holds at least one cup, in the same frame size. A solo player sees the same.

#### Scenario: A solo player's catcher fills
- **GIVEN** a solo player who built a rain catcher
- **WHEN** it is empty and then holds one cup
- **THEN** both frames show the tarp, and the second shows water in its mouth

### Requirement: Shore soldier look
Every peer SHALL draw each shore soldier as a person of the people pack recoloured into an olive uniform, boots and a patrol cap, outlined in black. Three looks tell soldiers apart by skin and build, and each soldier keeps one look, the same on every peer. Soldiers walk and run with the player's own frames, and face the way they move, or the way they look while they stand. Drawing reads the soldier's synced state only. A solo player sees the same soldiers.

#### Scenario: A solo player meets the squad
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the three soldiers walk up the beach
- **THEN** each is drawn as an olive-uniformed figure with a cap, about as tall as the player, in a walk facing its motion, and no two of the three share a look

#### Scenario: A client sees the same soldier
- **GIVEN** a host and a client on the sandbar with a squad ashore
- **WHEN** both peers draw the island
- **THEN** each soldier shows the same look on both peers, and the client draws it from the synced position and state alone

#### Scenario: Outlined like an actor
- **GIVEN** the composed frames of every soldier look
- **WHEN** their edge pixels are read
- **THEN** every edge pixel is the palette's black

### Requirement: Patrol boat and dinghy look
Every peer SHALL draw the patrol boat, while it is in sight, as a launch whose opaque bounds, from the side, are wider and taller than the raft's 64×32 deck, seen from the side and mirrored by its heading, or from an end as "The patrol's boats are seen from the side they show" says, with its searchlight starting at the lamp on a post amidships, so the place its light is measured from is over the middle of its hull. Its dinghy, while out, SHALL show with oars: rowed over the water between the boat and the landing by the squad's three soldiers, in the looks they will have ashore, who sit in it, lying on its keel as it is hauled over dry sand, and lying empty on the landing beach while the squad is ashore, sorted by its own place on the beach. Both are outlined in black.

#### Scenario: The boat is bigger than the raft's deck
- **GIVEN** the boat's side frames and the crossing's 4×2-tile deck
- **WHEN** their opaque bounds are measured
- **THEN** the boat's are wider and taller than the deck in every one of them

#### Scenario: A solo player sees the dinghy land
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the dinghy reaches the landing and the squad steps ashore
- **THEN** the dinghy shows three soldiers rowing on the way in, then is hauled over the sand with its oars in, then lies empty on the landing beach, and a player walking past it sorts in front of or behind it by foot position

#### Scenario: A client sees the dinghy beached
- **GIVEN** a host and a client on the sandbar with a squad ashore
- **WHEN** both peers draw the island
- **THEN** both show the dinghy lying at the same landing cell and the boat docked offshore, and drawing them changes no synced value

### Requirement: Searchlight edge
Every peer SHALL draw the searchlight's cone with a soft rim centred on the true edge of the cells it lights: every lit cell shows the light at half its strength or more, and no light shows beyond the rim's outer half. A solo player sees the same cone.

#### Scenario: Lit cells look lit
- **GIVEN** the cone drawn for the patrol boat's searchlight at night
- **WHEN** each cell the searchlight lights and each cell beyond its rim is read
- **THEN** every lit cell's centre is drawn at half strength or more, and no cell more than the rim's outer half beyond the edge is drawn lit

#### Scenario: A solo player at the edge
- **GIVEN** a solo player at night standing just inside the cone's edge
- **WHEN** the beam holds still on them
- **THEN** light shows on the sand under them and their spot meter fills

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

### Requirement: Crossing leak look
The crossing SHALL draw each open leak as a jet of water rising from a dark crack, at the leak's place, over the deck and under the riders. A leak that opens while the player watches bursts out in three steps, a third of its jet a step; one already open when they came is whole. The jet goes with the planks as they ride. A solo crossing draws the same.

#### Scenario: A solo raft crossing's leak
- **GIVEN** one offline player aboard a raft crossing with an open leak
- **WHEN** it is drawn
- **THEN** a jet rising from a dark crack is drawn at the leak's place, over the deck and under the rider

#### Scenario: A leak opens in front of a lone rider
- **GIVEN** one offline player aboard a raft crossing
- **WHEN** a rock opens a leak
- **THEN** the jet is up by a third, then by two thirds, then whole within a quarter of a second, always on the plank it came from

### Requirement: Crossing hazard frames and drawing only
The hazards' collar and jet frames SHALL step with the crossing's plan clock, so every peer, a late joiner included, draws the same frame at the same moment. The hazards' drawing changes nothing the crossing simulates: a hazard's hit width, lane, timing, warning lead and drain stay the crossing's, and nothing drawn moves a hazard's own lane, place or time: only the picture of a rock or of debris that meets the vessel is held off and led round it ("Blows and what they throw up"). A solo crossing behaves the same.

#### Scenario: The same frames on every peer
- **GIVEN** a host and a client in a raft crossing with a rock on the sea and an open leak
- **WHEN** both draw it at the same plan time
- **THEN** both show the same collar frame and the same jet frame at the same places

#### Scenario: Drawing changes nothing the crossing simulates
- **GIVEN** a solo raft crossing with rocks, debris and a leak
- **WHEN** it runs with the hazards drawn and again with their drawing turned off
- **THEN** the vessel's integrity, the riders' states and every hazard's lane and time are the same in both runs

### Requirement: Drawn creature tells
Every creature SHALL have a `Tell` look in `art_view` that draws, on every peer, from the creature's synced `windup` and state and nothing else. While `windup` is above 0, a creature whose art entry says its body gives the warning shows it with its body: the land crabs raise their claws and open them, an ambusher comes out picture by picture, others crouch, draw back or rise out of the water. From the entry's `mark_from` on, a small mark also stands over its drawn head, going from yellow to red and blinking in the last part, so that a warning a body cannot say alone is still read at once. For any other creature, one that walks on land shows two claws rising over it, going from yellow to red and blinking in the last part, and one that lives in the water shows a fin that rises and then dips; a creature of the air shows no fin. When a warning starts, how long it lasts and what it means are the creature's, never the drawing's. While the creature's state is `GIVE_UP` it shows three dots, one after the other across the data's `give_up_s`, its sprite is paled, and its `give_up_sound_id` plays once if the creature is within half a screen of this peer's player (always, with no session). The tell SHALL never write the creature. One offline player sees all of it.

#### Scenario: Claws before a bite
- **GIVEN** a raid crab whose `windup` is 0.2, then 0.5, then 0.9, then 0
- **WHEN** it is drawn
- **THEN** it stands low, then with its claws up, then with its claws open and lit red now and then, then bites, with nothing floating over it, and the creature's position and `windup` are unchanged

#### Scenario: Solo, a rat that will bite
- **GIVEN** one offline player and a rat whose `windup` starts
- **WHEN** it is drawn
- **THEN** it crouches and a small mark stands over its head from the first frame of the warning, yellow and later red

#### Scenario: Give-up dots and sound
- **GIVEN** a land crab in `GIVE_UP` with a 1 s tell and the sound `crab_quit`
- **WHEN** 0.05 s, 0.45 s and 0.85 s of it are drawn
- **THEN** one, two and three dots show, and the sound was played once

### Requirement: Ambient wildlife scatters before a threat
Islands and crossings SHALL show ambient wildlife from `wildlife_tuning.tres`, drawing only: on an island each kind stands on free cells of its terrains (no pick-up, palm, spawn, bench, site, sign or decor cell; a set gap apart; clear of the landing spawn), on the same cells on every peer; on a crossing the flying kinds go along beside the vessel, each in its own way ("The gulls fly each their own way"). A kind is out only in its day phases. The wildlife SHALL never be a session entity, be synced, block a step, be interacted with or change any meter, inventory or creature.
Each peer SHALL read the threats from the host-synced state: every creature whose data has `scare_radius_tiles`, a patrol boat's dinghy while its squad is out (the boat's radius), a crossing's warned shark fins that were not shooed (the reef shark's radius), a waterspout on the crossing's sea (4 tiles) and a squall's blow, which comes from windward and reaches every one. An animal inside a threat's radius SHALL wait its own short reaction time and then get away along the line from the threat through itself: a flyer lifts and flies out of the picture, a burrower runs and digs in ("Shore animals leave and come back"). It stays gone while a threat reaches its spot and returns after the kind's `return_s` of calm. A player coming close SHALL only make it step or flutter aside, never scatter. Left alone, each animal SHALL stand, look about, do its kind's own beat (peck, lift its claws) and walk a few pixels, in its own time, inside its own tile; every distance to a threat or a player is measured from its spot, not from where it is drawn. A flyer SHALL come and go flying, its shadow left on the ground under it, and a burrower SHALL dig in and out picture by picture, never drawn squashed. When a kind's hours begin or end its animals SHALL come or go each at its own moment, and one whose spot the sea has covered (the king tide, a storm's surge), on each peer by its own ground, SHALL leave within a few seconds and come back once it is dry. One offline player sees the wildlife between them and a threat go off before the threat arrives.

#### Scenario: Solo, the raid comes
- **GIVEN** one offline player on an island with a small sand crab between them and a raid crab that marches at 3 tiles/s and scares 7 tiles
- **WHEN** the raid crab walks toward them
- **THEN** the sand crab runs away from the raid crab and digs in at least 1.5 s before the raid crab reaches its spot

#### Scenario: Only what is inside the radius
- **GIVEN** one offline player's island and a raid crab put down among the wildlife
- **WHEN** a second passes
- **THEN** exactly the animals that are out and within 7 tiles of it have scattered, each away from it; a land crab thief, whose file scares nothing, scatters none

#### Scenario: Solo crossing
- **GIVEN** one offline rider on a raft with a shark pass at 20 s
- **WHEN** the fin is warned
- **THEN** gulls flying beside the raft peel off away from the fin before the pass strikes; no meter and no integrity changed

#### Scenario: A player is not a threat
- **GIVEN** a shore gull and a player who walks up to it
- **WHEN** 2 s pass
- **THEN** the gull stepped aside, did not scatter, and returns to its spot when the player leaves

#### Scenario: Two gulls are never in step
- **GIVEN** one offline player's island with two gulls side by side and nothing near them
- **WHEN** a minute passes
- **THEN** each has stood, looked, pecked and walked at its own moments, and neither one's spot has moved

#### Scenario: The day ends on the shore
- **GIVEN** one offline player watching the shore's gulls at dusk
- **WHEN** their hours end
- **THEN** they lift off one after another and fly out, and none is gone from one frame to the next

#### Scenario: A lone rider's gulls and the storm
- **GIVEN** one offline rider on a raft with its gulls, a waterspout coming down a lane beside them and a squall later
- **WHEN** the spout comes within 4 tiles of a gull, and when the squall blows
- **THEN** that gull goes off away from the spout and the others stay, and the blow sweeps all of them off to leeward

#### Scenario: The sea comes over a gull's sand
- **GIVEN** one offline player on the sandbar on a king-tide run, gulls and small crabs on the open sand
- **WHEN** the king tide comes in
- **THEN** within a few seconds none is seen on the water, and after dusk they come back to the dry sand

### Requirement: Meter idles
A player drawn in the standing pose with nothing else to do SHALL show their worst need with their body, picked on every peer from the meters it already has: Sed, Hambre, Energía and Ánimo under their lines and Calor over its share of the sunstroke level (all in `body_tell_tuning.tres`), the deepest past its line winning. Each need is a gesture of its own, drawn in the look's own skin and clothes from the front, the side and behind: a hand at the throat, a dry swallow and the tongue out; both arms over the belly; the hands on the knees with a heaving back; the forehead wiped and the sweat shaken off; the shoulders down with a sigh. Its frames change slowly, the feet stay where they are, and nothing is drawn beside or over the figure for it. Anything the hands do comes first, and whoever carries a heavy load shows none. A need on show holds for the tuning's time before another replaces it and goes at once when it is met. A body that moves, crouches, swims, is downed, on a last stand or dead shows none. It is drawing only: no meter, position or message changes. Solo, the one player's own body shows it the same way.

#### Scenario: A solo player is parched
- **GIVEN** a solo run, offline, with exactly 1 player standing still
- **WHEN** their Sed falls under the line
- **THEN** their figure holds its throat, and their position and Sed are unchanged

#### Scenario: The worst need wins
- **GIVEN** a standing player under both the Sed and the Hambre lines
- **WHEN** Hambre is further past its line than Sed
- **THEN** the hungry gesture shows, after the hold if the parched one was on show

#### Scenario: Walking hides it
- **GIVEN** a standing player showing a need
- **WHEN** they walk
- **THEN** they walk as anyone does and no need is drawn

#### Scenario: A hungry player eats
- **GIVEN** a solo player showing hunger
- **WHEN** they take a bite that is not enough
- **THEN** the bite is seen, and then the hunger again

#### Scenario: A teammate's need over the network
- **GIVEN** a host and a client
- **WHEN** the host player's Sed falls under the line on the host
- **THEN** the client draws the host player holding their throat, and no message was added for it

### Requirement: The fall
A player drawn on their feet who goes down or dies SHALL fall: for the tuning's fall time their standing frame turns over the feet toward the side they last faced, sliding so that its head comes down where the lying frame has it, at most 2 px off, then the lying frame is drawn and holds still for the tuning's hold. A body first seen lying (by the first word the peer has that it is down, its own or its meters'), one that goes down in the water and one being dragged do not fall, and a downed body that dies does not fall again. Drawing only. Solo, the one player's death falls the same way.

#### Scenario: A solo death falls
- **GIVEN** a solo run, offline, with exactly 1 player on their feet
- **WHEN** they die
- **THEN** the figure turns for the fall time, then the dead frame shows with no turn and lies still for the hold

#### Scenario: A late view does not replay it
- **GIVEN** a teammate already downed
- **WHEN** a peer first draws them
- **THEN** they are drawn lying at once

#### Scenario: Joining while a friend is down
- **GIVEN** a host who lies downed, on the sand or in deep water
- **WHEN** a client joins
- **THEN** the client draws them lying from the first frame, with no fall and no splash

#### Scenario: Solo, the head stays where it fell
- **GIVEN** a solo player, offline, who falls to either side
- **WHEN** the last frame of the fall and the first of the lying figure are compared
- **THEN** the head is at the same place, at most 2 px off

### Requirement: The squall builds on screen
Every scene that tints its world SHALL show the squall's build-up, drawn under the tint from the sky state every peer already has: nothing in a clear sky; a thin blue-grey veil and a few wind streaks while a squall is forecast; through the warning the veil and the wind growing in the tuning's whole steps, never falling back, each step crossing the view from the east as the lobed edge of a cloud's shadow, with a light rain near its end; while the squall falls its own tint and rain, the veil and the light rain giving way as those come on, with the wind at its most; and after it ends, on a screen that saw it fall, the veil and a light rain stepping back out to nothing over the tuning's time. A screen that did not see the squall fall, and a warning that comes to nothing, show no passing. Every number is in `storm_ramp.tres`. It only draws: the sky, its tint and the simulation are never changed, and nothing is sent. One offline player sees all of it.

#### Scenario: Build, blow and back out
- **GIVEN** one offline player's screen in a clear sky
- **WHEN** a squall is forecast, then warned, then nearly due, then falls, then ends
- **THEN** the overlay is nothing, then a thin veil with wind and no rain, then a darker veil, then darker still with a light rain, then no veil once the squall's own tint and rain are on, then a lingering veil and light rain that are gone after the passing time

#### Scenario: Whole steps
- **GIVEN** the shipped tuning
- **WHEN** the warning runs from start to end
- **THEN** the strength takes exactly the tuning's number of values, each higher than the last

#### Scenario: The sky is untouched
- **GIVEN** the overlay stepped through a whole squall
- **WHEN** the sky's state and tint are read
- **THEN** they are what the weather alone made them

### Requirement: Shelter thins the storm
While the viewed player's cell is under what keeps the rain off (a roof, a house, a canopy, the raft's toldo; not a palm, the mangrove, a dug pit or a car's bare chassis), everything the build-up overlay draws and the squall's own rain SHALL be drawn at the tuning's share of themselves, reached over the tuning's ease time, and return to whole when the player steps out. With "Reducir destellos" on, no wind streak is drawn and the thinning is immediate. Drawing only.

#### Scenario: Under the hut
- **GIVEN** one offline player in a squall
- **WHEN** they step under cover and then out again
- **THEN** the rain and the wind thin to the tuning's share, and are whole again in the open

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on, in a squall
- **WHEN** the overlay is drawn and the player steps under cover
- **THEN** no streak is drawn and the thinning is at once

### Requirement: Work lands visibly
While a thing is being worked, each peer SHALL land a tick on it soon after the work starts and then on a steady beat, from state that peer already holds: a player's timed hold where holds are run (solo and the host, for every player), the peer's own timed hold as its prompt times it, a craft at a bench, and a build or raft job whose shared progress is rising, whoever works it. A tick SHALL shift the drawing of the worked thing by at most two pixels and put it back within the tuning's wobble time, SHALL throw four to six small chips in the colours of the work's material ("Work leaves its chips"), and SHALL play the material's tick sound, where it has one, from the side the work is on, quieter with distance. A row MAY give a phrase of sounds instead, taken one a tick from the start of the work and from the top again (a build and a raft job: knocked, sawn and nailed by turns, never one sound more than four times running). The material SHALL be the tuning row that lists the work's prompt id; work no row lists SHALL show nothing. The camera SHALL NOT move. A client SHALL also land a teammate's timed hold, and any player's craft at a bench, its own included, from the state the host sends for that player (coop-networking "A teammate's work is shown"): the thing worked is the client's own interactable standing within 4 px of the sent place, and the material is the row for the sent prompt id. This SHALL work the same with exactly one player, offline.

#### Scenario: A take-down, solo
- **GIVEN** one offline player holding interact on a rain catcher's take-down point
- **WHEN** the hold has lasted the first-tick time
- **THEN** the catcher's sprites shift by a pixel and return, four to six chips in wood colours fly, and the wood tick is heard

#### Scenario: A build somebody else works
- **GIVEN** a peer on which nobody holds anything and a build site whose shared progress is rising
- **WHEN** the progress has risen for the first-tick time
- **THEN** the site ticks in wood on that peer, and stops ticking once the progress has stopped for the tuning's linger

#### Scenario: Not labour
- **GIVEN** a player holding interact on something whose prompt id no material lists (taking water, talking, a rite)
- **WHEN** the hold runs
- **THEN** nothing wobbles, no chip flies and no tick is heard

#### Scenario: The camera
- **GIVEN** any tick
- **WHEN** it lands
- **THEN** the player's camera has not moved

#### Scenario: A teammate's take-down on a client
- **GIVEN** a host and a client, and the host's player holding interact on a rain catcher's take-down point
- **WHEN** the client has the host's state and the first-tick time has passed
- **THEN** the client's copy of the catcher ticks in wood

#### Scenario: Solo, a long build
- **GIVEN** one offline player who builds for thirty ticks
- **WHEN** the ticks land
- **THEN** at least three different sounds are heard, and none more than four times in a row

### Requirement: A joiner sees no old work land
A peer SHALL land no tick for build progress made before it held that build's state. A client SHALL read a synced build or raft job's progress for its work tells only once the host's state for that site has reached it, and the first progress it reads SHALL only seed. The host and a solo player hold every site's state. This SHALL work the same with exactly one player, offline.

#### Scenario: A joiner whose view runs before the site's state
- **GIVEN** a host whose fire site is half built and nobody working it, and a client joining whose work tells already run
- **WHEN** the site's copy spawns on the client at 0 and the host's state then brings it to half
- **THEN** no tick lands, no chip flies and no tick is heard on the client, and once the host's player works the site again the client's copy ticks in wood

### Requirement: Work tells respect Reducir destellos
With "Reducir destellos" on, a tick SHALL NOT move the thing worked and SHALL NOT throw chips; whoever works it still strikes with it, for nothing flashes in that; its sound SHALL still play.

#### Scenario: Reduced
- **GIVEN** "Reducir destellos" on and a player holding a take-down
- **WHEN** ticks land
- **THEN** the structure's sprites stay where they are, no chip is in the air and each tick is heard

### Requirement: Work tells never change the simulation
The work tells SHALL read only state the peer already holds, SHALL write nothing to the session, its players, structures, sites or interactables, SHALL add no synced property and no RPC, and SHALL draw their random numbers from their own generator. The only nodes they move SHALL be drawing sprites, which they put back.

#### Scenario: Same run with and without them
- **GIVEN** the same solo run stepped twice with the same intents, once with the work tells and once without
- **WHEN** every frame's player, meters, inventory, synced state, creatures, structures, sites, pick-ups and sky are compared
- **THEN** they are equal on every frame

### Requirement: Wreck sighting look
The lancha varada of the wreck-repair route SHALL be drawn at its sighting from its own sheet: half sunk until bailed, bailed with holes in its side while its care steps go in, mended with plank patches once it takes riders, and nothing once gone. Each look SHALL bob over two frames the size of the fishing boat's and float by its own water line. Drawing only: each peer draws the care stage it holds. The same holds with exactly 1 player.

#### Scenario: A lone player watches the wreck mended
- **GIVEN** exactly one player, offline, and the lancha varada's sighting
- **WHEN** it is bailed, then given every care step, then sailed
- **THEN** its look plays sunk, then bailed, then mended, then hides

### Requirement: Route frames by data
A route's own sighting frames and its own deck at sea SHALL be named by route id in the art data, so adding one never needs a script change. Every other route SHALL keep its vessel's frames and deck.

#### Scenario: Other routes keep their vessel's look
- **GIVEN** the fishing boat route
- **WHEN** its sighting and its crossing are drawn
- **THEN** they use the fishing boat's frames and the boat deck

### Requirement: Launch deck at sea
The wreck-repair crossing SHALL draw the mended launch's own deck (the boat deck with its plank patches) in place of the fishing boat's, by the same three integrity frames.

#### Scenario: The mended launch at sea
- **GIVEN** a 1-player wreck-repair crossing at full integrity
- **WHEN** its deck is drawn
- **THEN** it shows the launch deck's whole frame

### Requirement: The solar still is drawn from frames
The solar still SHALL be drawn from a sheet of its own, built from a hand source by the structure builder and outlined in the structures' dark tones, with one still frame per look: `empty`, `one` and `two` by the cups waiting in it (any more than two show `two`), and `empty_drip` and `one_drip` while it counts sun with room for a cup. The frame stands on the still's ground line on whole pixels. Drawing never changes the still's cups or its count of sun, and the same holds with exactly 1 player, offline.

#### Scenario: A still through a sunny day
- **GIVEN** a still set in the sun with no cups
- **WHEN** it counts sun, holds one cup and counts on, then holds two
- **THEN** it draws `empty_drip`, `one_drip` and `two`, each a frame of its own sheet

#### Scenario: Night over a still with a cup in it
- **GIVEN** a still holding one cup
- **WHEN** the night comes and it stops counting
- **THEN** it draws `one`

#### Scenario: A solo player's still
- **GIVEN** a single offline player's still that has counted 160 s of sun
- **WHEN** it is drawn
- **THEN** it draws `one_drip` from its sheet, and its cups and its count of sun are what they were

### Requirement: Every companion reads as themselves
Each of the nine companions SHALL wear a head part of their own, worn by no other look and not offered in the lobby, shown in every frame drawn of them (standing, portrait, seated, swimming, downed, dead). Each companion's clothing SHALL read apart from the four player slots, the soldiers' uniform and every other companion. No head carries an ethnic marker or an emblem. Drawing only: no rule changes.

#### Scenario: Yunior on his cay, solo
- **GIVEN** one offline player on the coast cay where Yunior hides
- **WHEN** his figure is drawn and the player talks to him
- **THEN** the figure shows every pixel of his own head part, and the talk panel's portrait is the same frame

#### Scenario: No companion wears the soldiers' cap
- **WHEN** Yusnavy and Tomás are drawn in any pose
- **THEN** each shows his own head part, and at least half of the pixels it draws differ from every soldier's and every player slot's frame in that pose

#### Scenario: Six heads apart from the other companions
- **WHEN** any of Yusnavy, Tania, Marisol, Alfredo, Tomás or Yunior is drawn in a pose
- **THEN** at least half of the pixels of their head part differ from each other companion's frame in that pose

#### Scenario: Nine companions apart from the slots
- **WHEN** a companion's clothing ramp is compared with the four slot ramps, the soldiers' uniform and the other eight companions' ramps
- **THEN** its highlight and base are no slot or uniform colour, and its base differs from every slot's mid tone and every other companion's base by at least 30° of hue or a contrast ratio of at least 1.3:1

#### Scenario: The recipe rebuilds the six heads
- **WHEN** the companions tool runs from its recipe with no pack present
- **THEN** it writes the six tracked head parts byte for byte

### Requirement: Yunior is drawn as a boy
Yunior SHALL be drawn on a boy's figure: his head 3 px lower than a grown figure's in the walk and swim frames, over the same feet and footprint, shorter in every pose, with every made cell following the boy's pose rules. Each look part SHALL name the figure it is drawn for, and a part drawn for another figure than its body's SHALL be reported. No other look and no lobby choice wears the boy's parts. Drawing only.

#### Scenario: Yunior on his cay, solo
- **GIVEN** one offline player on the coast cay where Yunior hides
- **WHEN** his figure is drawn and the player talks to him
- **THEN** his frame is drawn on the boy's body, its head 3 px lower than the grown body's over the same feet, and the talk panel's portrait is the same frame

#### Scenario: Every pose by the boy's rules
- **WHEN** a part drawn for the boy's figure is built or checked
- **THEN** each crouch, swim, downed and dead cell equals its walk cell under the boy's rules, and the grown rules give a different sheet

#### Scenario: The boy is the grown figure shrunk
- **WHEN** a boy part is compared with the grown part it comes from
- **THEN** each walk frame is the grown frame with three torso rows taken out, one row higher on a raised frame, and its feet rows are unchanged

#### Scenario: A part on the wrong figure
- **WHEN** a look puts a grown part on the boy's body, or a boy part on a grown body
- **THEN** the composed look lists the mismatch among its fallbacks

#### Scenario: The recipe rebuilds the boy
- **WHEN** the companions tool runs from its recipe with no pack present
- **THEN** it writes the boy's body, his outfit and his head byte for byte

### Requirement: Marisol is drawn seven months pregnant
Marisol SHALL be drawn on a panza figure: the grown woman with a belly laid on every walk frame. In profile it SHALL stand 2 px in front of her waist at rest, never behind a grown woman's front, behind an arm swung in front, and on her lap when seated. From the front her shirt's hem SHALL dip over it, and from behind she is the grown woman. Her parts SHALL name that figure, and no other look or lobby choice wears them. Drawing only.

#### Scenario: Marisol on the sandbar, solo
- **GIVEN** one offline player, and a run whose companion lot stands Marisol under her palm on the sandbar
- **WHEN** her figure is drawn
- **THEN** it is her own look on the panza figure, her shirt's hem dips over the belly from the front, and in profile the belly stands 2 px in front of a grown woman's front

#### Scenario: Only the belly changes
- **WHEN** a panza part is compared with the grown part it comes from
- **THEN** every changed walk pixel is a pixel of the recipe's belly moved by its frame's bob, no pixel of a swung arm changes, and the frames from behind are the grown ones

#### Scenario: Seated
- **WHEN** her crouch cells are drawn
- **THEN** the belly rests on her lap at least 2 px in front of a seated grown woman, and her knees and feet are the grown ones

#### Scenario: A part on the wrong figure
- **WHEN** a look mixes a panza part with a grown part
- **THEN** the composed look lists the mismatch among its fallbacks

#### Scenario: The recipe rebuilds her
- **WHEN** the companions tool runs from its recipe with no pack present
- **THEN** it writes her body, her outfit and her headwrap byte for byte

### Requirement: Ending picture art
The endings' pictures SHALL be drawn from the game's own art: the terrain art for the ground, the structure and creature art for props, the people's composed looks, and these pieces painted in master palette colours at the size of the people beside them, rimmed in the dark tones as scenery: a white plastic chair (18×21, its back at a standing person's shoulder, no wider than the person, its two arms apart from its seat), a public phone under a hood on a post with no maker's mark (24×38, taller than a person, its handset within their reach), a pier of planks between roped posts (48×112, wide enough for two), the cutter's deck from above (336×92, wider than the picture, with no number, flag or insignia), and six small things left on chairs (a dented metal flask, a scratched internet card, a straw hat, the signed baseball, and Yunior's phone dead or charged, 16×16 each with an item icon's black edge). Bare footprints and the coast's lights are drawn by code. A thing left on a chair SHALL lie inside the chair's own outline and leave the top of its back and both arms in sight. The chairs SHALL stand clear of each other, of the party and of the caption written over the picture, and whole inside it, up to ten of them. Each picture is data (`EndingArtData` in `game/assets/art/endings/`): its ground rows and their terrains, its tint, its props and where the people stand. The picture SHALL never change the simulation.

#### Scenario: Every ending has its picture
- **GIVEN** the endings
- **WHEN** their pictures load
- **THEN** each has ground rows of one width whose glyphs all name a terrain, a tint, and a place for the party, and every prop names a texture

#### Scenario: A solo player who lost everybody
- **GIVEN** one offline player who lands alone after losing all nine companions
- **WHEN** Los que llegamos draws its picture
- **THEN** nine chairs stand in a row, every one whole in the picture and clear of the player, each with what its owner left on it where they left something

#### Scenario: The call
- **GIVEN** one offline player at the end of Solo
- **WHEN** the picture is drawn
- **THEN** the phone's hood shows whole above their head, with its handset in sight and close enough to take

### Requirement: A chain's beach look
A chain SHALL be able to name the terrain its beach is drawn as (default: beach). The terrain view draws such a chain's beach cells with that terrain's tiles; the simulation, the island text and the hash keep beach. The rocky key's beach is drawn as shingle. With exactly 1 player nothing differs.

#### Scenario: A stony beach that is still a beach
- **GIVEN** island 4 of `rock_colony` shown for a 1-player run, offline
- **WHEN** its landing cell is drawn and read
- **THEN** the cell is drawn with the shingle tiles, and the terrain under it is beach

### Requirement: Plain kin
Plain terrains SHALL be able to share a kin: on the plain layer a corner counts as whole when its four cells are the cell's own terrain or of its kin, so kin meet without a sand seam. Rock, shingle and cliff are one kin; every other plain terrain (the mangrove, the hammock, the reef flat, coral) has none and keeps its edges. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: Rock, stones and cliff meet clean
- **GIVEN** a rock cell whose neighbours are cliff and shingle
- **WHEN** its plain-layer corners are read
- **THEN** all four corners are whole, and a hammock cell beside mangrove still has its two corners on the mangrove's side cut

### Requirement: The piling
The sign look `pilote` SHALL draw the piling: a concrete column taller than a person, standing in the water with a rusted board bolted to it, in the master palette with the 1 px dark outline, anchored bottom-centre on its cell like every sign. Drawing only.

#### Scenario: The piling has its look
- **GIVEN** the structure art
- **WHEN** the sign texture of look `pilote` is asked
- **THEN** it is a picture of its own, taller than a person, not the plain sign board

### Requirement: The glow of Key West
On an island of the final family the screen SHALL show a warm glow along its north edge: none by day, faint at dawn and dusk, strongest at night, under the HUD and over the world, read by every peer from its own sky. Drawing only; it never changes the simulation.

#### Scenario: The glow at night
- **GIVEN** a solo player on a final bar
- **WHEN** the phase is night, then day
- **THEN** the glow shows at night and is hidden by day; on a reef island it never shows

### Requirement: Storm key art
The storm key's standing POIs SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the family's house (80×84: a house of wreck planks and sheet metal with a porch, standing at the back of its roofed 3×3), the casuarina grove (three tall, wispy casuarinas leaning west) and the wreck field (broken planks, a hull rib, a buoy and rope on the sand). Their sources are own files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The house stands over its room
- **GIVEN** island 5 of `storm_family` for a 1-player run
- **WHEN** it is drawn
- **THEN** the family's house is drawn at the back of its roofed cells with its porch floor on them, the grove and the wreck field at their cells, each in master palette colours

### Requirement: Lightning on screen
Each peer SHALL draw a marked strike as a crackle on the ground at its spot for the whole tell: crooked sparks on a ring that closes on the spot in three stages, more of them each time, over a lit patch that grows, and at the end sparks that climb from the spot. A fallen one SHALL be drawn as a jagged bolt from the top of the view down to the spot for a fifth of a second: a thick forked stroke, a dark gap, a thin second stroke, with a burst and a ring where it lands. After it a broken glow hangs for a quarter of a second, and on dry land the ground is left burnt for the tuning's `scorch_s`, with embers and two puffs of smoke at first; in the water and at sea nothing is burnt. A sea that comes in over a burnt spot, on the island where it is, SHALL wash it off as the drawn edge of the water passes it: its embers go out and the spot goes in three steps over 0.6 s, while the smoke goes on up. The sparks, the jags, the forks and the burnt spot come from the strike, so every peer draws the same. The mark and the bolt are seen through the dark of the storm and the night. Drawing only.

#### Scenario: Marked and fallen
- **GIVEN** one offline player out in the hurricane
- **WHEN** a strike is marked at their feet and falls 1.5 s later
- **THEN** the crackle is drawn at their feet until the bolt falls, the bolt is drawn for 0.2 s, its glow is gone within half a second, and a burnt spot stays on the sand and wears away

#### Scenario: The same bolt everywhere
- **GIVEN** a host and a client watching the same strike fall
- **WHEN** each draws the bolt
- **THEN** both draw the same jags, and the same burnt spot in the same place, with nothing sent for it

#### Scenario: The mark closes in
- **GIVEN** a marked strike
- **WHEN** its tell runs from start to end
- **THEN** its sparks are 3, then 5, then 7, on a ring that narrows, and in the last third some climb from the spot

#### Scenario: Still with reduced flashes
- **GIVEN** "Reducir destellos" on and one offline player
- **WHEN** a strike is marked and falls
- **THEN** the mark is one steady ring that closes on the spot, the bolt is one steady pale stroke for a fifth of a second, and the ground is left burnt as before

#### Scenario: Solo, the sea washes a burnt spot off
- **GIVEN** one offline player on the storm key, a spot burnt on the first ring and another up the beach
- **WHEN** the surge comes in over the first ring
- **THEN** the first spot is whole while the sand under it is dry, goes in steps as the water runs over it and is not seen on the sea, and the other stays

### Requirement: The flash and the thunder
When a bolt falls, each peer SHALL flash its whole screen white, from the same frame the bolt is first drawn in, for a tenth of a second, fading out, and play the thunder crack at once, loud within the view and softer away from it. With "Reducir destellos" on, no full-screen white is drawn: the bolt and the crackle still are. Sound and drawing only: neither changes the simulation.

#### Scenario: Flash and crack
- **GIVEN** one offline player watching a bolt fall on screen
- **WHEN** it falls
- **THEN** the screen flashes white and fades within 0.1 s, and the thunder plays

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on
- **WHEN** a bolt falls on screen
- **THEN** no full-screen white is drawn, the bolt is drawn and the thunder plays

### Requirement: The iguana drawn side-on
The iguana SHALL be drawn from its own side-on sheet of 36×20 frames in the master palette with the black creature outline: `idle` (two frames, the head bobbing), `move` (two), `bask` (flat on its belly, eyes shut), `bay` (head up, jaws open, the dewlap out) and `cower` (pressed flat, eyes open). The frames face right and are mirrored while its synced facing points left, so every peer sees which side its tail is on. Its windup is drawn as every creature's tell. The raw iguana has a hand-drawn icon that meets the item icon rules (parts at least 3 px thick, a black edge ring). A solo player sees the same.

#### Scenario: Which way it looks
- **GIVEN** a client drawing an iguana that rests facing left, then basks at noon, then is cornered
- **WHEN** it draws each
- **THEN** it plays `idle` mirrored, then `bask` mirrored, then `bay` facing the player it bites

### Requirement: A shelter drawn per chain variant
The building drawn over an island's roofed shelter cells SHALL be chosen first by the island's chain and variant together, then, if none is named for them, by the island's layout and its chain as before. A variant with no building of its own is drawn as its chain's standard island. A standard island draws exactly what it drew before. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The hotel's island draws the hotel
- **GIVEN** a storm key that drew the hotel, and one that drew the standard
- **WHEN** each is drawn
- **THEN** the first draws the hotel's shell over its roofed cells, and the second draws the family's house

#### Scenario: The dark lighthouse draws its house shut
- **GIVEN** a lighthouse key that drew the dark lighthouse, and one that drew the standard
- **WHEN** each is drawn
- **THEN** the first draws the keeper's house shut up over its roofed cells, and the second draws it lived in

#### Scenario: A variant with no building keeps its chain's
- **GIVEN** a lighthouse key whose variant names no building
- **WHEN** it is drawn
- **THEN** the keeper's house is drawn over its roofed cells, as on the standard lighthouse

### Requirement: The resort's art
The hotel's shell (128×144, three bare concrete floors at a person's size, standing at the back of its roofed 3×3), the pool (100×70, green water and a beach ball inside a tiled deck, lying in the ground) and the generator shed (68×60, a rusted generator under a sheet-metal lean-to a person fits under) SHALL be own-work art in the master palette, rimmed by the structure builder, and the two cups get 16×16 icons. Their sources sit in the art fixes folder with licence blocks in both licence files. Drawing only: the simulation reads none of it. Solo: the same.

#### Scenario: The resort stands drawn
- **GIVEN** island 5 of `storm_family` drawing the hotel, for a 1-player run
- **WHEN** it is drawn
- **THEN** the hotel's shell is drawn at the back of its roofed cells and the pool and the generator shed at their cells, each in master palette colours

### Requirement: The feral dog drawn side-on
The feral dog SHALL be drawn from its own side-on sheet of 36×26 frames in the master palette with the black creature outline: a lean dog with a dark brindle coat and eyeshine, its shoulder at a person's hip, as `idle`, `move` (a trot of 4 frames), `growl`, `set` (crouched to spring), `den` (lying, head up), `feast` (head down, eating), `calm` (lying, head on its paws) and `cowed` (low, tail tucked). FEAST, CALM and COWED play their own frames. Frames are mirrored while its synced facing points left. A solo player sees the same.

#### Scenario: A night on a client
- **GIVEN** a client drawing a feral dog that lies at its den, growls at a player, then by night crouches and darts at them, then eats a fish
- **WHEN** it draws each
- **THEN** it plays `den`, then `growl` facing the player, then `set` with the creature tell, then `move`, then `feast`, each mirrored when the dog faces left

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

### Requirement: The buoy's art
The steel deck SHALL be drawn on the plain layer with tiles of its own: a row of `plain.png` and a block of `plain_shore.png`, recoloured from the wreck interior's planks into grey steel plates with rivets and rust in the master palette, so a deck cell beside water shows the deck's edge and a flooded deck cell is drawn as shallows. The mast is drawn by its own sign look (`boya`): a yellow-painted mast with its dark lamp and the painted channel, as tall as the piling. The art never changes the simulation.

#### Scenario: Every terrain kind has its tiles
- **GIVEN** the terrain art table
- **WHEN** the steel deck is looked up
- **THEN** it has a layer, a plain row and a shore block, and the art check reports no problem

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

### Requirement: Thrown loot bounces where it lands
A world item drawn flying (loot-fling) SHALL hop once more as it lands, a few whole pixels, then lie still. A remainder with no room in the bag SHALL be drawn dropping from the player's hands to the feet. Neither SHALL change where the item lies or when it can be taken.

#### Scenario: Solo crab kill
- **WHEN** one player offline kills a crab
- **THEN** its meat arcs out, bounces once where it lands and lies still, and can be taken the whole time

#### Scenario: A full bag
- **WHEN** the empty can from a meal has no room in the bag
- **THEN** it drops from the player's hands and bounces at their feet

### Requirement: A blow on a creature sparks
Each new blow on a creature SHALL show a small star over its body on every peer, big then small, gone within about a seventh of a second, alternating sides for blows in a row. A swing's blow SHALL show it as the stroke is seen to land ("A swing, then its blow"), any other at once. The count of blows a peer first reads SHALL show no spark. None of it changes the simulation.

#### Scenario: Solo, knife on a crab
- **WHEN** one player offline hits a land crab
- **THEN** a small star shows over the crab as the blade reaches it and is gone at once

### Requirement: The drawn body squashes and stretches
A player's drawn body SHALL squash on a hit, dip when an item it took reaches its hands, stretch when it sets off, settle when it stops and nod when thirst or hunger jumps up, each settling in about a quarter of a second about its feet line; a body standing still SHALL breathe one pixel, stepped. A body that swims, dives, lies, falls or is dragged SHALL be drawn at its own size. However long a frame takes, the body SHALL settle as it does at 60 frames a second. None of it changes the simulation.

#### Scenario: A crab's pinch
- **WHEN** a standing player loses 5 health
- **THEN** the drawn body is squashed with its feet on their line, and back to its size within half a second

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a coconut from the ground
- **THEN** the body dips as the coconut reaches the hands

#### Scenario: A slow machine
- **GIVEN** a solo player on a machine that draws 4 frames a second
- **WHEN** they walk, stop and are hit
- **THEN** their body is drawn all the time, no shorter or taller than the squash allows, and settles

### Requirement: A creature anticipates and recoils
A creature whose body gives the warning SHALL turn to the one it will bite, and crouch or draw back as its windup grows, by whole pixels in thirds, its picture's size unchanged, and hold still but for a one pixel tremble in the last part. A creature that is struck SHALL be drawn pushed 3, 2 and 1 px away from the nearest player and back on its place within a quarter of a second; a heavy one is pushed one pixel. All of it is drawn on every peer from the synced windup and hit count.

#### Scenario: A crab's bite
- **WHEN** a raid crab's windup reaches 0.9 and then the bite goes
- **THEN** it is drawn low with its claws open, then at the player with its claws shut, then on its own place, at its own size all the time

#### Scenario: Solo, a blow
- **GIVEN** one offline player who strikes a rat that lives
- **WHEN** the blow lands
- **THEN** the rat's drawing jumps back from the player and steps home, and the rat itself has not moved

### Requirement: A bush rustles when walked into
When a player walks or runs into a bush cell, the bush's front rows drawn over the body SHALL shake sideways by one pixel either way for about a third of a second and settle at the cell. A crouched or crawling player entering a bush SHALL not rustle it. None of it changes the simulation.

#### Scenario: Solo, into the scrub
- **WHEN** one player offline walks into a bush
- **THEN** the leaves in front of them shake briefly and settle

#### Scenario: Creeping in
- **WHEN** the player crouches into a bush
- **THEN** the bush does not move

### Requirement: A running body kicks up dust
A player's drawn body SHALL leave small puffs at its heels while its pose is RUN and it moves: two as it sets off, then one every 0.15 s, each rising and fading within 0.5 s where it was kicked up, and two more before its feet as it stops running. A puff SHALL have the colours of the ground it came from: sand, dry litter, needles or pebbles; ground that raises none (rock, coral, planks, water) SHALL show none. Any other pose SHALL kick up none. None of it changes the simulation.

#### Scenario: Solo sprint
- **WHEN** one player offline runs along the beach
- **THEN** puffs trail behind the heels, two more go before the feet as the body stops, and none remain 0.5 s after

#### Scenario: A careful walk
- **WHEN** the player walks or crouches
- **THEN** no dust is drawn

#### Scenario: Off the sand
- **WHEN** a solo player runs from the beach through scrub and onto rock
- **THEN** the puffs are pale on the sand and green among the scrub, and there is none on the rock

### Requirement: Speech bubbles keep clear of each other
A speech bubble that would cover an older one on screen SHALL move straight up until it is 2 px clear of every older bubble it covered; the older bubble keeps its place over its speaker, except a teammate's thought, which gives way to the local player's own line when that one has no other place to be read whole (ui-shell "A player's own words come first"). When up there it would lie under a HUD window or past the picture's top as it opens, it SHALL stand on its speaker's other side instead, clear of the older bubbles (under the speaker, below those that hang there) and by the rule of the HUD's windows; with no room there either it stays where it moved to (from then on "A bubble keeps its side and its shape" decides), and a teammate's is not drawn until there is room (ui-shell "A friend's words are read whole or not drawn"). Bubbles that do not touch do not move. The marks a player's notes draw over animals SHALL go under every bubble. This holds for players', signs' and the coast guard's lines alike. With exactly 1 player, offline, the player's own lines keep clear of the coast guard's.

#### Scenario: The thought and the loudhailer
- **GIVEN** a solo run, offline, with exactly 1 player, swimming beside the patrol boat while it calls out
- **WHEN** the player's own line shows over them
- **THEN** it sits above the loudhailer's line and both can be read

#### Scenario: Two at once at sea
- **GIVEN** a 1-player run at sea with the crossing's strip right over the raft and a second speaker beside the player
- **WHEN** the second speaker says a line and the player another while it shows
- **THEN** both plates are clear of every HUD window and of each other: the first over its speaker, the player's under them
- **AND** it stays there when the first line ends

#### Scenario: A watched animal beside a speaker
- **GIVEN** a 1-player run, a pencil line filling over an animal
- **WHEN** a bubble covers the same place
- **THEN** the words are drawn over the pencil line

### Requirement: The pod swims beside its riders on the crossing

On a dolphin route's crossing the dolphin pod SHALL be drawn beside the swimmers, under the riders, from the same frames its sighting uses, the pods out of step; on any other route it SHALL draw nothing. Drawing only: nothing in the simulation reads it.

#### Scenario: A lone swimmer with the dolphins
- **WHEN** one offline player crosses on the dolphin route
- **THEN** the pod is drawn on both sides of them, under them
- **AND** a raft crossing draws no pod

### Requirement: Every creature is drawn from frames
Every shipped creature that is not a weather or crossing boss proxy, a patrol boat or a shore soldier SHALL be drawn from its own sprite frames by its look, with an art entry of its own where the plain one (standing on its place over a small shadow) does not do: the hutía, the stray dog, the fisherman's tied dog, the gull colony, the moray, the man o' war and the picúas included. A creature whose file has only a `drawn_shape` is still drawn from that shape by the mood until it has frames. Water creatures are drawn at the water line with no shadow, what is under it cut off or seen through the water as their art entry says; land creatures stand on a drop shadow, but for those "Drop shadows" names. The same holds with exactly 1 player, offline.

#### Scenario: A solo player on a beach with the hutía, the dogs and the colony
- **GIVEN** a single offline player and a hutía, a stray dog, a gull colony and a tied dog on a beach
- **WHEN** they are drawn
- **THEN** each plays `idle` from its own frames and the mood draws no shape for any of them

#### Scenario: The water creatures' states
- **GIVEN** a moray and a man o' war in the shallows
- **WHEN** the moray hides, rises and sinks, and the man o' war rests after a sting
- **THEN** they play `hidden`, `rise`, `sink` and `rest`, at the water line, with no shadow

#### Scenario: A creature with only a shape
- **GIVEN** a creature file with a `drawn_shape` and no frames
- **WHEN** it is drawn
- **THEN** its look shows nothing and the mood draws its shape

### Requirement: Sleep and stir drawn from frames
A sleeping creature SHALL play `sleep`, and a creature without a brain SHALL play its stir step (`rustle`, `alert`, `swarm`), each when its frames have that animation; sleep wins over the stir step, and a creature with a brain plays its state whatever its stir. The mood's marks still draw over the sprite. Every peer draws it from the synced values; a solo player sees the same.

#### Scenario: A sleeping hutía and a stirred colony
- **GIVEN** a hutía and a gull colony on a beach
- **WHEN** the hutía falls asleep and the colony's stir rises from calm to swarm
- **THEN** the hutía plays `sleep`, and the colony plays `idle`, `rustle`, `alert` and `swarm` in turn

#### Scenario: A hungry dog stirred
- **GIVEN** a stray dog in its hungry state whose stir stands at alert
- **WHEN** it is drawn
- **THEN** it plays `hungry`

### Requirement: El Tigre reads as the boss
El Tigre SHALL be drawn from frames of its own, not the reef shark's: larger than the reef shark's, with `idle`, `idle_up`, `idle_down`, `move_side`, `move_up`, `move_down` and a `strike` that plays once as it turns away, cut at the water line with no shadow. On a crossing whose shark pass is the boss's, the shark drawn SHALL be El Tigre too, on every peer, while the rules' shark, its times and its harm stay the pass's own.

#### Scenario: El Tigre against the reef shark
- **GIVEN** El Tigre and a reef shark
- **WHEN** their frames are compared
- **THEN** El Tigre's come from a different file, its idle frame is wider, and its art entry plays `strike` once on entering `retreat`

#### Scenario: A lone rider meets the tiger at sea
- **GIVEN** one offline player on a raft whose shark pass is the boss's
- **WHEN** the pass is warned, strikes and leaves
- **THEN** what is seen is El Tigre, from her first ripple to her last

### Requirement: Companions read as themselves
Each companion SHALL be composed with a head part of their own that no player, soldier or other NPC look wears, and with a clothing ramp of the master palette that reads apart from the four slots, the soldiers' uniform and the other companions. The head SHALL show in every frame drawn of them: standing on an island, as the talk panel's portrait, seated on a crossing's deck, swimming beside it, downed and dead. No head carries an ethnic marker. Drawing only: the looks change no rule.

#### Scenario: Papo by the wreck, solo
- **GIVEN** one offline player on the island where Papo stands by the wreck
- **WHEN** his figure is drawn and the player talks to him
- **THEN** the figure shows every pixel of his own head part, and the talk panel's portrait is the same frame

#### Scenario: Three companions on one crossing
- **GIVEN** Papo, Dayana and El Chino aboard a crossing
- **WHEN** they are drawn seated on the deck or swimming beside it
- **THEN** each frame shows that companion's own head, and at least half of the pixels each head part draws differ from the other two companions' frames and from every player slot's frame in that pose

#### Scenario: Apart from the slots
- **WHEN** a companion's clothing ramp is compared with the four slot ramps, the soldiers' uniform and the other companions' ramps
- **THEN** its highlight and base are no slot or uniform colour, and its base differs from every slot's mid tone and every other companion's base by at least 30° of hue or a contrast ratio of at least 1.3:1

### Requirement: Companion heads from a recipe
The companions' head parts SHALL be built from a text recipe of master palette colours by a tool that needs no pack. The pose rules SHALL make the walk, crouch, swim and lying cells, and every run SHALL write the same bytes.

#### Scenario: The recipe rebuilds the heads
- **WHEN** the tool runs twice from the recipe with no pack present
- **THEN** both runs write the tracked head parts byte for byte

### Requirement: World objects are drawn from frames
The world objects a player walks up to and uses SHALL each be drawn from a sheet of its own with one still frame per look, built from hand sources by the structure builder and rimmed in the structures' dark outline tones: the fish trap, the drying rack, the bundle, the pot, the Ánimo set pieces, the chest, the domino box, the comité's porch, the bottle's wreck, the buried cache, the manual's stand and pages, the cave's crevice, the rite's flowers and the promise candle. Each picks its look from the state it already shows; the rack and the bundle draw one piece per item up to four. The frame stands on the object's ground line on whole pixels. Drawing never changes the object's state, and the same holds with exactly 1 player, offline.

#### Scenario: A fish trap through a night
- **GIVEN** a fish trap
- **WHEN** it is empty, baited, holds one catch, holds three, and is robbed
- **THEN** it draws `empty`, `baited`, `full`, `full_2` and `robbed`, each a frame of its own sheet

#### Scenario: A rack with fish hung on it
- **GIVEN** a drying rack with four slots
- **WHEN** six pieces of fish are hung on it
- **THEN** it draws the rack and four raw pieces, and four dried pieces once they dry

#### Scenario: A solo player's camp
- **GIVEN** a single offline player, a full trap, a rack with three fish, a locked domino box, a buried cache, a manual page and the bottle's wreck
- **WHEN** they are drawn
- **THEN** each draws a frame of its own sheet and none of their state changes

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

### Requirement: A companion's status drawn on its figure
A companion status MAY name an overlay frame. While the status holds, every peer SHALL draw that frame over the companion's standing figure, flipped and laid down with it, and SHALL stop drawing it when the status ends. A companion's standing figure before it joins SHALL show the overlays of its initial statuses. Dayana's broken ankle (`tobillo`) SHALL draw her splint. Drawing only: no rule changes. Solo alternative: none needed.

#### Scenario: Solo, the splint comes off with the cure
- **GIVEN** exactly one offline player who meets Dayana standing with her broken ankle
- **WHEN** she joins, and later the player splints her ankle with aloe and a rag
- **THEN** her standing figure and then her companion figure show the splint, and after the cure it is gone

#### Scenario: A client sees the same
- **GIVEN** a host and a client, and Dayana with her broken ankle in the party
- **WHEN** the host cures her
- **THEN** the client's figure of her shows the splint before and not after

#### Scenario: The splint sits on her leg
- **WHEN** the splint frame is laid over her standing frame
- **THEN** every pixel it draws is in the bottom rows of her legs and touches her figure, every colour is in the master palette, and its edges are black

### Requirement: Status overlays from a recipe
Companion status overlays SHALL be built from a text recipe of master palette colours by the companions' art tool, which needs no pack, and every run SHALL write the same bytes.

#### Scenario: The recipe rebuilds the splint
- **WHEN** the tool runs twice from the recipe
- **THEN** both runs write the tracked splint byte for byte, and a colour outside the master palette writes nothing

### Requirement: A companion's own clothes and signature item
A companion MAY wear an outfit part and carry an item part of their own, which no player or other NPC SHALL wear. El Chino SHALL wear his tracksuit in his own shades, and Papo SHALL carry his flask at his hip, in every pose they are drawn in. Drawing only: no rule changes. Solo alternative: none needed.

#### Scenario: Solo, Papo has his flask from the first meeting
- **GIVEN** exactly one offline player on a reef where Papo stands by the wreck
- **WHEN** the player meets him, talks to him, and he joins
- **THEN** his standing figure, the talk panel's figure and his companion figure all show his flask at his hip

#### Scenario: Solo, El Chino joins in his tracksuit
- **GIVEN** exactly one offline player on a coast cay where El Chino stands
- **WHEN** the player meets him and he joins
- **THEN** his standing figure and his companion figure show his tracksuit with its white trim and sneakers

#### Scenario: The tracksuit is not the uniform
- **WHEN** El Chino is drawn in any pose
- **THEN** none of the uniform's olive greens appears, his white trim and sneakers show, and almost every coloured pixel of the tracksuit differs from a soldier's figure at the same place

#### Scenario: Every pose
- **WHEN** Papo or El Chino is drawn standing (also the portrait), seated on the deck, swimming, downed or dead
- **THEN** the frame shows every pixel of his flask, or his tracksuit in his own shades wherever his cap leaves it

### Requirement: Item parts and recoloured parts from a recipe
The companions' art tool SHALL build an item part from rows of palette keys, as it builds a head, and a recoloured part from a tracked outfit sheet and a colour map that keeps every unmapped colour. It SHALL refuse a map it cannot apply, write nothing when any entry is refused, and write the same bytes on every run.

#### Scenario: The recipe rebuilds the tracksuit and the flask
- **WHEN** the tool runs twice from the recipe
- **THEN** both runs write the tracked tracksuit and flask byte for byte

#### Scenario: The recolour keeps the cut
- **WHEN** the tracksuit is compared with the uniform it is made from
- **THEN** every texel has the same alpha, and only the mapped colours differ

#### Scenario: A map it cannot apply writes nothing
- **WHEN** a recolour maps a colour the source lacks, maps to a colour off the master palette, maps a colour to itself, or maps the black rim to white
- **THEN** the tool refuses it, naming the part, and no file is written

### Requirement: Palms lean in the trade wind
While the sky's current or warned weather tells `PALMS_LEAN`, every palm SHALL be drawn with its crown leaning downwind about its trunk base (the weather's `wind_push`, else its `unsteered_drift`, else east), easing in from the weather's start and out over its end and swaying a little around the lean. Its coconuts and nest SHALL lean with it, and a perched gull SHALL stay on its nest. A storm with a ramp (`StormRampTuning`: the squall, the hurricane) bends them the other way, west, as its rain falls: from its warning on, more as it falls, most of all as a gust goes by, with a short swing back after it; a trade wind that a storm interrupts dies down first. In any other weather a palm stands upright. A palm whose coconut is about to drop shakes. Drawing only; the same with exactly 1 player, offline.

#### Scenario: The brisa leans the palms east
- **GIVEN** one offline player on an island with palms, in calm weather
- **WHEN** the trade wind starts and blows for a few seconds
- **THEN** every palm's crown leans east by about the tuning's lean, its coconuts and nest with it, and its trunk base has not moved

#### Scenario: Upright again in calm
- **GIVEN** palms leaning in the trade wind
- **WHEN** the trade wind ends and calm follows
- **THEN** every palm stands upright

#### Scenario: Still air
- **GIVEN** an island in calm weather
- **WHEN** its palms are drawn
- **THEN** no palm leans

#### Scenario: A gull on a leaning palm
- **GIVEN** a gull perched on a nest palm
- **WHEN** the palm leans in the trade wind
- **THEN** the gull's feet stay on the palm's nest point and its synced position does not move

#### Scenario: No sway with reduced flashes
- **GIVEN** "Reducir destellos" on and the trade wind or a storm blowing
- **WHEN** a palm is drawn at different moments
- **THEN** it leans by the same amount each time

#### Scenario: A squall bends them west
- **GIVEN** one offline player on an island with palms, in a squall
- **WHEN** a gust crosses the island
- **THEN** every palm leans west, further while the gust is on it, and a palm in the east bends before one in the west

#### Scenario: A coconut shakes its palm
- **GIVEN** a palm with ripe coconuts in a storm's wind
- **WHEN** a coconut's drop is told
- **THEN** the palm's crown shakes for a quarter of a second and is still again

### Requirement: A picked look
A player with a picked look SHALL be drawn on every peer with that body, skin and hair, in the seat's clothing colour; a player without one is drawn in the seat's look, with another hair when somebody aboard already has that one (coop-networking "Nobody is dealt a friend's hair"). The clothes SHALL have a cut of their own on each body, for the seats' looks as for a picked one, so that a dressed man and a dressed woman with the same hair are told apart from the front, the side and the back (20 px or more of a standing frame). From the neck to the hem the shirt SHALL be the same on both, so that a gesture, which draws it again, never changes its length. The host SHALL refuse a look off the lists (a companion's head, the olive cap, a skin row that doesn't exist) and draw the seat's look instead. Drawing only.

#### Scenario: Every peer draws the same look
- **GIVEN** a host and a client who picked looks in the lobby
- **WHEN** the run starts
- **THEN** both peers draw each player in their picked look

#### Scenario: A look off the lists
- **GIVEN** a join request whose look names a companion's head
- **WHEN** the host spawns the player
- **THEN** the player is drawn in the seat's look

#### Scenario: Solo, a woman
- **GIVEN** exactly one offline player who picked a woman's body
- **WHEN** the run starts
- **THEN** she wears the T-shirt and the skirt, the T-shirt in the first seat's blue

#### Scenario: She talks
- **GIVEN** a player who picked a woman's body
- **WHEN** she talks, works or carries something
- **THEN** her shirt ends at the skirt in every frame, as when she stands

### Requirement: A swing shows what is swung
When a player swings, every peer SHALL draw the item that was in their hand as the swing began, in the swinging hand through all of it ("A swing, then its blow"); a bare-hand swing SHALL draw the jab alone. Drawing only. Solo alternative: none needed.

#### Scenario: Solo, a spear swing
- **GIVEN** exactly one offline player holding a spear
- **WHEN** they swing
- **THEN** the swing drawn on them carries the spear, moving through the thrust

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand swings
- **THEN** only the jab is drawn

### Requirement: The galleguito's frames
The galleguito SHALL be drawn from the island gull's sheets, with no picture of its own: standing frames while it stands on a head, whether or not its rider walks, and the spread-wing flight frames while it circles, hops and hovers, lifted 14–16 px above a shadow that stays on the deck. No shadow is drawn under it on a head. Every animation keeps the creature frame budget. A solo player sees the same.

#### Scenario: Standing on a walking rider
- **GIVEN** a 1-player final crossing with the galleguito perched on the player
- **WHEN** the player walks across the deck
- **THEN** the gull plays a standing perch animation for its facing, never a flight or walk one, and shows no shadow

#### Scenario: Circling the deck
- **GIVEN** a 1-player final crossing as the galleguito arrives
- **WHEN** it circles the deck before landing
- **THEN** it plays a flight animation for its facing, its feet 14–16 px above its shadow, which stays on the deck

### Requirement: The floating cooler's look and the can's icon
The floating cooler SHALL be drawn on every peer with the closed cooler's own 16×16 icon, on its cell over the water, bobbing 1 px up and down on a slow loop, with a thin ring of foam at the waterline and no ground shadow; it is drawn over the sea and under a swimmer, and it is gone the moment the cooler is taken. No new picture is made for it. The can of beer SHALL have its own hand-drawn 16×16 icon in the master palette: a plain can with a pull tab and a coloured band, no brand, no logo and no lettering, with a silhouette no other item's icon shares. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: Solo, it bobs
- **GIVEN** one offline player on an island where the cooler floats
- **WHEN** its drawing is read over two seconds
- **THEN** it is the closed cooler's icon on the cooler's cell, rising and falling by 1 px, and it draws no shadow

#### Scenario: The can's icon
- **GIVEN** the item icons
- **WHEN** the can of beer's icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

### Requirement: The patrol logbook page's icon
The patrol's logbook page SHALL have its own hand-drawn 16×16 icon in the master palette: a torn-out ruled page with a printed form's header band and lines of handwriting, a corner folded, no lettering that reads, no emblem and no real insignia, with a silhouette no other item's icon shares. The guard's dinghy offered as a route draws no carrier of its own (its route is listed in the sighting art as drawn by another look): the squad's beached dinghy is what the players see, and it is no longer drawn on any peer once stolen. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: The page's icon
- **GIVEN** the item icons
- **WHEN** the logbook page's icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo, one dinghy on the beach
- **GIVEN** one offline player on an island where the guard's dinghy is offered
- **WHEN** the beach is drawn
- **THEN** the squad's beached dinghy is drawn on its landing cell and nothing is drawn at its carrier's cell

### Requirement: The dominoes' icon
The dominoes SHALL have their own hand-drawn 16×16 icon in the master palette: a small open wooden box with two ivory tiles standing in it, their pips dark and a grey line across each, no lettering, logo or brand, with a silhouette no other icon shares. Every peer draws one such tile, the four over the five and no letters, over each seated player's head, clear of the hair. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: The box's icon
- **GIVEN** the item icons
- **WHEN** the dominoes' icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo, the table's mark
- **GIVEN** one offline player at the dominoes table with a companion
- **WHEN** their body is drawn
- **THEN** a tile is over its head and no letters, and a sleeper's mark still reads "z z"

### Requirement: The grave's look
A companion's open grave over a washed-up body SHALL draw the companion's own dead figure, lying as a dead companion lies, its eyes shut, greyed, on the line of the ground; over a body ashore the body itself is the figure. Once dug into, the open pit's look is drawn beside the body, fuller as the work grows, and no part of the body SHALL lie over it, wherever on its tile or beside it the body fell and to whichever side its head is. The pit SHALL be past one end of the body, on the side with the better ground, sand before rock and rock before water, on the right when both are as good, the same on every peer, whoever joins later too; where the body does not reach over the grave's own place, the pit is there. A washed-up body's head SHALL be away from the pit. While the gulls have come, three gulls of the gull's flight frames circle over it. A closed grave SHALL draw the buried cache's mound under its cross. Drawing is client-side and never changes the simulation; no new art is added.

#### Scenario: The gulls drawn
- **GIVEN** an open grave whose gulls have come
- **WHEN** it is drawn
- **THEN** three gull frames circle over the body, and none once the grave is closed

#### Scenario: Solo, a companion washed up
- **GIVEN** a solo run, offline, and a companion whose body has come ashore
- **WHEN** their open grave is drawn
- **THEN** the figure in it is the companion's own dead picture, greyed, with no turn

#### Scenario: Solo, a companion who died ashore
- **GIVEN** a solo player who digs for a companion who fell on the sand, with their head to the left or to the right
- **WHEN** the pit is as wide as it gets
- **THEN** it is beside them, and neither their head nor their feet are over it

#### Scenario: Solo, a companion who fell by the sea
- **GIVEN** a solo player, offline, who digs for a companion on a beach with the water one tile to the right
- **WHEN** the pit is drawn
- **THEN** it is in the sand to the left of the body, whether the sea brought them or they fell there

### Requirement: The crew in the water's look
Each swimmer of an anchored boat's crew SHALL be drawn on every peer as one of the squad's soldier looks (`GuardacostasArt.soldier_looks`, dealt by the swimmer's number) composed as a player's and shown in the player's SWIM pose, lowered as a swimmer is, with the swimmer's ripple ring at the waterline, facing along its circle and animated while it swims. No new art is drawn: the boat is its own hull, still. The drawing reads the keeper and the clock and changes nothing.

#### Scenario: Three in the water
- **GIVEN** an anchored boat with a crew of three
- **WHEN** a peer draws the island
- **THEN** three soldier figures swim round the boat in the swim pose with their ripple rings, each with its own look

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

### Requirement: The other balseros' look
The talker and every mate SHALL be composed from the tracked character parts with clothes no player slot, soldier or companion wears. A mate walking SHALL be drawn with the walk frames of the way it goes, and one carrying something back SHALL be drawn with both hands up and the item's icon in them, behind the body when it walks away from the camera, and SHALL set it down on the pile. While they wait they breathe, look at who comes near and move their hands when they talk. The pile SHALL be drawn from the icons of the goods in it. All of it is client-side drawing and works the same for one offline player.

#### Scenario: Solo watches a mate walk
- **GIVEN** one offline player near the camp
- **WHEN** a mate walks to a palm and back
- **THEN** it is drawn walking, and with a coconut in both hands on the way back

### Requirement: The other balseros' raft at sea
Their raft SHALL be drawn as a built raft with the talker and the run's own mates crouched aboard, composed from tracked art, bobbing with the flotsam and with no ring round it. It is client-side drawing and the same for one offline player.

#### Scenario: Solo sees the same people
- **GIVEN** one offline player who met the camp ashore
- **WHEN** their raft passes at sea
- **THEN** the people aboard are the ones met on the cay

### Requirement: The broken raft ashore
A group with a raft SHALL have it drawn beside it on free ground nobody stands on, with the built raft's own breaking frame until their favour is done and its whole frame from then on, on every peer. It is drawing only and the same for one offline player.

#### Scenario: Solo mends it
- **GIVEN** one offline player beside the broken raft
- **WHEN** their favour is done
- **THEN** the raft is drawn whole

### Requirement: The people of a set piece
A set piece whose look is people SHALL draw balsero figures at places round its site, each in its own stance, sorted with the players, alive while they are there: a queue shuffles forward and leans out to see how long it still is, and a radio they brought gives off notes. After the choices its look names they SHALL leave one after another: each takes what is theirs, walks off over dry ground and goes out in three steps. A peer who first sees the piece already over sees nobody. They are drawing only, on every peer and for one offline player alike.

#### Scenario: The queue goes
- **GIVEN** one offline player at the queue of three
- **WHEN** the piece closes
- **THEN** the three figures walk off one after another with their things and are then no longer drawn

#### Scenario: Back at the well, solo
- **GIVEN** one offline player who comes back to an island whose queue went
- **WHEN** the island is drawn
- **THEN** nobody is at the well, and nobody is seen leaving

### Requirement: The wedding party
The wedding SHALL be drawn as five balsero figures on every peer: the couple facing each other and dancing round each other to a slow beat, the bride in white, the one who marries them behind and a guest on each side who claps in turn, nods to the beat and looks at who comes near. They SHALL stay when the piece closes.

#### Scenario: Solo after the wedding
- **GIVEN** one offline player who attended
- **WHEN** the piece has closed
- **THEN** the five figures are still on the beach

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
Grounds SHALL carry trees, shrubs and low plants of their own kind (red mangroves on prop roots in the mangrove, almácigo and mahogany in the hammock, sea grape, guano palm, hibiscus and buttonwood in the scrub, boulders and tufts on the rock), placed by the layout's hash on the island as it was built. They are drawing only: they block nothing, hide nobody, give nothing and burn nothing. None SHALL stand on a cell the island was drawn with, and no piece higher than its cell SHALL stand where it would cover one, up to three rows behind it. The tide SHALL not move them; a piece no higher than its cell, except in the mangrove, SHALL not be drawn while its cell is under water and SHALL be again once it is dry. A trail cut through a cell SHALL clear it. They answer the wind as "What grows answers the wind" says.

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

#### Scenario: Grass under the king tide
- **GIVEN** one offline player on the sandbar on a king-tide run
- **WHEN** the king tide comes in, and then goes out
- **THEN** no low tuft is drawn on the water and the taller plants stand out of it, and once it is out every plant is where it was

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

### Requirement: Stone that is not laid in squares
The inside of rock, cliff and shingle SHALL be drawn from sheets of their own by the four corners of the cell, several variants each: bare limestone with patches of soil and grass, broken teeth with their shade, round pebbles. A cliff or shingle corner SHALL hold its ground's look only when no land of another kind touches it, water not counting, so the ground ends over the bare rock halfway across the cells that border another and runs whole to the sea. With none of its corners held a tile of any of the three is the same bare rock. The cliff SHALL be darker than the rock behind it. Drawing only: the terrain, the fall and every path stay as they are. Solo, offline, the ground is the same as a host's.

#### Scenario: The brink
- **GIVEN** rock, three cells of cliff and the sea, side by side
- **WHEN** they are drawn
- **THEN** the cliff cell beside the rock has teeth on the sea's side only, the other two are all teeth, and the same cell has the same tile on every build

#### Scenario: One player on the rocky key
- **GIVEN** one offline player who lands on the rocky key
- **WHEN** the island is drawn
- **THEN** rock, cliff and pebbles each show from their own sheet, teeth stand on cliff cells alone, and the island's terrain is what the generator made

### Requirement: The cave's chamber is one hollow
At low tide the cave's chamber SHALL be drawn as one hollow with one rim round all its cells, whatever their shape, its floor wet. As the turn is warned the water SHALL show in the hollow, more with each step. At high tide only the island's own sea is drawn there. Drawing only; solo, offline, it is the same.

#### Scenario: A hollow of several cells
- **GIVEN** a chamber of three cells in a row and one below the last
- **WHEN** it is drawn
- **THEN** each cell is open on the sides where the chamber goes on and has the rock's rim on the others

#### Scenario: The water comes
- **GIVEN** the same chamber dry, one offline player beside it
- **WHEN** the tide's warning steps pass
- **THEN** the water in the hollow shows more at each, inside the rim, and after the turn the cells are sea

### Requirement: Somebody's home
A house where people live SHALL show lit windows while the sky is dark: the lighthouse keeper's, the storm key's family's and the fishing village's. Only the glass of the windows is lit, as the house's picture shows it at that moment, with a small warm pool on the wall and the ground before it, as strong as the sky is dark, and the night this peer sees opens round it. The houses SHALL light one after another as the dark comes, each at a dark of its own that its place decides; a lamp catches in two steps, breathes in its strength and never in its reach, and now and then somebody passes behind the glass. With "Reducir destellos" on the lamps do not breathe. A building nobody lives in (the dark lighthouse's house, the resort's shell) SHALL show none. It is drawing only: a lit window is no light for any rule, so it neither shows a player to a patrol, nor holds a creature back, nor counts as company. Solo, offline, it is the same.

#### Scenario: Night at Caridad's
- **GIVEN** one offline player on the lighthouse key
- **WHEN** night falls, and then day comes
- **THEN** the windows of her house are lit, then dark, and the number of lights the rules know is the same throughout

#### Scenario: The raft in the living room
- **GIVEN** the village house whose picture has a raft before one of its windows
- **WHEN** it is night
- **THEN** the glass that shows is lit and the raft before it is not

#### Scenario: Solo, dusk in the village
- **GIVEN** one offline player before three houses at dusk
- **WHEN** night comes
- **THEN** their windows light at different moments, and once in a while a dark shape crosses the lit glass and nothing else

### Requirement: The lighthouse's lamp
The lighthouse's tower SHALL be drawn tended on the standard lighthouse and abandoned on the dark one: panes out, paint gone, creeper up its side, its door ajar, on the same foot. While the run's flags light the last crossing's beam, by Caridad's hand or by a player's fuel, the tower's glass SHALL burn by day and night, and at night two beams back to back SHALL turn over the island, drawn over the night's dark and under the HUD, with the night opened round the lantern. Every peer reads the flags and turns the beams by its own clock; nothing is sent. Drawing only: no rule sees the beams. Solo, offline, it is the same.

#### Scenario: Caridad lights it
- **GIVEN** one offline player on the standard lighthouse at night, the tower dark
- **WHEN** Caridad lights the lamp
- **THEN** the glass burns and the two beams turn, and at noon the glass still burns with no beam

#### Scenario: The lamp nobody keeps
- **GIVEN** one offline player on the dark lighthouse at night, the tower abandoned, the house shut and no window lit
- **WHEN** the player pours in the fuel
- **THEN** the same tower's glass burns and its beams turn, and the house stays dark

### Requirement: No two houses alike
Where an island stands several houses from one scene, each SHALL wear the picture of its place among them, counted from the north, so every peer sees the same street with nothing sent. In the fishing village the north house is blue, the middle one green and the south one salmon under palm thatch, all on the same foot with the same door and windows. The middle one keeps the pictures the raft in its living room gives it. Drawing only; solo, offline, it is the same.

#### Scenario: The street
- **GIVEN** one offline player in the fishing village
- **WHEN** the three houses are drawn
- **THEN** from north to south they are blue, green and thatched, and at night the same windows light in each

### Requirement: The village's dock
The fishing village's dock SHALL be drawn as a wreck that runs from the sand out over the bay on its piles, boards missing, over whoever swims under it ("A dock runs out over the water"). No cell under it changes: the water stays water. Solo, offline, it is the same.

#### Scenario: It reaches the sea
- **GIVEN** one offline player in the fishing village at any tide
- **WHEN** the dock is drawn
- **THEN** its near end lies on the sand by the fuel jug and its far end stands in the water

### Requirement: What people brought
A set piece's look made of people SHALL be able to hold the things they brought, each at its own place, sorted by its foot with the people and the players, and gone when they go. The wedding has an arch of palm leaves behind the couple, a table with the cake and the rum and a radio on a crate; they stay, as the party does. The queue at the well has a vessel for each one in it, a stone with a hat that keeps a turn at its end, and the list beside the well. Drawing only: nothing of it can be used, taken or bumped into. Solo, offline, it is the same.

#### Scenario: The queue breaks up
- **GIVEN** one offline player at the queue, its jugs beside its people
- **WHEN** the player's choice ends the queue
- **THEN** the people, their jugs, the stone and the list are all gone

#### Scenario: The wedding goes on
- **GIVEN** the wedding with its arch, table and radio
- **WHEN** the couple has married
- **THEN** all of it still stands

### Requirement: The waterspout and the sargassum
A crossing's waterspout and its sargassum mats SHALL be drawn from pictures of their own, hand-made in the master palette with no pure white, which is the shark fin's. The waterspout is a twisting column that turns as it comes, its foot on the beat's point and the ring of spray round it as wide as the lane it hits; north of the deck's middle it is drawn behind the vessel, south of it before the vessel and its riders. A mat is as wide as its lane, lies on the sea under the vessel and rocks; two in a row in the plan have different shapes. One that passes under the vessel holds it ("The sargassum holds the vessel"). Every peer draws the same from the plan, with nothing rolled or sent. Drawing only; with exactly 1 player, offline, it is the same.

#### Scenario: A spout goes by
- **GIVEN** one offline player on a raft and a waterspout in the next lane
- **WHEN** it comes from the north and passes
- **THEN** its foot is on its beat all the way, it stands behind the raft while it is ahead and before it once it is past

#### Scenario: Two mats
- **GIVEN** one offline player on a raft with two mats of sargassum coming, one after the other
- **WHEN** both are on the sea
- **THEN** each covers its five tiles and they do not have the same shape

### Requirement: A speech bubble as tall as its words
A speech bubble SHALL be as tall as the rows its words take at its width, plus the room over the first for the accent on a capital, from the first frame it shows; it SHALL have no empty rows. Its last row stays where a one-row line's is, and a longer line grows upwards. With exactly 1 player, offline, it is the same.

#### Scenario: A long line
- **GIVEN** one offline player whose line takes five rows
- **WHEN** the bubble opens
- **THEN** its plate holds five rows and no more, and its foot is over the speaker's head

### Requirement: The sperm whale
The sperm whale SHALL be drawn longer than the raft is wide, with a square head higher than its tail. While it breathes, its blow leaves the front of its head and drifts off, with quiet between two breaths; when it dives, its head goes under first and its flukes last, once. It SHALL keep far enough from the vessel's side that no part of it lies over the deck. With exactly 1 player, offline, it is the same.

#### Scenario: It comes up beside a lone raft
- **GIVEN** one offline player on a raft and the whale at its station on either side
- **WHEN** it breathes and dives
- **THEN** no part of it covers the deck, it blows ahead of its head, and its flukes are the last thing seen

### Requirement: The rain pools
The rocky key's rain pools SHALL be drawn as several hollows holding water across at least three tiles, flat under whoever walks there. Drawing only: the water to drink is still the island's finds round them. With exactly 1 player, offline, it is the same.

#### Scenario: Seen from a distance
- **GIVEN** one offline player crossing the rocky key
- **WHEN** the pools come onto the screen
- **THEN** they are three tiles wide and the player can walk over them

### Requirement: The big swell's crest
The big swell SHALL be drawn as a breaking wave the whole height of the picture, foam behind it and its dark face the way it goes, with no gap along its lip. It SHALL come in from beyond the picture's edge on its side, whatever the window's size, the zoom or the phone, with no pixel of it in the picture in the frame it is called. Its lip SHALL be at the deck's near side as the swell lands. After that it SHALL roll on the same way at the same pace, under the vessel and thinner past it, until no part of it is in the picture, also when another is called meanwhile. The vessel rises on it, rolls over it and settles behind it ("The vessel rides the sea"), and the sea slides to where the shove has put the vessel in 0.6 s, not in one frame. Drawing only: when it lands and whom it throws are the crossing's. With exactly 1 player, offline, it is the same.

#### Scenario: One comes from the west at a lone rider
- **GIVEN** one offline player on a raft and a swell called from the west
- **WHEN** it comes, lands and passes
- **THEN** a wave facing east reaches the deck's west side as the raft is shoved, goes on under the deck, thinner, and leaves over the picture's east edge, the raft up on it by 7 pixels at most, its west side up first, and level again behind it

#### Scenario: Solo, its first frame
- **GIVEN** one offline player on a raft
- **WHEN** a swell is called
- **THEN** no part of the crest is in the picture yet, and in each frame after it has moved by a few pixels

### Requirement: The cut trail
The trail cut through the mangrove SHALL be drawn as one path of trodden mud with cut stems along it: a cut cell's mud reaches a side only where the next cell on that side is cut too. Every peer draws the same path. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player finds the way back
- **GIVEN** one offline player who cut a trail with a corner in it through the mangrove
- **WHEN** they look at it
- **THEN** it is one path that turns the corner and stops at its two ends

### Requirement: Changing ground drawn without a freeze
When the ground of an island changes under the party (the day's tide, the king tide, the hurricane's surge, the final bar's flood), what is drawn SHALL be worked out off the main thread, SHALL differ in no tile or mask from drawing the whole ground again, and SHALL replace the old picture when it is ready, tile for tile. Over the cells that turned, the sea's edge SHALL run as "The tide creeps" says; everywhere else it is replaced in one step. The ground that rules read changes at once, whatever is drawn. The next island's drawing SHALL be worked out with the island, before the party lands on it. An island that is built again with the same ground SHALL be drawn from what was worked out for it before, while it is among the last kept.

#### Scenario: The tide goes out for one offline player
- **GIVEN** one offline player on the coast cay at high tide
- **WHEN** the tide turns
- **THEN** the band is land to their feet at once, no frame waits for the drawing, the water runs off the band within seconds, and then it is drawn as beach with its foam, the same as if the whole island had been drawn again

#### Scenario: Landing on a prepared island
- **GIVEN** the next island generated while the party was on this one
- **WHEN** the party lands
- **THEN** its ground is drawn from what was worked out then

#### Scenario: An island that begins again for one offline player
- **GIVEN** one offline player whose island begins again after a capture
- **WHEN** it is built
- **THEN** its ground is drawn from what was worked out the first time, and a ground that differs in one row is worked out for itself

### Requirement: Creatures out of the picture are drawn less often
On each peer, a creature on the screen or within 96 px of it SHALL have its look worked out every frame. One farther away SHALL have it worked out at least every 0.15 s. Its first frame SHALL be drawn wherever it is.

#### Scenario: One offline player walks toward a far crab
- **GIVEN** one offline player and a crab well outside the screen
- **WHEN** the player walks until the crab comes onto the screen
- **THEN** the crab is drawn every frame from before it is seen, in the pose and place it has then

### Requirement: Reduced flashes cover every blink
With "Reducir destellos" on, no light, mark or creature SHALL flash or blink: a struck creature shows its spark without turning white, a bolt and its crackle keep one steady colour, thunder far off does not light the sky, and the marks that blink to warn (a creature's windup, a swarm, the cutter's lamp and siren, the drone's light, a patrol chip, the arrow of a talk card) stay lit instead. The glint of a hidden thing, once in six seconds (secret-cay "Shimmer"), and the false shore's lights, one out at a time, a second each (crossing "False lights"), still come and go, for nothing else tells them. Every warning still shows, for 1 player as for four.

#### Scenario: The cutter gives chase
- **GIVEN** "Reducir destellos" on
- **WHEN** the coast guard cutter chases the raft
- **THEN** its siren is drawn lit without blinking

#### Scenario: A blow
- **GIVEN** "Reducir destellos" on and 1 player
- **WHEN** they hit a crab
- **THEN** the spark shows and the crab does not turn white

### Requirement: The ship drawn
The freighter SHALL be drawn as one ship over the cells she takes: rusted decks under the players, and her sides and bulkheads standing in rows that players pass behind and before by where their feet are. Her upper decks are gone, so every room is seen from above. Her south side carries the painted-over slogan, and a blue tarp hangs over the camp. A rotten plate SHALL look rusted through before anyone steps on it, and a broken one SHALL show the water under it. Her drawing never changes the simulation and comes from the same plan as her ground, so what looks like a wall is one.

#### Scenario: The drawing follows the ground
- **GIVEN** the shipwreck reef built for a 1-player run
- **WHEN** the ship's look is made
- **THEN** it lies on the plan's first cell, has one wall piece for each row of the plan with a bulkhead, and one rotten plate for each rotten cell

#### Scenario: A plate gives
- **GIVEN** the same ship
- **WHEN** a plate breaks
- **THEN** that plate's piece shows a hole and the others do not change

### Requirement: The captain's chest drawn
The captain's chest SHALL be drawn in the cabin as a sailor's chest, painted blue so it stands out from the planks, with three drawers, brass corners and a lock on each, shut while nobody has chosen; once a drawer is taken it SHALL stand open and empty, top for the binoculars, middle for the net, bottom for the charger, on every peer. The drawing never changes the simulation.

#### Scenario: A drawer for each choice
- **GIVEN** the chest's look
- **WHEN** it shows the shut state and then each choice
- **THEN** it draws four different frames

### Requirement: The drowned engine
The freighter's engine SHALL be seen through the water of the engine room, in the water's own colour, with the outboard chained across it until the party has raised it and without it afterwards, on every peer and for a joiner. The drawing reads the dives' keeper and never changes the simulation.

#### Scenario: Before and after
- **GIVEN** one offline player at the engine room
- **WHEN** they raise the outboard
- **THEN** the engine was drawn with it before and is drawn without it after

### Requirement: The drowned man drawn
The drowned man SHALL be drawn lashed across the frame of his raft with his cap over his face, so no face is ever shown, and the packet showing in his pocket; covered, as a heap of stones with a cross of two planks and the cap on it; robbed, as he was with the pocket empty. No blood and no wound SHALL be drawn. Every peer sees the same, and the drawing never changes the simulation.

#### Scenario: One picture for each choice
- **GIVEN** the drowned man's look
- **WHEN** it shows him as found and then each choice
- **THEN** it draws three different frames

### Requirement: A swimmer in a tube
A swimmer who clings to a raft's inner tube, or has an inner tube in hand, SHALL be drawn in one: its far half behind the body, its near half over it, in place of the plain swimmer's ring. Out of the water nothing is drawn. Solo: the same, offline.

#### Scenario: Solo, the raft breaks
- **GIVEN** one offline player whose raft breaks
- **WHEN** they cling to its tube
- **THEN** they are drawn in it

#### Scenario: A plain swimmer
- **WHEN** a swimmer holds no tube
- **THEN** only the ring is drawn

### Requirement: The smugglers' boat beached beside them
Every peer SHALL draw the smugglers' go-fast boat beached on the sand beside their figure, side-on with its bow toward them and its stern toward the nearer water along their row (east when both are as near or there is none), from frames of its own sheet in the master palette, outlined in black. It SHALL lie there only while their figure shows and go when they leave ("The smugglers come and go in their boat"). Drawing it never changes any state, and the same holds with exactly 1 player, offline.

#### Scenario: It lies toward the water
- **GIVEN** a crew standing on a beach with shallows 2 tiles to their west and none nearer to the east
- **WHEN** their boat is drawn
- **THEN** it lies west of them, its bow toward them

#### Scenario: A solo player sees it only by night
- **GIVEN** a single offline player on the far island where the smugglers stand
- **WHEN** the night comes, then the day, then the night again
- **THEN** the boat shows by night beside them and not by day, and it goes when they shove off

### Requirement: The last drawn shapes have frames
The tracks, a burning flare, a carried flame, the secret cay's glint and the broken compass SHALL each be drawn from frames of their own sheet, one still frame per look, in the master palette: the tracks by kind and the nearest of eight ways, the flare and the flame in two frames each, the glint small and full, and the compass's dial with sixteen needle frames. Drawing never changes their state, and the same holds with exactly 1 player, offline.

#### Scenario: A track points the way
- **GIVEN** an ambush track whose trail runs north
- **WHEN** it is drawn
- **THEN** it draws `ambush_n`, a frame of the tracks sheet

#### Scenario: The needle turns
- **GIVEN** the broken compass
- **WHEN** its needle points south
- **THEN** it draws the dial and `needle_4`

#### Scenario: A solo player at night
- **GIVEN** a single offline player, a catch track, a burning flare and a lamp in hand
- **WHEN** they are drawn
- **THEN** each draws a frame of its own sheet and none of their state changes

### Requirement: Speech bubbles keep clear of the HUD's windows
A speech bubble whose plate would lie under a HUD window or past the picture's side or top SHALL move sideways by the least that clears both, its tail still over the speaker and at least 6 px from the plate's side. When no such place is that near while it opens, the plate SHALL hang under the speaker by the same rule, tail up, clear of the interact prompt as well (right below it, where the prompt hangs there too), and stay there while there is room; with none there either its words take wider rows (up to 256 px) and it tries both places again, keeping those rows while it shows; and only when that fails too it stays as it was, centred over the speaker, or, when it is a teammate's, is not drawn until there is room (ui-shell "A friend's words are read whole or not drawn"). Side and rows are chosen while it opens; from then on "A bubble keeps its side and its shape" decides. Each peer does this for its own screen. The rule holds for exactly 1 player.

#### Scenario: Solo line beside the meters
- **GIVEN** a 1-player run, the player standing still 30 px right of the meters' window at its height
- **WHEN** they say a line whose plate is 166 px wide
- **THEN** the plate touches no HUD window and its tail is over the player

#### Scenario: Solo line with room
- **GIVEN** a 1-player run, the player in the middle of the picture
- **WHEN** they say a line
- **THEN** the plate is centred over them

#### Scenario: Solo line at sea
- **GIVEN** a 1-player run, the player on the raft with the crossing's bar right over them
- **WHEN** they say a line that would lie behind the bar
- **THEN** the plate hangs under them and stays there when the bar goes

#### Scenario: Solo long line at sea with a note open
- **GIVEN** a 1-player run at sea, a two-row line under the crossing's strip and the libreta's card under the raft
- **WHEN** they say a line of five rows
- **THEN** it is said in three wider rows, clear of both, and they do not change until it ends

#### Scenario: Solo line and the prompt under a rider
- **GIVEN** a 1-player run at sea, a prompt under the rider
- **WHEN** they say a line that has no room over them
- **THEN** the plate starts right below the prompt

### Requirement: What a bolt leaves at sea
A bolt of a crossing's squall that falls on a mast with its sail up SHALL be seen to burn it: flames along the yard for `LightningTuning.sea_fire_s` seconds, with dark smoke over them, then pale smoke for `sea_smoke_s`, both as every smoke is drawn, and from the end of the flames black rags on a charred yard in place of the torn sail. A sail torn by the squall's blow alone SHALL stay torn rags. A bolt on a mast whose sail is down SHALL leave smoke only. A bolt in the water SHALL throw up a column that falls back into a ring and is gone within a second, drifting as the sea does. Every peer draws it from the bolt it is told of, and nothing is sent for it. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, a sail left up
- **GIVEN** one offline player on a raft whose sail is set when the squall's first bolt falls
- **WHEN** the crossing goes on for 14 seconds
- **THEN** the yard burns for 7, smokes for 6 with black rags hanging, and then only the rags are left

#### Scenario: Solo, a sail lowered in time
- **GIVEN** one offline player who furls the sail between a bolt's mark on the mast and its fall
- **WHEN** it falls
- **THEN** the mast smokes, nothing burns and the furled sail is drawn whole

#### Scenario: Solo, a bolt in the sea
- **GIVEN** one offline player on a raft with no sail in a squall
- **WHEN** a bolt falls in the water
- **THEN** a column of water stands where it fell and is gone within a second

### Requirement: The mirror's light
While a player holds the hail of a route that asks for the mirror (the fishing boat's), by day under a clear sky and with the mirror in their bag, the glass SHALL show over their head on the carrier's side, catch the sun and throw a beam and a patch of light on the carrier where it is drawn, on and off fewer than three times a second. With "Reducir destellos" on it SHALL stay lit, small, and never blink. It SHALL end with the hold. Every peer SHALL show it for every player from what it already holds; nothing is sent for it. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, the hail at noon
- **GIVEN** one offline player beside the fishing boat at 12:10 under a clear sky with a mirror
- **WHEN** they hold the hail
- **THEN** the glass over their head flashes and the boat's side lights up with it, until they let go or the boat stops

#### Scenario: Solo, a fire at night
- **GIVEN** the same player at 20:15 beside a lit fire, the mirror still in the bag
- **WHEN** they hold the hail
- **THEN** no light of the mirror shows

#### Scenario: A teammate hails
- **GIVEN** a host and a client by the boat at noon
- **WHEN** the host's player holds the hail with a mirror
- **THEN** the client's screen shows the light over the host's player

### Requirement: A carrier keeps off the beach
A route's carrier that swims, sails or floats (the fishing boat, the dolphins, the stranded launch, the skiff, the rowboat, the family's boat) SHALL be drawn out from the shore cell it is called from, by the shortest step up to its own reach that leaves what floats of it wholly on water, or the one that leaves least of it ashore when none does: a boat's hull round its water line, a swimmer's whole picture. The ground SHALL be read at its driest, with every cell the tide uncovers at times as sand, whatever the tide is when the carrier comes into view, so that it lies in the same place on every screen and is not left on the sand when the sea goes down. A carrier that lies on the shore (a turtle being tended, the car on its drums) SHALL not move. The cell it is called from, and every rule read from it, SHALL stay the same. How it comes there and goes is "A sighting comes and goes". Drawing only.

#### Scenario: Solo, the boat off a straight beach
- **GIVEN** one offline player on a beach whose last cell of water is where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** all of its hull is drawn on the water, and it is called from the same place

#### Scenario: Solo, the boat comes in over a king tide
- **GIVEN** one offline player, the sea over the beach, and the fishing boat called at noon
- **WHEN** the sea goes down
- **THEN** all of the boat's hull is still on the water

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

### Requirement: Body gestures
Every composed figure SHALL have gestures made from its own frames, in its own skin and clothing colours: blink, look round, work, swing, eat or drink, hurt, talk, cheer, row (from the side, with an oar), sit, nap and carry. While a player stands, walks or runs, their body SHALL show what it does on every peer: a blow that lands on them, a swing, an item taken, eating or drinking, rowing, timed work (a hold, a build, the bench) and a line they say, in that order when two happen at once, but for a swing begun after the blow, which takes the body, so that no blade swings by itself; a player who does nothing blinks every few seconds and now and then looks round. A body SHALL be drawn turned to what it works on, takes or puts in, unless it is on the move, to what it swings at, walking or not, and to the way it faces when a swing hits nothing; at the raft, its site or its mend, which lie long to one side of their cell, it is turned to the nearest point of the middle row of the raft as it is drawn, and so is a companion who helps there. A body that stands still on its feet SHALL be seen to work for as long as its work goes on, whether or not its player holds the button, and not at a build that waits for materials or for the strength it asks for; one who walks, crouches or rests shows none, and the work goes on. Each knock on a build SHALL be the beat of the bodies that work it, from wherever they reach it, and of nobody who only stands by. A throw SHALL turn a thrower on their feet to who catches. Who catches SHALL turn to who threw before they take it, unless they are on the move; a ball caught for an out comes with no side. A player at a drum's or a teammate's weight has full hands, standing, walking or running, and keeps them so while the rope is taut, whatever they say; only a blow that lands on them and a swing of their own take the hands from it, for as long as they last. A gesture the feet hide SHALL end in its own time and not be shown at the next stop. With two crossings under way, each rider SHALL be seen to row on the one they ride. A rider tied to the raft and a player at the dominoes SHALL sit; a player who naps or sleeps outside a bed SHALL sit with their eyes shut. Gestures are drawing only and never move the body. All of it is the same with exactly 1 player, offline.

#### Scenario: A solo player takes a rain catcher down
- **GIVEN** a 1-player run, offline, whose player stands to the right of a rain catcher, facing away from it
- **WHEN** they hold interact on it
- **THEN** their body turns left and shows both hands at work until they let go, and their position does not change

#### Scenario: A swing at nothing
- **GIVEN** a solo player facing left with nothing in reach
- **WHEN** they swing
- **THEN** the arm and what they hold sweep to the left

#### Scenario: A sip on the way
- **GIVEN** a solo player who drinks as they set off
- **WHEN** they walk for a second and a half and stop
- **THEN** they stand still, and do not drink again

#### Scenario: Asleep in a bed
- **GIVEN** a solo player, parched, who sleeps in the family's bed
- **WHEN** their body is drawn
- **THEN** no mark of thirst or hunger shows over the bed, and it is back when they get up

#### Scenario: A client sees the host work
- **GIVEN** a host and a client, the host beside a rain catcher
- **WHEN** the host holds interact on it
- **THEN** the client draws the host with both hands at work, turned to the catcher, and stops when the host lets go

#### Scenario: A player left alone
- **GIVEN** a solo player who presses nothing for a minute
- **WHEN** their body is drawn
- **THEN** it blinks several times, looks round at least once and otherwise stands still, breathing

#### Scenario: A solo player naps
- **GIVEN** a solo player who starts a siesta away from any bed
- **WHEN** their body is drawn
- **THEN** it sits with its eyes shut, and the name tag is over the lowered head

#### Scenario: Every look has every gesture
- **GIVEN** a man, a woman, a boy, a woman with a belly and a uniformed soldier
- **WHEN** their looks are composed
- **THEN** each has every gesture in every facing it is drawn in, with no colour outside the palette, no half-seen pixel, and hands of its own skin

#### Scenario: A line said while hauling
- **GIVEN** a host who drags the client's downed player
- **WHEN** they say a line on the way
- **THEN** both peers draw them hauling, not talking, until they let go

#### Scenario: Solo, a blow struck with full hands
- **GIVEN** one offline player who carries a heavy find
- **WHEN** they swing a machete
- **THEN** the arm goes with the blade through the three steps of the swing, and then both hands are on the load again

#### Scenario: Running with a friend on the rope
- **GIVEN** a host who runs while they drag the client's downed player
- **WHEN** both peers draw them
- **THEN** both show their hands on the rope, at the pace of a run

#### Scenario: A throw to any side
- **GIVEN** a player who throws a ball or a gift to a teammate at any angle
- **WHEN** it leaves the hand
- **THEN** the thrower is drawn turned to the teammate

#### Scenario: Solo, before the raft
- **GIVEN** a solo player on the sand south of the raft's site, under the middle of the raft as it is drawn
- **WHEN** they work it
- **THEN** their body is turned up, to the raft, and not sideways to the site's cell

#### Scenario: Solo, what the raft's work costs
- **GIVEN** a solo player who builds the raft from any side of it, on a mild morning
- **WHEN** their Sed and their Energía fall for it
- **THEN** the word beside both is "obra" all the while, though they look at the raft and not at the site's cell

#### Scenario: Solo, Papo hammers too
- **GIVEN** a solo player with Papo, who helps at the raft's site from any place beside it
- **WHEN** the work goes on
- **THEN** he is turned to the nearest point of the raft as it is drawn, as the player is

#### Scenario: Two at the raft
- **GIVEN** a host and a client at the two ends of the raft's site
- **WHEN** both work it
- **THEN** on both peers each of them faces the raft, and so the other

#### Scenario: Solo, a job with nothing in it
- **GIVEN** a solo player beside a raft job that has none of its materials, with none in the bag
- **WHEN** they have pressed on it
- **THEN** their body stands with its arms down

#### Scenario: One works, one looks on
- **GIVEN** a host who works on the raft's awning from the work point, and a client who stands idle by its frame on the deck
- **WHEN** the knocks are heard
- **THEN** on both peers the host's body dips with each, and the client's does not

#### Scenario: The job goes on by itself
- **GIVEN** a solo player who has begun a mend with every input in
- **WHEN** they let go of the button and stay beside it
- **THEN** the work goes on and their hands go on with it until it is done

### Requirement: The six yachts
Each yacht SHALL be drawn at the size of the people who dive to it, in a 112×96 frame in the master palette, at least 80 px long: a wreck settled on the bottom, lying its own way, with weed up its side and with what it holds showing on deck while it is shut (a surfboard as tall as a person, a crate of cans, a toolbox, a furled sail, a rack of tanks, a box of flares); the same hull with its hatch forced and its goods gone once open; and a mast and a rail out of a bank of sand once buried. It SHALL lie in the water as every boat does: sorted with the bodies by its water line, cut there with the ripple on it, and see-through round a player or a creature behind it. No two hulls look alike and none carries a brand or a real country's flag. A painter in the repository draws them with no outside pack. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: Solo, each state is drawn
- **GIVEN** one offline player who opens three yachts
- **WHEN** the six are drawn
- **THEN** three show their open frame and three the bank of sand

#### Scenario: A solo player behind a yacht
- **GIVEN** one offline player swimming on the far side of a yacht
- **WHEN** it is drawn over them
- **THEN** it is see-through round them, and whole again when they swim round to its near side

### Requirement: Animals at one size beside a person
Every animal SHALL be drawn at a size that reads true beside a person of 16×28 px: the drawn length in its resting or swimming frame SHALL keep this order, each longer than the one before: rat, hutía, iguana no shorter than the hutía, dog, bull shark longer than the reef shark, tiger longer than the bull shark, sperm whale longest. A picture may be bigger than the creature's cell; the cell in the rules, its reach and its sight SHALL NOT change with the picture. With exactly 1 player, offline, it is the same.

#### Scenario: Three sharks
- **GIVEN** the reef shark, the bull shark and the tiger shark swimming east
- **WHEN** their first swimming frames are measured
- **THEN** the bull shark is longer than the reef shark and the tiger longer than the bull shark, and the reef shark is longer than a person is wide

#### Scenario: A rule is not a picture
- **GIVEN** a solo player beside a creature whose picture grew
- **WHEN** the creature strikes
- **THEN** its reach is the one in its data, unchanged

### Requirement: A body shows through the water
A water creature whose art entry sets `under_water` above 0 SHALL show that much of its body below the water line, with the water's colour laid over it, and above the line as before. On a crossing its picture SHALL be drawn over the sea and under the vessel's deck, so a body that passes under the boards is hidden by them. On an island it is sorted as every other creature. A creature with `under_water` 0, and people, are cut at the line. A creature playing its `hidden` frames shows no more than those frames hold. A solo player and every peer see the same.

#### Scenario: One offline player at the beach
- **GIVEN** one offline player on the sandbar and its reef shark in the shallows
- **WHEN** the shark is drawn
- **THEN** its fin stands above the line and its body shows below it, tinted, and the look keeps the depth of the other creatures

#### Scenario: One offline player on a raft
- **GIVEN** one offline player on a raft crossing with a hammerhead beside it
- **WHEN** the hammerhead is drawn
- **THEN** its picture lies under the deck's depth and over the sea's

#### Scenario: A land animal
- **GIVEN** a rat on the sand
- **WHEN** it is drawn
- **THEN** it has a drop shadow and no water line

### Requirement: Foam keeps no outline
In a creature's sheet, a drop of water or foam of at most 16 pixels that touches nothing else SHALL keep its foam colour, and only the animal SHALL carry the black outline. The art check and the unit test SHALL hold the same rule.

#### Scenario: A leaping needlefish
- **GIVEN** the needlefish's `leap` frames with drops beside the fish
- **WHEN** the sheet is checked
- **THEN** the fish's edge is black, the drops are white or pale blue, and the check passes

### Requirement: No protected emblem on an item
No item icon SHALL carry a red cross, and no picture of a thing in the world that holds medicines (the suitcase that spills on the sand). A cross that marks a medicine is green.

#### Scenario: The medicines
- **GIVEN** the prescription, the expired pills and the homemade serum
- **WHEN** their icons are read pixel by pixel
- **THEN** each has a green cross and none has a red one

#### Scenario: A new icon with a red cross
- **GIVEN** an icon with five red pixels in the shape of a cross
- **WHEN** the check reads it
- **THEN** it says where the cross is

#### Scenario: The suitcase
- **GIVEN** the four pictures of the suitcase
- **WHEN** they are read pixel by pixel
- **THEN** the first aid in it has a green cross and none has a red one

### Requirement: The game's own lines and the engine in the credits
The credits screen SHALL open, above every pack, with the game's own lines in the shown language: whose it is, that artificial intelligence helped make it, and that it is a work of fiction. It SHALL close, after the fonts, with Godot Engine and the whole text of its licence.

#### Scenario: The first lines and the last
- **GIVEN** exactly 1 player, offline, on the credits screen
- **WHEN** its text is read top to bottom
- **THEN** it begins with whose the game is, the AI line and the fiction line, and ends with Godot Engine's licence word for word

#### Scenario: In English
- **GIVEN** the language set to English
- **WHEN** the screen opens
- **THEN** the game's own lines are the English ones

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
A picture of a building or of standing scenery 40 px tall or more SHALL turn see-through, down to about a third, in a hole with a hard edge ("What lies behind a big picture shows") at each player, creature, person and pick-up that stands behind it and that this peer may see, and SHALL be whole everywhere else and whenever nobody is behind it. A creature or a thing the rules hide stays hidden: the picture opens for nothing this peer is not shown. A lower picture never does for whoever is behind it, only for what lies on the ground, but for a sign and the locker of a raft ashore, which open round them too. It is drawing only.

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
- **GIVEN** any two pictures of the bag with one outline
- **WHEN** they are drawn as somebody sees them who has no red, no green or no blue
- **THEN** enough of their pixels and of the lines inside them differ to tell the two

### Requirement: The bag's icons are drawn by a tool from no pack
The redrawn icons SHALL be painted from rows of palette letters by a tool in the repository that reads no outside pack and writes the same bytes on every run. It SHALL refuse a drawing larger than the 14×14 box, off the master palette, more than half outline or with another icon's silhouette, and its check SHALL fail when a tracked icon differs from what it draws. The folder's licence note names each of them as own work, and the credits stop naming a pack for an icon it no longer gives.

#### Scenario: Drawn again
- **WHEN** the tool runs twice on a checkout with no packs
- **THEN** both runs write the tracked icons byte for byte, the ones a solo player sees

#### Scenario: An icon edited by hand
- **GIVEN** a tracked icon changed outside the tool
- **WHEN** the tool's check runs
- **THEN** it fails and names the icon

### Requirement: Icons that need no name
An item icon SHALL be known without reading its name, on sand and in the bag's slot, at its real size: one silhouette, light from the top left, at least three tones and one telling detail. Items of a family SHALL share a body and differ in what a player has to tell apart: the glasses of rain water, sea water, distilled water and milordo are one glass with different things in it and beside it; the pot's stews are one bowl with different things on top; a net and a tangled net, a clean and a dirty baseball, ripe and green sea grapes, raw and roasted eggs, one feather and several, an empty and a full cooler keep their family and change enough to be told apart at a glance. Writing on an icon SHALL read nothing. A cross on a medicine SHALL be green: the red cross is an emblem protected by law. The icons are painted by a tool from the master palette, from no outside pack. Drawing only: a solo player sees the same icons.

#### Scenario: Rain or sea
- **GIVEN** a solo player with a glass of rain water and a glass of sea water in the bag
- **WHEN** they look at the two slots
- **THEN** both show the same glass, and the sea's water is darker and has a fish in it

#### Scenario: One bowl
- **GIVEN** the icons of the plain, the salted and the seasoned stew
- **WHEN** their bowls are read
- **THEN** the bowl is the same, pixel for pixel, and only what is on top differs

#### Scenario: A medicine
- **GIVEN** a solo player with the expired pills, the clinic's prescription or a homemade suero in the bag
- **WHEN** they look at its slot
- **THEN** its cross is green, and no red cross shows on it

#### Scenario: A row that does not fit
- **GIVEN** an icon written with a row of thirteen letters
- **WHEN** the painter reads it
- **THEN** it stops and names the row, and writes nothing

### Requirement: The officers' portraits
Captain Rodríguez and Lieutenant Delgado SHALL each have a 32×32 bust in the master palette with a closed black edge: shoulders that reach the sides, the bust running off the foot of the frame, a face modelled in light from the top left, and an expression of their own, his tired and hers awake. Neither resembles a real person, and neither carries a real insignia, rank mark, flag or lettering. A solo player sees the same portraits.

#### Scenario: A solo player is caught
- **GIVEN** one offline player in front of Captain Rodríguez
- **WHEN** his line shows in the talk panel
- **THEN** his portrait fills the panel's frame from side to side, cap and moustache clear at twice its size

### Requirement: Everyone in their own clothes
Every person who stands on an island with a name of their own SHALL wear a head no other person, player choice or soldier wears, and no two people SHALL share both head and clothes. What they wear says who they are: the president of the Comité in a housecoat and rollers, the inspector in a plate cap and tie, the fisherman in a sailor's cap and white beard, the mechanic in overalls, the nurse in scrubs, the pitcher in his uniform. The heads and clothes carry no real brand, club, party or uniform, and Tu pinta does not offer them. They are drawing only: the same person trades, talks and walks as before, for one offline player as for four.

#### Scenario: Two neighbours side by side
- **GIVEN** the look files of every person
- **WHEN** their standing frames are read
- **THEN** no two are the same picture, and each named person's head is worn by nobody else

#### Scenario: A solo player meets the lady of the cay
- **GIVEN** one offline player on the sandbar of a run where she lives
- **WHEN** she is drawn, and then talks
- **THEN** the figure by her palm and the one in the talk panel wear her blue headscarf and her long dress

### Requirement: Clothes cut from a tracked outfit
The tool that draws the companions' heads SHALL also cut outfits from a tracked one by a recipe of master palette colours: colours swapped above and below the belt, pixels taken away, and pieces laid on the cloth or over it, each drawn once a facing and raised by the walk's bob. The crouch, swim and lying cells SHALL come from the pose rules, and a second run SHALL write the same bytes. It SHALL refuse a piece off the palette, a colour never drawn, and an outfit that covers the four cells the arms of a gesture take their cloth from.

#### Scenario: The recipe rebuilds the clothes
- **WHEN** the tool runs twice from the recipe with no pack present
- **THEN** both runs write the tracked outfits byte for byte

#### Scenario: A print over the sleeve's shades
- **GIVEN** a recipe whose shirt prints a stripe over the sleeve's shades
- **WHEN** the tool runs
- **THEN** it is refused, naming the outfit and the cell, and nothing is written

### Requirement: The title's picture
Behind the title and every menu before a run the game SHALL draw Havana at sundown from the water: a sky with stars above and the sun half under the horizon, a bank of cloud that drifts across it and wraps with no seam, the shore left behind with its buildings and its castle's light, and a moving sea with the sun's road on it. The title and the other menus SHALL share one picture. Every colour is on the master palette, every pixel is a whole one of the 640×360 view, and the horizon SHALL stand above the menu and the description, so the sun and the shore are in sight with the menu open. It names no place, brand or person in writing. With exactly 1 player nothing differs.

#### Scenario: A solo player opens the game
- **GIVEN** the title screen
- **WHEN** it is drawn
- **THEN** the shore and the sun stand above the first button and the description's window, and the raft lies on the sun's road

#### Scenario: The same sea behind the lobby
- **GIVEN** the title screen and the backdrop of the other menus
- **WHEN** their materials are read
- **THEN** both are the same one

#### Scenario: The cloud wraps
- **GIVEN** the bank of cloud
- **WHEN** its first and last columns are read
- **THEN** the picture runs on from one to the other

### Requirement: What drifts past the raft is as big as it is
The castaway, the tangled turtle and the dolphins of a crossing SHALL be drawn at the size of the people aboard: the castaway in the players' own drawing, a grown person up to the chest in an inner tube with an arm up; the turtle and the dolphins as the first frame of their creature's own sheet. A piece wider than its lane SHALL stay centred on it, so the place it is grabbed from is the one it always was. A mat of sargassum SHALL read as weed: clumps of fronds lit from the top left over a dark tangle, on two beats, with no pure white. Drawing only, the same for a solo player.

#### Scenario: A solo player pulls the castaway aboard
- **GIVEN** exactly one player on a crossing, offline, with the castaway drifting down a lane
- **WHEN** he is drawn beside the raft
- **THEN** his head is as big as the player's, and the grab point is the middle of his lane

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

### Requirement: Eight heads that are told apart
The heads a player may pick before winning any SHALL be told apart from above by colour as well as by cut: no two of them share both their most used colour and their second, and none is drawn in the orange of the flares and the life vests. Their names in the picker SHALL say the colour that is drawn, in Spanish and in English. A pinta saved before keeps its head. Drawing only; a solo player picks from the same eight.

#### Scenario: A solo player looks through the picker
- **GIVEN** one offline player with nothing won
- **WHEN** they step through the eight heads
- **THEN** each is of another tone, and none is orange

### Requirement: The weather's colour comes on in seconds
When the weather changes, or a norte's clouds close over, the screen's tint SHALL go from the old weather's colour to the new one's over the weather data's `tint_ease_s` and end on it exactly; in no thirtieth of a second does its luminance change by more than 0.05. The sky's own tint (`WorldSky.tint()`) changes at once, as before, and it is what every rule and every peer reads; only the drawing eases, and what is drawn to match the screen (a fire's pool, a lamp, a lit window) follows the drawing. While a fade covers the screen the colour is the sky's at once. With exactly 1 player, offline, the same.

#### Scenario: A solo squall darkens the screen
- **GIVEN** one offline player at noon in calm weather
- **WHEN** a squall starts, runs and ends
- **THEN** the screen darkens over its `tint_ease_s` to exactly the squall's tint, and lightens as slowly back to calm's

#### Scenario: No rule waits for the screen
- **GIVEN** a hurricane that has just started
- **WHEN** the sky's tint is read in that same frame
- **THEN** it is already the hurricane's, while the screen is still on its way

#### Scenario: An island reached under a norte
- **GIVEN** one offline player who sails to an island whose norte is at the cloud level
- **WHEN** the fade clears
- **THEN** the sky is grey from the first frame

### Requirement: A storm's gusts are seen
While a squall or a hurricane blows, its wind SHALL come in gusts: a front that crosses the island from east to west every few seconds, whose strength at a place and a moment is a pure function of the day clock and the place, so every peer sees the same gust with nothing sent. In a gust the rain thickens, a pale sheet with a leaning ragged edge goes by, wind streaks fly in bunches, the palms bend further, and leaves, sheaths and fronds are torn off land where something grows, never off the sea. The pale sheet and the thick rain SHALL be drawn only of the gusts that came into the view since the storm broke; the streaks, the palms and the sound of one already in it are as ever. Between gusts a streak or two fly alone. `StormOverlay.gust_rose` tells a gust's arrival over the viewer once. The rain keeps to its share of the view. Drawing only.

#### Scenario: One gust for everything
- **GIVEN** one offline player on an island with palms in a squall
- **WHEN** a gust crosses the view
- **THEN** the thick rain, the bunch of streaks and the palms' deepest lean go west together

#### Scenario: The storm breaks
- **GIVEN** one offline player and a warned hurricane
- **WHEN** it comes in while a gust is half way across the view
- **THEN** that gust's sheet and thick rain are not drawn, the next one's come in from the east side, and the sea is no paler than it was the frame before

#### Scenario: Nothing flies off the sea
- **GIVEN** one offline player on a raft crossing in a squall
- **WHEN** gusts cross the view
- **THEN** the rain and the streaks show them, and no leaf flies

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on, in a hurricane
- **WHEN** the storm is drawn
- **THEN** no streak, no sheet and nothing torn off is drawn, the palms lean without swaying, and the rain falls as before

### Requirement: The hurricane is seen coming
Through a hurricane's warning every screen SHALL show a build-up of its own, from `hurricane_ramp.tres` and the sky state every peer already has: a green veil that deepens in whole steps, a sea that goes slack, and no wind, no rain and no moving palm, until its last `arrive_s` seconds; then the cloud's edge crosses, the light rain and the first wind come, and the palms begin to bend. While it blows its rain SHALL be its own overlay, faster, thicker and flatter than the squall's, with longer streaks, closer gusts and more torn off the land. After it the veil and a light rain step back out as after a squall. The horizon's line, the countdown and what the player says are unchanged. Drawing only.

#### Scenario: Dread, arrival and blow
- **GIVEN** one offline player on the storm key in a clear sky
- **WHEN** the hurricane is warned, then nearly due, then falls
- **THEN** the sky greens in steps over a slack sea with not a palm moving, then the first rain and wind come in its last seconds, then rain flies almost flat and the palms bend further than in any squall

#### Scenario: Two storms, two looks
- **GIVEN** the shipped data
- **WHEN** the squall's rain and the hurricane's are compared
- **THEN** every plane of the hurricane's goes further to the side for each row it falls than the squall's

### Requirement: Rain lands on what is under it
Each drop's splash SHALL be drawn as its cell takes it: a crown on open ground, a ring on water, a hard bounce on a roof. Inside a gust there are half as many again.

#### Scenario: Shore, sea and roof
- **GIVEN** one offline player by a roofed hut on the shore in a squall
- **WHEN** the rain falls over the view
- **THEN** crowns show on the sand, rings on the sea and bounces on the roof

### Requirement: Thunder far off lights the sky
When the thunder of a storm rolls and no bolt of this island's or this crossing's lightning is due, the screen SHALL light faintly from the top in two short pulses, less while the storm is only coming, never more than two in a second. `StormOverlay.sky_flickered` tells it. Not with "Reducir destellos" on. Drawing only.

#### Scenario: A squall's thunder
- **GIVEN** one offline player in a squall
- **WHEN** the thunder plays
- **THEN** the sky lights twice, faintly, and is as before within a quarter of a second

#### Scenario: Reduced flashes
- **GIVEN** the same with "Reducir destellos" on
- **WHEN** the thunder plays
- **THEN** the light of the screen does not change

### Requirement: The vessel rides the sea
On a crossing every hull, the shared deck or each rider's board, SHALL be drawn riding the sea: it rises and sinks and rolls in whole pixels, in steps read from the crossing's clock and plan. It is a slow wave on an easy sea, a harder one while the weather has the sea up and in the 12 s before a squall's blow, and a faster and harder one in the blow; the count of waves SHALL never jump from one to the next. The big swell SHALL lift and roll it as it goes under, a row of boards one after another: the first as the swell lands, each of the others as the crest gets to it, and whoever swims beside one with it. A roll moves each column of the hull's picture by whole pixels round its middle while the water line stays where the sea is; the picture is never turned, scaled or repainted. How far each vessel moves is data: a car less than a raft, and a board does not roll.
One answer, `CrossingRide.at(crossing, point)`, SHALL say how far a thing on the planks at a point is drawn from its place, and the deck, the boards, the mast and its sail, the stove, the fittings, the leaks, the fisherman, the companions, a creature on a rider's head and the riders aboard all take it. It works for any picture of any vessel. No body, node, rect or point of the crossing moves, nothing is sent, and a late joiner's hull is on the same step for the same clock. The ride is motion, not a flash: it stays with "Reducir destellos" on. A solo crossing rides the same.

#### Scenario: A lone rider on an easy sea
- **GIVEN** one offline player on a raft with a mast, a stove and a leak
- **WHEN** 7 s of an easy sea go by
- **THEN** the deck, the mast, the stove, the leak and the player are drawn moved by the same whole pixels at every step, one pixel up or down and one of roll at most, and the player's body, the mast's point and the deck's rect have not moved

#### Scenario: The sea gets up
- **GIVEN** one offline player on a raft with a squall 20 s ahead
- **WHEN** it is 12 s away, and then blows
- **THEN** the raft rides harder, and then harder and faster, and no step is more than two pixels from the one before it but for the blow itself

#### Scenario: Any vessel
- **GIVEN** crossings by raft, by boat, by car, on the turtle and on boards, each with one offline player
- **WHEN** each is drawn through a whole cycle
- **THEN** each rides within what the tuning gives its vessel, the boards ride out of step with one another and none of them rolls

#### Scenario: The same step on both screens
- **GIVEN** a host and a client in a raft crossing
- **WHEN** both draw it at the same plan time
- **THEN** both show the deck on the same step and the same roll

#### Scenario: Four boards and a swell
- **GIVEN** four riders on a row of boards and a swell called from the west
- **WHEN** it lands and runs on
- **THEN** the westernmost board rises as it lands, alone as with one offline player, and each of the others with the crest under it, none before

### Requirement: Blows and what they throw up
When something strikes a hull, or a wave breaks over it, every peer SHALL show it in the frame in which the crossing counts it. A rock: the hull is thrown back off it and settles in under half a second, a splash and splinters fly from where it struck, and the rock goes round the hull on the side nearer to it and on astern. Debris: a lighter blow, and it comes apart in two halves that go under. A squall's blow: spray over the windward side, water across the planks and the hull thrown to leeward. A waterspout: the hull is spun about in place with water over all of it. The big swell: water breaks over the side it comes from and runs across. A loss of integrity at once that none of these explains (a shark, the tiger, a boarding boat): the hull jolts away from it. The camera of a rider aboard shakes with each, by "Temblor", and by half for a blow on another's board.
`CrossingHits` SHALL tell the kind and the place of each (`struck`). It reads the plan, the clock and the integrity that each peer has; nothing is sent, and one who comes later is shown nothing that is over. With "Reducir destellos" on, the splashes are drawn fainter and nothing blinks. Nothing drawn here changes a hit, a time, a lane or a loss. With exactly 1 player, offline, it is the same.

#### Scenario: A lone rider hits a rock
- **GIVEN** one offline player on a raft and a rock in a lane that meets it a tile east of its middle
- **WHEN** its time comes
- **THEN** the rock is drawn touching the bow, water and splinters fly, the raft recoils west and is level again within half a second, the rock goes by along its east side, and the raft lost what the crossing says and nothing more

#### Scenario: Debris and one that goes by
- **GIVEN** one offline player on a raft, debris in its lane and a rock two tiles clear of it
- **WHEN** both have passed
- **THEN** the debris is in two halves that sank astern, and the rock never left its place

#### Scenario: Two screens, one rock
- **GIVEN** a host and a client on a raft and a rock that hits it
- **WHEN** both draw it
- **THEN** each shows one blow, once, and the rock goes round the same side on both

#### Scenario: Who comes later
- **GIVEN** one offline player whose crossing's looks are built after a rock struck
- **WHEN** they are drawn
- **THEN** no splash, no recoil and no splinter is shown

### Requirement: A broken vessel goes down in stages
A hull that a player sees break SHALL not be gone in a frame: the raft comes apart in two halves that go under from the break outward, a board snaps across, a boat and the car go down by one end, and La Vieja dives head first; the water boils where they went. Of a raft its planks and the sail's rag, of a board a plank and a rag, of a boat its planks come up and are carried astern; the car and the turtle leave nothing. While a raft can still be floated again, two tubes and a rag SHALL stay where it sank to say so (no wood: that is what it asks for), and when it is, it comes up out of the water in steps. The rules have already taken the deck away: no one can stand on, reach or take any of it. `CrossingWreck` tells when a hull broke and when the water closed over it (`broke_up`, `went_under`). One who comes later sees only what still floats. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's raft breaks
- **GIVEN** one offline player on a raft with a sail, all it needs to be floated again still possible
- **WHEN** its integrity comes to 0
- **THEN** its two halves part and are under within 2 s, bubbles rise, planks and the sail's rag drift astern and go under, and two tubes and a rag stay

#### Scenario: Floated again
- **GIVEN** that wreck
- **WHEN** the player lashes it together again
- **THEN** what floated is gone and the raft comes up from under the water in steps to where it rides

#### Scenario: Coming to a wreck
- **GIVEN** a raft that broke before a player joined
- **WHEN** they first see it
- **THEN** two tubes and a rag float there and nothing goes down again

### Requirement: The sail is cloth
A set sail SHALL be drawn as cloth in the air there is: its belly breathes by one or two whole pixels in a light air and is fuller in a wind, the whole cloth ripples from a squall's warning to the end of its blow, and it hangs narrow and still in a weather whose air stands still. Furling and setting SHALL take three steps, a sail that tears goes in shreds with bits of tarp blown to leeward, and torn rags stir. The yard sways a pixel against a heavy roll. The sail's picture is moved in pieces and never repainted, and which sail there is stays the crossing's to say; a change that happened before the player came is shown done. With "Reducir destellos" on the flying bits are left out. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's sail in a squall
- **GIVEN** one offline player on a raft with the sail set in a light air
- **WHEN** a squall is warned, the player furls the sail, and sets it again after the blow
- **THEN** it breathes, then ripples, then goes up to the yard in three steps, and comes down again in three

#### Scenario: No wind
- **GIVEN** one offline player on a raft with the sail set and the fog down
- **WHEN** 5 s go by
- **THEN** the sail hangs still, narrower than with a wind in it

### Requirement: The sargassum holds the vessel
While a mat of sargassum holds a hull, tufts of it SHALL hang at its bow and sides, caught one after another as the mat goes under, a step behind the hull as it rides; its wake is half as long and its bow makes no ripple. In the last moments of the hold the tufts let go one by one, pass under the hull and are left astern. How long it lasts is the crossing's own hold, read from the plan; a mat that goes by catches nothing. `CrossingWeed` tells the first catch and the last tuft gone (`caught`, `let_go`). With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's raft runs into weed
- **GIVEN** one offline player on a raft and a mat in its way
- **WHEN** it catches the raft and the crossing's hold runs out
- **THEN** six tufts hang on the raft within a second, its wake is short all the while, and they have all let go when the hold is over and the wake is whole again

#### Scenario: One that misses
- **GIVEN** one offline player on a raft and a mat clear of its sides
- **WHEN** it goes by
- **THEN** nothing hangs on the raft and its wake does not change

### Requirement: The gulls fly each their own way
The gulls that go along with a vessel SHALL each beat its wings at its own pace, glide between beats for its own time, and drift in a slow round about its place at its own height, so no two flap as one; each leaves a small shadow on the water. Every 12 to 20 s one of them SHALL go over the vessel to its other side in 1.5 s and stay there. All of it is each peer's own drawing: where a gull keeps station and what scares it do not depend on it, nothing is sent and no game die is rolled. With exactly 1 player, offline, it is the same.

#### Scenario: A lone rider watches the gulls
- **GIVEN** one offline player on a raft with three gulls beside it
- **WHEN** 30 s go by with no threat
- **THEN** the gulls' frames are seldom the same, each has glided, each stayed within 10 pixels of its place but for one or two that went over the raft and stayed on the other side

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
A raft, its build site and the other balseros' raft SHALL be drawn over the sand and under every person, creature, item and shadow, so nobody who walks by or over them is hidden. What is built on a beached raft lies on it and under people too, but for what stands up on it: the locker, the stove, the lamp and a job under way SHALL each be drawn in its own row among people, by its foot, over who stands above it and under who stands below, and the locker SHALL open round whoever is behind it, as a tree does. The other balseros' raft SHALL lie on five by three tiles of free ground of their camp with no palm in front of it when the camp has such a place, else as near to that as it has, with nobody standing on it and nothing growing through it. Drawing only; interaction and collisions do not move. The same holds with exactly 1 player, offline.

#### Scenario: A solo player walks behind their raft
- **GIVEN** one offline player and a built raft on the sandbar
- **WHEN** they stand north of it, where its picture is
- **THEN** they are drawn whole, over its boards

#### Scenario: A solo player at the raft's box
- **GIVEN** one offline player and a beached raft with a locker
- **WHEN** they stand right below the box, and then right above it
- **THEN** they are drawn whole before it, and then it opens round them

#### Scenario: A solo player at the raft's lamp
- **GIVEN** one offline player at night and a beached raft whose lamp burns
- **WHEN** they stand right below the lamp, and then right above it
- **THEN** they are drawn whole before it, and then it burns before them

### Requirement: What other people sailed is told apart
The rafts and gear left ashore SHALL be drawn at people's size and tell their story without a sign: the blue raft with a house door for a deck and something nailed to it (96×64), the empty raft with a white sheet of plywood and a mast's stump (96×64), the same raft with a wide orange cross sprayed on it, a bicycle bolted over two drums (72×56), a skiff's upturned bow under cut branches, tied to its stake, with an oar and a bailing tin (56×32), and three rollers with a coil of rope and a tin of tar (72×40). Drawing only, and the same for one offline player.

#### Scenario: Solo finds the marked raft
- **GIVEN** one offline player who has seen the empty raft
- **WHEN** they come to one the patrol has marked
- **THEN** it is the same raft with an orange cross of more than 150 px over it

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

### Requirement: What lights up lights up where its picture has it
A light, a glow or a smoke that the game draws over a picture SHALL fall on the part of the picture it belongs to: the generator's bulb on the bulb painted under its roof and its smoke at the mouth of its chimney; the radio's dial, powered or on the air, on the dark window of the set in the cave's mouth, and its waves and notes at the tip of its aerial; the flame of the buoy's lamp behind that lamp's glass; the dark lighthouse's flame inside its lantern. The picture SHALL show each of them unlit. What burns SHALL not be darkened by the night's tint. Each peer draws it from the state it already has: nothing is sent, and no light's reach, no noise and no patrol reads it.

#### Scenario: The glass under the flame
- **GIVEN** the tracked pictures of the generator, the cave, the buoy's sign and the lighthouse
- **WHEN** the pixel under each light's place is read
- **THEN** it is the unlit glass of that lamp or dial

#### Scenario: One player starts the generator
- **GIVEN** one offline player at the hotel's generator with a jug of fuel
- **WHEN** it runs
- **THEN** its bulb burns, its smoke leaves its chimney, and it lights the hotel as far as before

### Requirement: What cooks, catches and is pried is drawn
What roasts over a fire SHALL hang on a spit, two forked sticks and a bar that stand while something is on it, each piece at its own icon's size. The pot on a raft's stove SHALL be the pot of the fire ashore, with its levels of broth. A creature tangled in a thrown net SHALL be drawn under a draped net of knotted cord, wide enough for it, whose leads lie at its feet wherever it is drawn. The freighter's plate SHALL show as many of its four nails as the share still in it, and lie slid off its hole with none. The pictures SHALL be own work painted by `tools/art/trastos.py`, which writes the same bytes on every run, in the master palette. Drawing only, on every peer, from the state already there.

#### Scenario: A solo player roasts a fish
- **GIVEN** one offline player at a lit fire with a raw fish in hand
- **WHEN** they put it on
- **THEN** a fish as big as in their bag hangs on a bar over the flame, and with nothing on it there is no spit

#### Scenario: A solo player nets a crab
- **GIVEN** one offline player and a crab
- **WHEN** the net falls on it
- **THEN** the small net is drawn over it with its leads at the crab's feet until it is free

#### Scenario: The last nail
- **GIVEN** the freighter's plate with nails left
- **WHEN** the last pull takes them
- **THEN** the plate is drawn slid off, with four empty holes

### Requirement: Things at a person's size
A thing that people use, open, read or lie on SHALL be drawn at its size beside a person of 16×28: a workbench at least two people wide and no taller than one, a chest low and wider than a person, a fridge and the tide's staff taller than a person, a bed and a hammock a person fits in, a sailing board longer than its rider. Every sign SHALL be wider than a person and stand clear of the ground, each look with an outline of its own. A picture SHALL grow up and to its sides from the place where the thing stands: no cell, reach, seat, collision or state follows the picture. The pictures are painted by a tool from no outside pack, the same every run. A solo player sees the same things at the same sizes.

#### Scenario: A solo player's camp
- **GIVEN** a single offline player with a workbench and a sign beside them
- **WHEN** both are drawn
- **THEN** each stands bottom-centre on its own place, the bench is at least 32 px wide, and neither has moved

#### Scenario: A chest beside a person
- **GIVEN** the chest's two looks
- **WHEN** they are measured
- **THEN** shut it is wider than a person and at most six tenths as tall, and open its lid stands higher

#### Scenario: A solo rider on a board
- **GIVEN** one offline player on a board's crossing
- **WHEN** the board and its wake are drawn
- **THEN** the board they stand on is still two tiles, the picture reaches past both ends, and the ripple and the wake start at the drawn nose and tail

### Requirement: Each slogan has its wall
Every slogan of `game/resources/consignas.tres` SHALL name the wall it is painted on (`ConsignaData.look`, a key of `StructureArtData.sign_looks`), and no two SHALL share one. A wall SHALL show a word of its slogan and, under it, the slogan's mark in charcoal, so that the found note's order can be matched by sight. Reading a wall is still what counts for the order.

#### Scenario: A solo player with the found note
- **GIVEN** one offline player on an island with slogans, who has read that the rooster comes first
- **WHEN** they walk by the walls
- **THEN** the wall with a rooster under its word is the one to read first

### Requirement: What is dug or pegged out is ground
A dug pit, a hidden cache and the plot of a thing to be built SHALL be drawn as marks in the ground: decals with no closed outline of their own, while what stands or lies in them (pegs, crossed sticks, a rag, a tied cloth) keeps its line. In a dug pit and in an emptied cache the dark SHALL be the biggest shape, under a lit far wall, and the two SHALL be told apart by shape: the pit as long as a person, the emptied cache smaller, with its sticks and its rag thrown beside it. A solo player sees the same.

#### Scenario: A lone digger tells the two holes apart
- **GIVEN** one offline player who dug a pit with the shovel-oar and emptied a hidden cache
- **WHEN** both are drawn
- **THEN** both show a dark hole flat on the sand, the pit is the wider one, and only the cache has the sticks and the red rag beside it

### Requirement: A state is read first
The look that says what a thing holds or does SHALL differ from its other looks in the brightest or the darkest shape of the picture, not in a few pixels: bait, a catch and a torn side in the fish trap (the ground shows through a robbed one), whole tiles in the open domino box, the sleeper's head and body under the bed's net, each page laid in the manual. Writing that a player must read SHALL reach 3:1 against its board. What drifts by on the crossing SHALL be drawn as something afloat: flowers thrown on the water lie cut and flat, never as a growing plant.

#### Scenario: A solo player comes back to their trap
- **GIVEN** one offline player's fish trap
- **WHEN** it is empty, baited, holds a catch and is robbed
- **THEN** each look is a frame of its own, and only through the robbed one is the sand seen

#### Scenario: Flowers on the crossing, solo
- **GIVEN** one offline player on the crossing
- **WHEN** the flowers drift by
- **THEN** the picture is three cut flowers lying on the water, not the shore's tuft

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
A picture that turns see-through round whoever stands behind it SHALL do the same round a sign, a chest, a box of dominoes and a heavy find, and round what lies on its own row inside its width. The hole SHALL be cut on the pixel grid in two hard steps, with no fade: three tenths of the picture left inside, and a closed edge of one pixel in the outline's tone where the picture is, one edge for holes that meet. Round a find it SHALL be no bigger than the find's own picture and its edge. What is concealed SHALL open nothing. A lower picture that still hides the ground behind it (24 to 40 px tall) SHALL open round loose items and those same things only, never round a person, who shows over it. A sign and the locker of a raft ashore are the exceptions: each SHALL open round people, creatures, what is built and what lies on the ground alike, whatever its height, from the first pixel behind where it is drawn, and not for whoever stands clear of its top. The beached car, the shrine and the other Ánimo places, the comité's porch, a well that stands, the wedding's arch and the signs SHALL turn see-through as the places do, each sorted with the people by its foot; the comité's light lies on the ground under them, and the promise's candle is drawn before the shrine. Each peer reads its own screen, nothing hidden from a peer opens a circle, and it changes nothing of play.

#### Scenario: The bus stop's sign, solo
- **GIVEN** one offline player and a sign one cell behind the bus stop
- **WHEN** the island is drawn
- **THEN** the bus stop is opened round the sign, by a hole as big as the sign's picture and one pixel more on each side

#### Scenario: Solo behind a low sign
- **GIVEN** one offline player, a lit fire and a loose fish behind a sign that has a palm beside it
- **WHEN** the island is drawn
- **THEN** the sign is opened round all three

#### Scenario: Somebody behind the bird colony
- **GIVEN** a person and a loose egg behind the bird colony
- **WHEN** it is drawn
- **THEN** it is opened round the egg and not round the person

#### Scenario: Solo behind the shrine
- **GIVEN** one offline player at the Virgencita's shrine who has made their promise
- **WHEN** they walk round behind it
- **THEN** the shrine is drawn over them and opened round them, and the burning candle is seen before its stones

#### Scenario: Solo behind the raft's box
- **GIVEN** one offline player and a beached raft with a locker
- **WHEN** they stand 8 px behind the box, and then 8 px before it
- **THEN** it is opened round them, and then it is whole

### Requirement: Ground one tile wide is a strip
Where a cell's neighbour across a side counts for the cell's layer while neither corner of that side does (Land edges), the two SHALL still be drawn joined: the cell takes a thin piece, the tile of its own corners with an arm to each such neighbour, about half a tile wide, whose edge meets the neighbour's on the same pixels, and whose two banks never swell or draw in at the same place. The sand SHALL have a thin piece for each of the 31 ways a mask and such sides go together, and the foam a row for each, along the strip's sides and never across the way it goes on, and in every frame at least a quarter of the tile SHALL stay dry between the two banks. The rock, the shingle, the cliff, the hammock, the mangrove's mud and the buoy's deck SHALL have them too, cut to the sand under the cell so that no pixel of a ground hangs over the water, with the rim, the lip and the face over the water that their other tiles have. On whole sand such a ground SHALL end in a short nose that draws in, but for the deck. A cell with no such neighbour SHALL keep the tile it had, so a lone cell is still an islet; the scrub SHALL have no thin pieces, so a row of single bushes stays a row of bushes. A tide pool SHALL stand by itself: no arm leaves its cell and none reaches it. Drawing only: the grid, the steps, the tides and every roll are unchanged, and with exactly 1 player nothing differs.

#### Scenario: A strip that turns and forks
- **GIVEN** a strip of beach one tile wide in the shallows, with a bend, a fork and two ends
- **WHEN** its sand and its foam are picked
- **THEN** every cell of it takes a thin piece with an arm to each neighbour of the strip, and its foam that piece's row

#### Scenario: Any two land cells side by side touch
- **GIVEN** two land cells side by side, and the ten cells round them land or water in every arrangement
- **WHEN** both sand tiles are read along the side they share
- **THEN** they are drawn on the same pixels of it, and on at least one

#### Scenario: Mud never hangs over the water
- **GIVEN** a cell of mangrove mud, and the eight cells round it water, sand or mud in every arrangement
- **WHEN** its mud tile and the sand tile under it are read
- **THEN** every pixel of the mud lies on a pixel of the sand

#### Scenario: A vein of rock
- **GIVEN** a row of single rock cells across whole sand
- **WHEN** they are drawn
- **THEN** they are one vein with a rim, which ends beside mud and goes on into shingle, its kin

#### Scenario: The last bar, solo
- **GIVEN** one offline player on the last bar with two of its three tides in
- **WHEN** the sand that is still dry is drawn
- **THEN** every dry cell touches the dry cells beside it, so the way along the bar can be read off the picture

#### Scenario: A row of bushes
- **GIVEN** five scrub cells in a row on the beach, with no other scrub beside them
- **WHEN** they are drawn
- **THEN** each is a whole bush by itself

#### Scenario: The top of the wave
- **GIVEN** a strip of beach one tile wide, and the eight frames of its foam
- **WHEN** the foam's reach up the sand is read where the strip goes on into the next cell
- **THEN** at least four pixels of sand are dry in every frame

#### Scenario: A point of a slab
- **GIVEN** a wide slab of rock on whole sand, with one single cell of rock against each of its sides
- **WHEN** they are drawn
- **THEN** each is a short point that widens into the slab and ends in a nose, less than half as large as the round end of a strip of sand

#### Scenario: No pebbles on a vein
- **GIVEN** a bank of rock on whole sand with a vein leaving by its straight side
- **WHEN** the pebbles at its foot are placed
- **THEN** the cell the vein leaves from has none, and the straight sides beside it may

### Requirement: A tide pool by the rock has a rim of stones
A tide pool with rock on any of its four sides, on the island as it was built, SHALL be drawn as still water in a ring of uneven stones, with gaps; any other pool SHALL keep its wet lip of sand and its three stones. The tide SHALL NOT change which of the two a pool shows. Drawing only: what a pool holds and gives is unchanged, and a solo player sees the same pools as any peer.

#### Scenario: Pools on a reef, solo
- **GIVEN** one offline player on a reef with tide pools in the shallows against its rock
- **WHEN** the island is drawn, dry and with the rock beside the pools under water
- **THEN** each pool shows the ring of stones both times, and no neck of sand joins it to the rock

### Requirement: What says it lies on the ground is drawn lying
The note the last run left, the note that gives the slogans' order and the clue to the padlocked box SHALL each be drawn as what their words say they are: a page under a stone, or a plank somebody scratched. Each picture SHALL be at least 12 px high and lower than the 24 px from which a picture hides what lies behind it. The plank SHALL show no number: the answer is in its words. Drawing only: where they are and what they say does not change.

#### Scenario: Solo, on the weather buoy
- **GIVEN** exactly one player, offline, on the weather buoy, the box's clue one cell from the mast
- **WHEN** the island is drawn
- **THEN** the 68 painted on the mast is whole, and the clue is a plank on the deck

#### Scenario: Solo, on the first beach
- **GIVEN** a 1-player run on the sandbar
- **WHEN** the player looks beside the hut
- **THEN** the hut's board stands on its post and the last run's note is a page under a stone

### Requirement: Words written on a thing
Where a place's words are on the thing that stands there (a boat's name, a paper on a door, a scarecrow's cardboard, a bus stop's board), the thing's picture SHALL be the sign: no board SHALL be drawn before it, and the player SHALL read it from the thing's foot, within the reach of any other sign. How a sign is drawn SHALL NOT change the island's text, its hash or its rows, so the same seed deals the same island. A sign that is a board of its own (the raft for sale, the hut's note) keeps its post.

#### Scenario: Solo, the refrigerator
- **GIVEN** exactly one player, offline, on a reef where the refrigerator ran aground
- **WHEN** the player walks up to it
- **THEN** no signpost stands before it, the prompt reads "[E] Mirar" at its foot, and it opens the words of the paper on its door

#### Scenario: The same island
- **GIVEN** a run seed
- **WHEN** the island is built before and after a picture is told that it carries the words
- **THEN** its rows and its hash are the same

### Requirement: Animals have a picture for their moments
The feral dog, the rat and the iguana SHALL have pictures of their own for a warning and a bite; the moray, the sea snake and the boa for a bite; the dogs, the rat, the hutía, the iguana, the moray, both snakes, the four sharks, both crocodiles, the pelican and the frigatebird for a death: thrown, then lying. A bite SHALL open its jaws on the way out and have them shut on the way back. None of these animations SHALL have more than four different pictures, and none SHALL loop. An animal that runs in to bite SHALL be drawn in one leap for the whole run and SHALL bite once, where the run ends, and never because a blow sent it back. A shark that strikes SHALL be drawn turned to the one it struck, with its mouth on them, for as long as the picture of its strike lasts. No animal SHALL be drawn stretched: a boss is as large as its own sheet. The crocodiles, hidden, SHALL shut their eyes now and then. With exactly 1 player, offline, all of it is the same.

#### Scenario: Solo, a rat
- **GIVEN** one offline player beside a rat
- **WHEN** it warns and bites
- **THEN** its back goes up as the warning fills, it stretches out with its mouth open onto the player, and its teeth are shut as it goes back

#### Scenario: Solo, a dog's spring
- **GIVEN** one offline player and a feral dog that crouches
- **WHEN** it springs and reaches them
- **THEN** it is one leap with its jaws open all the way in, and one bite as it lands

#### Scenario: Solo, a shark's bite
- **GIVEN** one offline player who swims, bleeding, and a shark that circles them
- **WHEN** it strikes and swims away
- **THEN** its open jaws are seen on the player first, and only then does it turn

#### Scenario: Solo, a dog that dies
- **GIVEN** one offline player who kills a feral dog
- **WHEN** the blow lands
- **THEN** the dog is seen thrown with its legs under it, then on its side, and not upside down

#### Scenario: An eye on the water
- **GIVEN** a crocodile in hiding
- **WHEN** three seconds pass
- **THEN** its eyes shut once and open again

### Requirement: A dive has its four pictures
The pelican and the frigatebird SHALL dive in four pictures: they fold, fall with the wings shut, take the thing with the head down, and come up with the wings open. The one with the head down SHALL show only over water; over sand or a deck the fall SHALL be held in its place.

#### Scenario: Solo, over the water and over the sand
- **GIVEN** one offline player and a pelican that dives, once over the water and once over the beach
- **WHEN** it reaches the bottom of its dive
- **THEN** over the water its tail and its feet stand out of the splash, and over the beach no part of it goes into the sand

### Requirement: A swing, then its blow
The swing of a player on their feet SHALL be drawn on every peer in three steps, in time with the body's own swing gesture: what they hold goes back, the stroke crosses at once with the tool at its far end, and a thin trail hangs while the arm comes down. The tool and its trail SHALL be seen only while the body that swings is: when a blow, a fall or anything else takes the body out of the swing, both end in that frame. A blade cuts, a spear thrusts and a bare hand jabs, the way the swinger faces or towards what is struck; the tool SHALL be its own icon drawn in quarter turns, with no blurred pixel. The hit itself SHALL be dealt on the host at the press, or, for a swing that found nobody then, as its stroke crosses (player-movement "The attack button"); such a stroke SHALL be turned toward what it struck on every peer whose drawing of that swing is still in its stroke; an arm already on its way down stays as it is. What is seen of it on the creature (its flash, its spark, its squash, the loot flying out, the puff of its death) SHALL wait until the stroke is seen to land, about a tenth of a second; a creature killed by a swing stays as it was seen until then ("A death is seen"). A guest whose own screen showed a miss SHALL see the same as soon as the host says that it struck. A harm that comes from no swing SHALL show at once. A weapon thrown to land SHALL leave the hand once and be drawn flying to where it lies. The same with exactly 1 player, offline.

#### Scenario: Solo, a knife on a shark
- **GIVEN** a 1-player run, offline, with a reef shark in reach
- **WHEN** the player swings and hits
- **THEN** the shark loses its health on that tick, the arm is seen going back, then the stroke, and only then does the spark show over the shark

#### Scenario: No swing under way
- **GIVEN** a solo player who is not swinging
- **WHEN** a trap harms a creature
- **THEN** its flash and spark show at once

#### Scenario: A miss
- **GIVEN** a solo player facing up with nothing in reach
- **WHEN** they swing a machete
- **THEN** the sweep is drawn over their head, going up, and nothing waits for it

#### Scenario: Solo, a stroke that finds its dog late
- **GIVEN** a 1-player run, offline, and a dog that leaps into the player's reach just after they swung to the right, from the left
- **WHEN** the blade crosses
- **THEN** the stroke is drawn to the left, over the dog, with the spark on it

#### Scenario: Solo, struck as they strike
- **GIVEN** a solo player in the middle of a swing
- **WHEN** a dog's bite bends their body
- **THEN** the blade and its trail are gone in the same frame, and the swing's own hit still counts

#### Scenario: A guest's copy was out of reach
- **GIVEN** a client who swings at a dog that their own screen shows a step too far, and that the host has in reach
- **WHEN** the host says that it was killed
- **THEN** the dog stands on the client's screen until the client's own stroke lands, and then falls

### Requirement: Work leaves its chips
The chips of a tick of work SHALL fly up and out from the thing worked, fall, land on the ground round it and lie there while the work goes on, so the work's litter grows; they SHALL be gone within half a second after it stops, and one still in the air then within half a second after it lands. No more than the tuning's cap SHALL be drawn on a peer. A thing worked that draws itself with no sprite (a buried cache, a chest, a palm) SHALL give by the same pixel as one with sprites, and its node SHALL NOT move. With "Reducir destellos" on nothing gives and no chip flies. The same with exactly 1 player, offline.

#### Scenario: Solo, a dig
- **GIVEN** a 1-player run, offline, with a buried cache in reach
- **WHEN** the player holds interact on it for a second and a half
- **THEN** sand from the strokes before lies round the mound, the mound gives a pixel at each stroke, and its node has not moved

#### Scenario: Letting go
- **GIVEN** the same dig half done
- **WHEN** the player lets go
- **THEN** the sand is gone a moment later

### Requirement: The tool in the hand works
While a body works, what it works with SHALL be drawn in its hands, up before each stroke and down with it: the item in hand when it does the work's verb, else the first item carried that does. Work done with bare hands SHALL show none. A trap being set SHALL go down to the ground with the hands. On every peer, for every player; the same with exactly 1 player, offline.

#### Scenario: Solo, the shovel
- **GIVEN** a solo player carrying a shovel, beside a buried cache
- **WHEN** they hold interact on it
- **THEN** the shovel is in their hands, going up and down, and is put away when they stop

#### Scenario: By hand
- **GIVEN** a solo player with no tool, beside the same cache
- **WHEN** they hold interact on it
- **THEN** their hands work and hold nothing

### Requirement: What is made shows on the bench
While a player crafts at a bench, every peer SHALL draw over the bench what is being made: its shape on a sheet, which fills with the thing's own picture from the bottom as the work goes, and the bench SHALL tick with chips and a wobble as other work does (how it is heard: `a-su-tiempo`). When it is done the thing SHALL fly from there to the maker's hands, unless there was no room for it and it lies at their feet. Players at one bench SHALL each have their own sheet, side by side. A recipe a peer does not know SHALL show nothing. The craft itself, its time and its cost do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, a snare
- **GIVEN** a 1-player run, offline, with driftwood and a rope at a bench
- **WHEN** the player makes a snare
- **THEN** the snare's shape stands on the bench and fills as the work goes, and when it is done it flies to their hands and the bench is clear

#### Scenario: A client watches the host
- **GIVEN** a host and a client by the same bench
- **WHEN** the host's player makes a snare
- **THEN** the client sees the snare filling on its own copy of the bench, with no ring over the host's player, and sees it go when the host's player stops

#### Scenario: A client's own craft
- **GIVEN** a client whose player crafts at the bench, which the host runs
- **WHEN** the client's screen is drawn
- **THEN** the thing being made shows there too

### Requirement: Fishing is seen
A player who fishes SHALL be drawn fishing on every peer, from the timed hold that peer already has. With the line: the arm goes back, the float flies out over the nearest deep water and lands with a splash, it rides the water with rings round it on a line that hangs from the hand, dips once or twice while a wait of three seconds or more lasts, and goes under at the end. With the net: it opens in the air, falls on the shallows, sinks under its floats and is drawn in. With the spear: it is held over the water and strikes at the end. With a container: it is dipped and lifted. A catch, and nothing else that reaches them, SHALL come out of the water where the line was and go to the player's hands; when there is none, or the player lets go, the line SHALL come back with nothing on it. Nothing drawn before the end SHALL tell whether anything bites. The hold, its time, its cost and its odds do not change. A body in the water shows only its head, turned to the water it fishes, and what it holds SHALL NOT cover its face. The same with exactly 1 player, offline.

#### Scenario: Solo, a fish on the line
- **GIVEN** a 1-player run, offline, on the shore by deep water with a fishing line in hand
- **WHEN** the player holds interact until the end and the roll gives a fish
- **THEN** the arm goes back, the float lands on deep water, dips, goes under, and a fish comes out of the water there and into their hands, on the tick the bag has it

#### Scenario: Solo, nothing bites
- **GIVEN** the same shore
- **WHEN** the roll gives nothing
- **THEN** all looked the same until the end, and the line comes back empty

#### Scenario: Letting go
- **GIVEN** a solo player two seconds into a cast
- **WHEN** they let go
- **THEN** the line comes in within half a second and their arms come down

#### Scenario: A coconut handed to one who fishes
- **GIVEN** a player whose line is in the water
- **WHEN** a teammate gives them a coconut
- **THEN** it flies from the teammate's hands, and nothing comes out of the water

#### Scenario: A client watches the host fish
- **GIVEN** a host and a client on the same shore
- **WHEN** the host's player casts
- **THEN** the client draws the float on the same water

### Requirement: Food and drink are seen in the hand
While a player holds the use of something they eat or drink, their own peer SHALL draw it in their body's hand, lifted to the mouth and down again; food SHALL lose a bite twice on the way and drop crumbs, and a drink SHALL tip and drip. Letting go SHALL put it away. When it is finished its last bite SHALL be seen for half a second. A teammate's peer, which is told of the use only when it is done, SHALL draw that last bite. What is given to somebody else is seen in "Giving is seen". The use, its time and what it gives do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, a mango
- **GIVEN** a 1-player run, offline, with a mango
- **WHEN** the player holds the use until it is eaten
- **THEN** the mango goes to their mouth and back, smaller after each bite, and is gone at the end

#### Scenario: Let go half way
- **GIVEN** the same player half way through
- **WHEN** they let go
- **THEN** the mango is no longer drawn and is still whole in the bag

### Requirement: What is won flies to the hands
What a player wins SHALL be drawn flying to their hands on every peer from where it came: a coconut from the crown of its palm, a catch out of the water, what a thing gives when it is used from that thing (off a fire's sticks from where it hung, out of the pot from its mouth, off the rack from its line, never from the logs or the ground under them), what is made from the bench, and an item handed over from the giver's hand to the taker's, who both reach for it. That one SHALL leave from the very place where it was held out ("Giving is seen") and end in the taker's near hand, the one on the giver's side, on the ground and in the water: between the two, small from half of its way on, in every frame either in the hand or on its way, and never in both. While one is a tile or more to the side of the other, on dry ground or with only their heads out of the water, the eyes of both SHALL stay in sight, held out and on its way, also when one of them stands higher or lower in the picture: it goes under their eyes on the ground and over them in the water; nearer than that, or with the water up to the chest, it may cover a part of a face on its way. Whoever walks or runs on as it comes SHALL get it in one go all the same: it never turns back towards the giver, and never grows whole again. Handed to somebody behind the giver in the picture it SHALL go on the far side of the giver, by the side of their head on which it was held. What is thrown and caught SHALL leave the hand that goes back for the throw and end in that near hand too, and whoever catches it SHALL look for it and take it on one side, the one the thrower stands on. So SHALL a cup that is thrown to a friend with a full bag, who drinks it: it is a throw like any other on every peer, but for the call, and they SHALL be seen to drink only once it is in their hand. What is thrown to somebody who can't catch it lies at their feet, and still comes from the middle of the thrower. At sea the same holds for what is grabbed from the deck, what a swimmer touches, a fish landed at the stern, the fish of a mat of sargassum, the bale, the bottle and what an encounter gives: each SHALL come from where it is drawn floating, off the hull it goes by, off the hook or out of the weed, and SHALL NOT lie on the head of the one who takes it. What is thrown to somebody SHALL find them already turned to it, unless they are on the move or hold something out to somebody ("Giving is seen"): they turn as it leaves the other's hand and reach for it as it comes. The ball caught for an out comes with no side. What is taken again while it is still on its way to where it was put (onto the sticks, the rack or the fire) SHALL turn round in the air: it goes to the hands from where it is by then, or from the hands it has not left yet, nothing of it goes on to its place, and one is seen at every moment, on every peer, whichever comes to a client first, the flight or the state. Each kind of thing SHALL be drawn once however many come, and the bag SHALL have it at once as before. A use that gives nothing SHALL show no flight, what had no room in the bag does not fly but floats, and what goes into no bag, as a plank lashed onto the vessel, does not fly. Solo alternative: nobody hands anything over; the rest is the same with exactly 1 player, offline.

#### Scenario: Solo, a coconut
- **GIVEN** a 1-player run, offline, under a palm with coconuts
- **WHEN** the player climbs it
- **THEN** the coconut is in the bag at once and is drawn coming down from the crown into their hands

#### Scenario: A gift
- **GIVEN** a host and a client standing together
- **WHEN** the host's player hands the client's a coconut
- **THEN** on both peers it leaves the host's hand from where it was held out, ends in the client's hand on that side, and the taker reaches for it

#### Scenario: Handed over on the run
- **GIVEN** a host and a client who run side by side, the client ahead
- **WHEN** the host's player hands the client's a fish and both run on
- **THEN** on both peers it goes after the client and into their hand in one go, in no frame back towards the host

#### Scenario: Two who swap
- **GIVEN** a host and a client who hold something out to each other
- **WHEN** one of the two things is handed over before the other
- **THEN** on both peers more than half of each thing is seen while both are held out, the one goes from hand to hand, and the other stays in the hand that holds it

#### Scenario: Taken once
- **GIVEN** a solo player beside a coconut on the ground
- **WHEN** they take it
- **THEN** one flight is drawn, not two

#### Scenario: A toss
- **GIVEN** a host and a client three tiles apart, the client looking away
- **WHEN** the host throws them a coconut
- **THEN** on both peers the client's player turns to the host as it leaves the hand, and takes it from that side

#### Scenario: A toss nearly on a diagonal
- **GIVEN** the same two, the client a hair more to the side of the host than above
- **WHEN** the host throws them a coconut
- **THEN** the client's player looks to that side as it leaves, and still to that side as it lands in the hand there

#### Scenario: Solo, a coconut out of the sea
- **GIVEN** a solo player, offline, on a raft with a coconut going by past its side
- **WHEN** they grab it from the deck, or swim and touch it
- **THEN** in the frame it is taken it is still where it floated, and flies from there to their hands

#### Scenario: Solo, a fish at the stern
- **GIVEN** a solo player who brings a fish all the way in on the stern line
- **WHEN** it is landed
- **THEN** it comes out of the water at the stern with a splash and flies to their hands, on the tick the bag has it

#### Scenario: The third one watches
- **GIVEN** a host, a client and another client on one raft
- **WHEN** the first client grabs a jug
- **THEN** all three see it fly from the water to that client's hands

#### Scenario: Solo, off the sticks
- **GIVEN** a solo player beside a fire with two fish on its sticks
- **WHEN** they take them off
- **THEN** in the first frame the fish is where it hung, and goes from there to their hands

#### Scenario: Side by side
- **GIVEN** a host and a client one tile apart, side by side, on the beach or in deep water
- **WHEN** one hands the other a coconut, a home-made serum or a fish
- **THEN** on both peers the eyes of both are in sight while it is held out and while it goes from one to the other

#### Scenario: Side by side, and one a little lower
- **GIVEN** the same two, the taker half a tile lower or higher in the picture
- **WHEN** one hands the other a coconut
- **THEN** on both peers the eyes of both are in sight all the while

#### Scenario: A cup thrown to a full bag
- **GIVEN** a host and a client three tiles apart, the client with a full bag and thirsty
- **WHEN** the host throws them a cup of water
- **THEN** on both peers the host's arm goes back and over and the cup flies high from that hand to the client, in a throw's time, the client's player takes it and then drinks, and nobody calls out

#### Scenario: Solo, nothing flies to a companion
- **GIVEN** one offline player beside a companion
- **WHEN** they hand the companion a coconut
- **THEN** it is seen held out for its moment and then gone, and no flight is drawn

#### Scenario: Solo, taken again in the air
- **GIVEN** a solo player whose fish is still on its way to the sticks
- **WHEN** they take it off again
- **THEN** it comes back to their hands from where it was in the air, and no second fish is seen on the way there, on the sticks or on the way back

#### Scenario: A guest takes it again in the air
- **GIVEN** a host and two clients, one of whom has just put a fish on a fire's sticks
- **WHEN** that one takes it off again before it lands
- **THEN** on all three screens one fish is seen, which turns round where that screen has it

### Requirement: Feet mark the sand
A player who walks, runs or crouches on beach or dune SHALL leave prints, left and right by turns, one a stride, which fade in steps and are gone after nine seconds, sooner beside the water. No other ground SHALL take one, and a player set down somewhere else SHALL leave none on the way. At most 48 prints a player are drawn. On every peer; the same with exactly 1 player, offline.

#### Scenario: Solo, along the beach
- **GIVEN** a 1-player run, offline
- **WHEN** the player walks four tiles along the beach and waits ten seconds
- **THEN** a line of nine or so prints lay behind them, left and right, and none is left

#### Scenario: Rock and water
- **GIVEN** the same player
- **WHEN** they walk on rock, planks or in the shallows
- **THEN** they leave no print

### Requirement: Things open and give
A chest, a buried cache or the tide chamber's cache SHALL be drawn shaking for the last third of a second of the hold that opens it; as it opens it SHALL lift two pixels and settle with a ring of dust round it, and what it held SHALL be drawn coming out of it to where it lies. A coconut shaken loose by the wind SHALL fall faster as it goes, on the tick it always landed on, with the palm shaking when it lets go and a ring of dust where it lands; a body that falls SHALL raise the same as it meets the ground, on ground that has dust. None of it moves the thing's node, and a peer that joins later SHALL see an opened thing open, with no ring round a chest or a buried cache. With "Reducir destellos" on nothing shakes before it opens. The same with exactly 1 player, offline.

#### Scenario: Solo, the chest
- **GIVEN** a 1-player run, offline, on the hidden cay beside its chest
- **WHEN** the player's hold opens it
- **THEN** it shook just before, it jumps and settles with dust round it, and the note comes out of it to the sand

#### Scenario: Solo, a fall
- **GIVEN** a solo player on the beach
- **WHEN** they go down
- **THEN** the whole fall is seen and dust opens round them as they meet the sand

### Requirement: Animals move like animals
Every creature's look, the look of a companion and of a soldier, and the small wildlife SHALL draw how they move from the state each peer already has. The drawing SHALL move by whole pixels, show at most 12 pictures a second and at most 4 different ones an animation, and never write the creature, roll a shared die or send anything. What belongs to one animal (its stride, its warning, its reach, its death) SHALL be data in its art entry, and a sheet that has pictures named `windup`, `bite` or `die` SHALL have them shown without any script changing. A look with none of this data draws as before. One offline player sees all of it.

#### Scenario: Solo, nothing in the rules moves
- **GIVEN** one offline player and a land crab that warns, pinches and is struck
- **WHEN** its look draws every frame of it
- **THEN** the crab's own place, facing, windup and health are what they are with nothing drawn

#### Scenario: A sheet with more pictures
- **GIVEN** an animal whose sheet gains a two-picture `bite`
- **WHEN** it bites
- **THEN** those two pictures show, the first as the jaws shut and the second on the way back

### Requirement: Feet push the ground
An animation that is a gait SHALL show its next picture each time the drawn body has gone its entry's `stride_px`, and at most 12 a second, on the host and on a client alike. A body that stands SHALL not step.

#### Scenario: Solo, a dog trots and then runs
- **GIVEN** one offline player and a dog that goes 40 px at a trot and 40 px at a run
- **WHEN** both are drawn
- **THEN** its legs make the same number of steps in both, twice as fast in the second

### Requirement: Bodies glide on a client's screen
A client SHALL draw a creature, a companion, a soldier and their dinghy on the way between the places it is sent, so that the drawing neither hops nor stops between them: the first three where their nodes are, which walk by the host's clock (coop-networking "What the host moves is drawn by the host's clock"), and the dinghy at a pace that takes a little longer than the time between two places. The first place seen and a jump longer than 48 px SHALL be drawn at once. What stands over a body (its warning, its mood, its health bar, its net, its drops, the spark of a blow) SHALL follow the drawn body. The host, and one offline player, draw each body where it is.

#### Scenario: Two players watch a crab
- **GIVEN** a host and a client, and a crab that walks at 80 px a second
- **WHEN** both draw it for a second and a half
- **THEN** on the client the crab is never drawn more than a pixel ahead of its pace in one frame, never stands still between two places and is less than 16 px behind

#### Scenario: Solo there is no glide
- **GIVEN** one offline player and a walking crab
- **WHEN** it is drawn
- **THEN** its drawing is where the crab is

### Requirement: Each animal in its own time
A loop that is not a gait SHALL start at a point and run at a rate, within a tenth of its sheet's, that come from the creature's name, the same on every peer. A creature whose entry has `idle_rest_s` SHALL hold the first picture of its rest for uneven times between two looks round.

#### Scenario: Solo, three crabs at rest
- **GIVEN** one offline player and three land crabs that stand
- **WHEN** they are drawn for ten seconds
- **THEN** they do not change picture together, and each holds still most of the time

### Requirement: A bite reaches the one bitten
When a windup of 0.6 or more is let go, or a creature enters a state its entry names as a bite, the drawing SHALL go toward the one it bites until its mouth is on them, at most the entry's `bite_px`, on the frame the peer sees it, with its jaws open, and SHALL be back on its place within 0.3 s. While the host holds the harm of that bite for the line of a guest (creatures-ai "A dodge counts on every line": `windup` stays at 1), the claws or the jaws SHALL stay on the one bitten, for as long as they are still in its reach and for 0.4 s at the most, and go back when the windup is let go of, which comes with the harm: a bite and its hurt are one thing. One who has stepped out of its reach sees it miss and go back at once. The one it bites is the one it is turned to: of the players in its reach the nearest to the way it faces, and a friend who stands nearer elsewhere draws neither its warning nor its bite; an animal that runs in to bite goes for the nearest player. A creature that hides after its bite SHALL then go down behind its water line, or into the ground, and be drawn as its hiding place, slower and paler while it cannot strike again.

#### Scenario: Solo, a moray
- **GIVEN** one offline player beside a moray's hole
- **WHEN** it comes out and bites
- **THEN** its head comes out in steps with the warning, its open jaws reach the player as the damage lands, it slides under, and a second later only its bubbles show, pale until it can strike again

#### Scenario: A bite that was called off
- **GIVEN** a crab whose windup goes from 0.4 to 0
- **WHEN** it is drawn
- **THEN** it lowers its claws and does not go forward

#### Scenario: A guest is pinched
- **GIVEN** a client whose player stands beside a land crab, on a line of 33 ms each way
- **WHEN** the crab's warning is full and the harm comes 0.1 s later
- **THEN** on the client's screen its claws reach the player, are still on them on the frame their health falls, and go back after it

#### Scenario: A guest steps aside
- **GIVEN** the same client, who walks out of the crab's reach as its warning fills
- **WHEN** the claws come out
- **THEN** they close on nobody and go back within 0.3 s, and nothing hangs in the air

#### Scenario: A friend stands nearer
- **GIVEN** a crab between the host's player and a client's, the host's the nearer, that pinches the client's
- **WHEN** it warns, and its harm waits for the client's line
- **THEN** on both screens its claws go to the client's player and stay there; and when that player steps out of reach they go back, though the host's is still in it

#### Scenario: Solo, nothing waits
- **GIVEN** one offline player beside a land crab
- **WHEN** it pinches them
- **THEN** its claws are on them as the harm lands and it is back on its place within 0.3 s

### Requirement: Birds take off, land and dive
A creature that flies SHALL be drawn at a height over its shadow that changes in steps: it crouches and climbs when its state takes it into the air, comes down and settles when it lands, and beats its wings on the way. Cruising, it SHALL hold its wings out in between when its sheet has that picture, and while its place does not change it SHALL go round slowly over it. As its windup fills it SHALL come lower. In its dive it SHALL fold, plunge, splash if it is over water, and come out. A bird on the ground or on its perch stands on it.

#### Scenario: Solo, a pelican after the catch
- **GIVEN** one offline player on the shore with fish in the bag and a pelican standing
- **WHEN** it goes up, watches, warns, dives and flees
- **THEN** it is seen to climb, go round, come lower, plunge to the water with a splash and fly off, with its shadow below it all the time

### Requirement: An animal starts, stops and lies down
A creature that enters a state its entry names as a fright SHALL be drawn held where it was for 0.12 s, with a hop, and then catch up with its body. A run of more than a quarter of a second that stops SHALL leave dust and settle by a pixel. A creature that falls asleep SHALL go down standing before it is drawn asleep, and one that wakes SHALL come up from the ground.

#### Scenario: Solo, a hutía takes fright
- **GIVEN** one offline player who comes near a hutía
- **WHEN** it runs
- **THEN** it hops where it stood first, and its drawing is on its body again within a third of a second

### Requirement: A death is seen
A killed creature, the very one the host killed and no neighbour of its kind, SHALL leave its picture on every peer: white for 0.05 s, knocked away from the nearest player with a hop, on its back on the ground, or as its own picture of a death has it lie ("Animals have a picture for their moments"), and gone in three steps within a second. A creature of the sea SHALL turn or float up and go under behind its water line, unless it dies on dry ground, where nothing splashes or floats; a boss SHALL take a second and a half to go down, with three bursts of dust or water; a nest, a swarm and a creature with no frames leave only the puff. The picture SHALL be nothing the rules can find, the loot SHALL lie where it always does, and at most eight SHALL lie at once. One killed by a swing stands as it was until the stroke is seen to land (las-manos-en-la-obra), and falls then.
"As it was" is to the pixel (cada-golpe-a-su-tiempo): the picture it had, looking the same way, as low, as pale and as deep under the water, a shark's pass at sea as the pass drew it, with its warning, its mood, its net and its blood over it. The first picture of its end, its white and the puff SHALL come in one frame, the one in which the stroke lands, and what was over it goes in that frame. A swarm and any other that leaves only the puff SHALL stand there until then too. What is see-through round a living creature (leaves, a trunk, a wall) SHALL stay so round one that is still drawn. A swing whose swinger is gone, or a frame longer than the swing, lets it fall at once; one whose blade is hidden because its body was struck still lands in its time. One that no swing killed SHALL fall in the first frame.

#### Scenario: Two crabs side by side on a client
- **GIVEN** a client whose picture of two crabs is a tenth of a second old
- **WHEN** the host kills one of them where the client still has the other
- **THEN** the client sees that one fall and the living one stays in sight

#### Scenario: Solo, a crab is killed
- **GIVEN** one offline player with a machete beside a land crab
- **WHEN** the crab's last health goes
- **THEN** the crab is seen knocked over away from the player with dust as it lands, its meat lies where it died, and nothing of the picture is left a second later

#### Scenario: Solo, the stroke and then the fall
- **GIVEN** one offline player beside a crab with its last health
- **WHEN** they swing at it
- **THEN** it is dead at once, and what is seen of it stands until the stroke crosses, and then falls

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on and one player
- **WHEN** they kill a crab
- **THEN** it falls the same and is never drawn white

#### Scenario: Everybody sees it
- **GIVEN** a host and a client beside a crab
- **WHEN** the host kills it
- **THEN** the client sees it fall and fade too

#### Scenario: Solo, a moray in its hole
- **GIVEN** one offline player beside a moray that is under the water, with its last health
- **WHEN** they swing at it
- **THEN** nothing of it comes out of the water until the stroke lands, and then it is seen white and struck

#### Scenario: Solo, a trap
- **GIVEN** one offline player who does not swing
- **WHEN** a rat bleeds to death
- **THEN** it falls in the first frame

#### Scenario: Solo, a rat behind a palm
- **GIVEN** one offline player and a rat behind a palm that has opened round it
- **WHEN** they kill it
- **THEN** the palm stays open until nothing of the rat is drawn

### Requirement: Shore animals leave and come back
A flyer of the ambient wildlife that gets away SHALL crouch and fly on until it is out of the picture, in place of fading in it, and SHALL come back by flying in from the picture's edge and landing on its spot. A burrower SHALL go into the ground, and come up, one picture after another. Each has a shadow and its own time. When it leaves, how long it stays away and what frightens it do not change ("Ambient wildlife scatters before a threat").

#### Scenario: Solo, the gull and the raid crab
- **GIVEN** one offline player who sees a shore gull as a raid crab comes near it
- **WHEN** the gull goes and the crab later leaves
- **THEN** the gull flies out of the picture, never vanishing inside it, and later flies in and lands on its spot

### Requirement: A picture off the screen looks for nobody
A tall picture that turns see-through round whoever stands behind it SHALL look for them only while it is on the screen or about to be, and SHALL be right in the first frame it is seen.

#### Scenario: A house far away (1 player)
- **WHEN** a player stands behind a house that is off the screen
- **THEN** the house does no looking and its picture is left as it was

#### Scenario: The house comes into view (1 player)
- **WHEN** that house comes onto the screen
- **THEN** it opens round the player in that same frame

### Requirement: A boat opens for who stands on its row
A boat, a dock or a deck's cabin, under which people walk and swim, SHALL turn see-through round every player, creature and thing on the ground that is past its foot or on the very row of its foot, and round nobody who stands in front of it. Drawing only, on every screen the same, and the same with exactly 1 player.

#### Scenario: Solo, the smugglers come to where one stands
- **GIVEN** one offline player on the smugglers' row, on the side their boat comes to lie
- **WHEN** the night brings them
- **THEN** the boat turns see-through round the player

#### Scenario: In front of it
- **GIVEN** the same player six pixels south of that row
- **WHEN** the boat is drawn
- **THEN** it stays whole

### Requirement: The reef's cave is seen
On every island of the reef chain that has a cave, the cave SHALL be drawn over its whole shade: a mouth in a heap of rock standing on the back edge of the shade, centred on it, and a floor of damp stone under the three tiles by three. It SHALL block nobody, SHALL turn see-through round whoever stands behind it, and SHALL NOT be drawn over any other shade of the island (the car run aground), nor on an island with no cave. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: The cave of a reef, solo
- **GIVEN** 1 player, offline, on a reef at island 4 that has a cave
- **WHEN** the island is built
- **THEN** one cave stands centred on the back edge of the shade, its floor lies under all nine shaded cells, and the player can stand on each of them

#### Scenario: Other shade
- **GIVEN** a reef where the car lies aground as well
- **THEN** the cave is drawn once, over the shade on rock, and none over the car

#### Scenario: The blue hole
- **GIVEN** the reef's variant with the blue hole, which has no cave
- **THEN** no cave is drawn

### Requirement: Plants keep off the tide's hollow
No plant SHALL be drawn on the cells of a cave's inner chamber or of its tide mark, and no tall one whose crown would hang over them.

#### Scenario: A tree beside the hollow, solo
- **GIVEN** 1 player, offline, on a reef with a cave
- **WHEN** the island is drawn
- **THEN** nothing grows on the chamber's cells, and no tall plant stands within the rows and columns its crown covers

### Requirement: Speech bubbles keep clear of the marks beside them
A speech bubble that would be drawn where a mark over another player stands (a hold ring, an open or closed eye, a rope) SHALL go up until it is clear of it, by 28 px at most; where that is not enough it keeps its usual place over its speaker. The mark does not move. Each peer does this for its own screen. With exactly 1 player nobody is beside them and the bubble stands where it always did.

#### Scenario: A friend climbs aboard beside a speaker
- **GIVEN** a run with exactly 1 player, offline, and a hold ring set 10 px beside them at the height of their bubble's last row
- **WHEN** the player says a line
- **THEN** the plate stands above the ring, still over the player

#### Scenario: Somebody farther up the picture
- **GIVEN** the same run with the ring 16 px higher
- **WHEN** the player says a line
- **THEN** the plate keeps its usual place

### Requirement: Whoever stands on a place's own row is before it
On every island of a run, the first and every later one alike, a player, a person, a creature or a thing on the ground that stands on the very row a building or another tall picture of the island stands on SHALL be drawn before that picture, never under it. Drawing only, on every screen the same, and the same with exactly 1 player.

#### Scenario: Solo, El Loco at his cave
- **GIVEN** one offline player who comes to a rocky key as a later island, with El Loco on the row of the radio cave
- **WHEN** the island is drawn
- **THEN** he is drawn before the cave's picture

#### Scenario: The first island
- **GIVEN** the first island of the same run
- **WHEN** it is drawn
- **THEN** the order is the same

### Requirement: What is used where it lies is seen past a tree
A tree or any tall picture SHALL open, on each screen by itself, round everything that lies in plain sight and is used where it lies: a sign, a chest, a box of dominoes, a heavy find, a page of the soaked manual and its stand, the arrow post of a fork, and the wild flowers of the rite. Nothing SHALL grow on the very cell of one of them. A rite point beside a memorial SHALL open nothing while no flower lies there, and what is buried or hidden SHALL give nothing away. Drawing only: nothing is moved, and it is the same with exactly 1 player.

#### Scenario: Solo, a page under the mangroves
- **GIVEN** one offline player on a mangrove that holds the soaked manual, with a page behind a crown
- **WHEN** the player comes near
- **THEN** the tree is see-through round the page

#### Scenario: A page where a tree would stand
- **GIVEN** a page laid on a cell where a tree or a bush grows
- **WHEN** the island is drawn
- **THEN** nothing grows on that cell

#### Scenario: Nothing to show yet
- **GIVEN** a rite point beside a memorial, with no flower cast
- **WHEN** a tree stands before it
- **THEN** the tree stays whole there

### Requirement: What flies on the raft
A thing bought to fly SHALL wave from a pole on the raft, on the corner of its owner's look slot, ashore and at sea, moving with the raft and gone while the raft is wrecked. The pole and what waves SHALL be own work painted by `tools/art/raft_flags.py`, in the palette and with the dark outline of `docs/ART_RULES.md`, each told from the others by its shape and not only by its colour, and SHALL never be the flag of a country. It SHALL stand in front of the raft's fittings. Its foot SHALL stand on the deck, clear of the middle of the bow and of the helm. It is drawing only: nothing in the simulation reads it. With exactly 1 player there is one pole, or none.

#### Scenario: Solo at sea
- **GIVEN** exactly one player offline who flies a thing
- **WHEN** they launch the raft
- **THEN** it waves from the corner of the first look slot, on the beach and on the water

#### Scenario: Four of them
- **GIVEN** four players of whom two fly something
- **WHEN** any of them looks at the raft
- **THEN** there are two poles, each on its owner's corner, the same on all four screens

### Requirement: A strike is seen when it is let go
When a creature's windup comes to 1, every peer SHALL draw its strike at once, the warning gone and the bite or the claws on their way, though the host may hold the harm for a friend's line (creatures-ai "A dodge counts on every line"). An animal that runs in to bite (the feral dog, the barracuda) SHALL stay at the end of its warning until it runs, and a bird that waits for a fish (the pelican, the frigatebird) until it dives. A strike held for a line SHALL play its picture and its snap once, both as it is let go. The drawing SHALL never write the creature. One offline player sees a strike and its harm together.

#### Scenario: The strike shows before its harm on a slow line
- **GIVEN** a moray whose `windup` has come to 1 at a client 0.2 s of line away
- **WHEN** it is drawn on any peer in those 0.2 s
- **THEN** no warning shows, its jaws go out at the player, and its `windup` is still 1

#### Scenario: A dog that waits for a friend's line
- **GIVEN** a feral dog whose `windup` has come to 1 and that has not sprung yet
- **WHEN** it is drawn
- **THEN** it is still low and drawn back, and never stands up before it springs

#### Scenario: A shark that waits for a friend's line
- **GIVEN** a reef shark that has come to a swimming client and holds its strike 0.2 s for their line
- **WHEN** it is drawn on any peer from there until it has swum off
- **THEN** its jaws snap once, as it arrives, and its warning is gone

#### Scenario: A crocodile that waits for a friend's line
- **GIVEN** a crocodile whose `windup` has come to 1 at a client 0.2 s of line away
- **WHEN** it lunges on any peer
- **THEN** its jaws are at their widest and its snap is heard with that frame, as with nobody to wait for

#### Scenario: Solo, a pelican over a line in the water
- **GIVEN** one offline player fishing, and a pelican that has watched for longer than its warning takes
- **WHEN** it is drawn before a fish has bitten
- **THEN** its red mark still shows

#### Scenario: Solo, a raid crab
- **GIVEN** one offline player and a raid crab whose windup ends
- **WHEN** it strikes
- **THEN** its claws come down on the frame of the harm

### Requirement: A camp shows through what stands before it
A tree or a tall picture SHALL open round each of a camp's mates as it does round any person, and round the camp's pile as round what lies in plain sight to be used. A pile with nothing left in it SHALL open nothing. It is drawing on this peer's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a camp among the mangroves
- **GIVEN** one offline player near other balseros whose mate and pile stand behind a mangrove
- **WHEN** the island is drawn
- **THEN** the crown is opened round the mate and round the pile, and round the pile no more once it is empty

### Requirement: What was left inland, drawn
Each thing left far inland SHALL be drawn as itself at its size beside a person, own work in the game's palette, with a red rag on a pole or masthead, and in four frames: untouched, and once each of its three things has been taken, the thing taken being the one missing. The raft that never left SHALL be the game's own raft, up on cement blocks with its sail furled, and in pieces on the sand once something is taken. The time capsule carries no real school's or movement's emblem. The drawing never changes the simulation.

#### Scenario: A frame for each choice
- **GIVEN** each of the three looks
- **WHEN** it shows the untouched state and then each choice
- **THEN** it draws four different frames

### Requirement: Speech bubbles keep clear of what is open over the run
While a window is open over the run on a peer's screen (the crafting list and its note, a trade, a set piece, the raft's locker, a sign's paper), a speech bubble SHALL keep clear of it on that screen by the same rule as of the HUD's windows. When the window closes, the bubble SHALL be centred again on the side it has. The rule holds for exactly 1 player, offline.

#### Scenario: Solo line at the bench
- **GIVEN** a 1-player run, offline, the crafting list open and a paper right over the player's head
- **WHEN** they say a line of three rows
- **THEN** the plate touches neither the list nor its note, and its tail is over the player
- **AND** when the list closes the plate is centred on the player again, on the side it took

#### Scenario: Nothing open
- **GIVEN** a 1-player run with no window open
- **WHEN** the player says a line
- **THEN** it keeps clear of the HUD's windows alone, as before

### Requirement: Nobody is lost behind the bench or a board
The workbench and a plain board on the sand SHALL be drawn behind every person, creature and item that stands on their row or on the row behind it, so none of them is hidden, and in front of whoever is farther back. One with a palm or a standing piece of scenery on its row or the row behind SHALL keep its place, so it is not drawn under it. The rental shack goes back with its bench, a pixel farther, so whoever works there is drawn before both and the bench before the shack. Drawing only: nobody is stopped by either, before or after. The same with exactly 1 player, offline.

#### Scenario: Solo behind the bench
- **GIVEN** exactly one player offline on the sandbar
- **WHEN** they stand on the row right behind the workbench
- **THEN** they are drawn whole, in front of it

#### Scenario: The rental shack's bench
- **GIVEN** a bench on the rental shack's own ground, and exactly one player offline on the row behind it
- **WHEN** the island is drawn
- **THEN** the bench is drawn over the shack, and the player over both

### Requirement: Animals at rest look to both sides
An animal whose facing has no side yet SHALL look to the left or to the right by the tile it stands on, the same on every peer. Once it turns to a side it looks where it goes. The same with exactly 1 player, offline.

#### Scenario: Solo, rays in the channel
- **GIVEN** exactly one player offline and several rays lying still, none of which has moved
- **WHEN** they are drawn
- **THEN** some look to the left and some to the right, and each keeps its side while it lies there

### Requirement: Nobody is lost on a doorstep
A tall picture that turns see-through SHALL do so for a player, creature or person as soon as they stand past its foot, where it is drawn over them, and SHALL be whole for whoever stands before it. What lies on the ground SHALL show through it from seven pixels past the foot on.

#### Scenario: The first door
- **GIVEN** exactly 1 player, offline, on the first cay
- **WHEN** they walk up to the hut in short steps and stop on its doorstep
- **THEN** its wall is see-through round them at every step past its foot

### Requirement: Into the water and out of it
A player's body that goes into the water or comes out of it SHALL be seen to go: the figure is drawn, in whole pixels, on its way from where it was last drawn to where the body already is, wherever the rules have put that body meanwhile, and the body itself is never moved or held. Who pushes at the edge of a deck totters over that edge with their arms up, on their own screen and on the host's, the two that know of the push. From a deck or a cliff the figure goes in an arc, through the water line with a splash, out of sight, and its head comes up again and bobs; from a vessel that has broken it drops where it stands; from ground beside deep water it steps off. A swimmer who climbs aboard, or is pulled out, hangs on the side and pulls while the hold runs, and once aboard is drawn getting its chest and a knee over the edge and walking to its place, quicker if the player already moves, and it drips for a while. A diver ducks under with a ring; one who goes in with the dive held still goes over the edge first, and stays under. Whoever is downed in the water goes down where they are, with no fall as on land. A body first seen where it is, one put there from afar and one that was lying is drawn as it is, with no fall, climb or splash. But for the totter every peer sees it from what it already has, nothing is sent, and one offline player sees all of it.

#### Scenario: Solo, over the edge and back
- **GIVEN** one offline player on a raft
- **WHEN** they are thrown in, and later climb back
- **THEN** the drawn figure moves no more than a few pixels between two frames on both ways, one splash is thrown up where it goes in, its head comes up once, and at the end it stands exactly on its body

#### Scenario: The body is where the rules put it
- **GIVEN** a solo player falling off a raft
- **WHEN** any frame of the fall is drawn
- **THEN** the body's position is the one the crossing gave it at the first step

#### Scenario: A client sees the host go over
- **GIVEN** a host and a client on one raft
- **WHEN** the host is thrown in and climbs back
- **THEN** both peers see the same moments of the fall and the climb, in the same order

#### Scenario: Over the edge it came to
- **GIVEN** a solo rider who climbs aboard, whose place is in the middle of the deck
- **WHEN** they get their knees on the planks
- **THEN** they kneel at the vessel's edge as it is drawn, past the deck the rules count by, and walk from there to their place

#### Scenario: Told before it is seen
- **GIVEN** a client that is told a teammate swims a moment before that teammate is drawn off the rock they stood on
- **WHEN** they are drawn over the water
- **THEN** they are seen stepping off and splashing in, as on the host

#### Scenario: One who joins late
- **GIVEN** a host who swims off an island
- **WHEN** a client joins and first sees them
- **THEN** the client sees a swimmer, and no splash

#### Scenario: The raft goes from under a lone rider
- **GIVEN** one offline player on a raft that breaks
- **WHEN** it breaks
- **THEN** the figure goes straight down where it stands and comes up swimming

### Requirement: Wading
Off a beach a player's figure SHALL stand in the shallows on its feet, walking as it moves, cut at the water line, deeper the farther it is from dry ground, by a table in `water_tuning.tres`, and SHALL become a swimmer only where the table ends. Where deep water lies right off the sand the way down is short but still a way down. The depth changes step by step and never in one jump, a ring opens at each foot, and the figure drips when it is out. The head anchor follows the head, and what the hands hold or do is as low as the figure stands. What the player can do, the noise they make and what they spend are the swimmer's, as before. A solo player wades the same.

#### Scenario: Solo, into the sea and out
- **GIVEN** one offline player on a beach with shallows and then deep water east of it
- **WHEN** they walk east into the deep and back
- **THEN** the figure stands and walks while the water rises on it from the ankles to the chest, then swims, and comes out the same way, with no plunge

#### Scenario: A client sees the host wade
- **GIVEN** a host and a client on one island
- **WHEN** the host walks into the shallows
- **THEN** the client sees them to the knees and on their feet before it sees them swim

#### Scenario: Off a rock
- **GIVEN** a solo player on a rock beside deep water
- **WHEN** they step off it
- **THEN** they go in with a small splash and come up swimming

### Requirement: A swimmer keeps up with the vessel
On a crossing a player in the water who gives no way to go SHALL be drawn swimming to keep up: facing ahead, stroking, with a wake that the sea draws out behind them. One in a tube is drawn in it, kicking up foam. A companion in the water beside a vessel strokes too, each out of step with the next. Off a crossing a swimmer who holds still treads water. Solo it is the same.

#### Scenario: A lone rider overboard
- **GIVEN** one offline player thrown in from a raft, who touches nothing
- **WHEN** half a second has gone by
- **THEN** they are drawn facing ahead and stroking, with a wake behind them, and their body has not moved for it

#### Scenario: A companion beside a broken raft
- **GIVEN** a solo player whose companion is aboard a raft that breaks
- **WHEN** the companion is drawn in the water
- **THEN** its arms go through every frame of a stroke

### Requirement: The raft's ropes ride with it and are pulled by hand
The ropes at a raft's sides SHALL be drawn on the planks they are tied to, bar and all: they rise and dip with them while the place a player presses stays where the rules have it. Who pulls one SHALL be seen working at it with both hands, facing it, for as long as they hold it, on every peer. The rope's loops SHALL straighten in steps as it is pulled, giving a pixel at each tug, and lie still when nobody pulls. Solo it is the same.

#### Scenario: One player tightens a rope
- **GIVEN** a solo player beside a slack rope
- **WHEN** they hold interact on it
- **THEN** their figure works with its hands toward the rope, the loops straighten step by step, and the body has not moved

#### Scenario: A rope left half pulled
- **GIVEN** a rope pulled half way
- **WHEN** the player lets go
- **THEN** it stays as straight as it was and lies still, and their hands are free

### Requirement: A shark's pass is seen
A crossing's shark pass SHALL be drawn from its warning to its end as one shark, on every peer, from the crossing's clock, its plan and the place it already sends: it comes up from astern, swims round off the side the pass names, draws back, rushes, and has its jaws on the hull it strikes at the instant of the strike; then it sinks away, comes round once more and goes. When the pass takes a swimmer it goes under before the strike and comes up with its jaws on them. A shark that is sent off turns at once and flees, sinking, and strikes nothing. It turns through its other view and never jumps from one place to another. The choreography SHALL hold for an animal of any length and any count of strike frames, both read from its frames. One whose prey changes on the way (a swimmer who gets out, a hull that sinks) swims over to the new one and is on time. In a row of boards its jaws are on the board that the strike took, though it was warned at another. Marks that hang on the pass's creature follow the shark that is seen, a blow lights it up, and one that is killed is gone from its pass and lies where it was seen. The tiger does not die with the small shark that stands for her: if it is killed before the strike she turns and flees as one that was sent off, and nothing is left on the water; after it she goes the way she goes. One who joins in the middle sees the middle; one who learns of it after it bit a swimmer is shown no strike. Solo it is the same.

#### Scenario: A lone rider's raft is struck
- **GIVEN** one offline player on a raft with a shark pass at 12 s on the east side
- **WHEN** the crossing runs to 18 s
- **THEN** one shark is seen from its first ripple to its last, its jaws are on the east side of the hull, as it is drawn, at 12 s, and in no frame does it leap

#### Scenario: At a swimmer
- **GIVEN** a solo player who bleeds in the water beside their raft as a pass strikes
- **WHEN** it strikes
- **THEN** the shark goes under, comes up beside them turned to them, and its jaws are on them at the strike

#### Scenario: Sent off
- **GIVEN** a solo rider who shoos the shark before it strikes
- **WHEN** it is shooed
- **THEN** it turns away from the hull and is out of sight within a second, and no bite is seen

#### Scenario: Killed before it strikes
- **GIVEN** a solo rider who kills the shark of a warned pass
- **WHEN** it dies
- **THEN** its body lies on the water where the shark was seen, and no other shark goes on with that pass

#### Scenario: Solo, the tiger's small shark is killed
- **GIVEN** a solo rider on the crossing on which the tiger comes after the raft
- **WHEN** they kill the shark of her pass before it strikes
- **THEN** she turns away and is out of sight within a second, no bite is seen and no body lies on the water

#### Scenario: The turn has passed to the next board
- **GIVEN** a pass warned at one board of a row, and a rock that hits that board before it strikes
- **WHEN** the shark strikes the next board
- **THEN** its jaws, its splash and its sound are at the board that lost integrity

#### Scenario: Host and client see the same strike
- **GIVEN** a host and a client on one crossing
- **WHEN** a pass comes and strikes
- **THEN** both see the same part of it at the same moment and one bite each, and one who learns of the pass only when it is over sees none

### Requirement: A hunter strikes with its body
A shark that hunts swimmers off an island (the reef shark, the bull shark, El Tigre) and the hammerhead of a crossing SHALL be drawn turning to its prey and drawing back in the last of its windup, then rushing, so that at the strike its jaws are on the swimmer and its body is beside them, turned to them; it holds, and swims back to where the rules have it, never a tile in one frame. Of several swimmers it turns to the one it circles, never to the dead or the taken, and it comes up on the side with water for the whole of its body. A windup that is let go of shows no bite. It is drawn from the synced place, windup and state, so a client sees it too, and it never moves the creature. A crossing's hammerhead swims under the vessel's planks, never across them. One offline player sees the same.

#### Scenario: Solo, bitten off a beach
- **GIVEN** one offline player who bleeds in the water with a reef shark circling
- **WHEN** it strikes
- **THEN** in that same step its jaws are drawn on the player, the shark on the side it came from and turned to them, and before and after it is drawn within a few pixels of the frame before

#### Scenario: Out of the water in time
- **GIVEN** a solo player who leaves the water in the last half second of the windup
- **WHEN** the shark lets go
- **THEN** it swims back to its way and nobody is bitten

#### Scenario: The hammerhead and the raft
- **GIVEN** a solo rider overboard beside a raft with a hammerhead about
- **WHEN** it circles them
- **THEN** it passes under the raft, and at its strike it is beside the swimmer

### Requirement: Long animals turn
An animal whose frames are 24 px wide or more SHALL turn and not flip: to face the other side it passes through its up or down view, or through a `turn` picture where its sheet has one, and it leaves one view for another only once the new way is clearly the larger, so that one that swims along a diagonal keeps its view. To go from one side straight to the other it SHALL begin to turn only once the new side has lasted 0.12 s, so a facing that goes over and comes back turns nothing. One whose sheet has no up or down view knows only its two sides: a way that grows steeper on the same side turns nothing there and shows no front view. The dogs, the hutía, the rat and the iguana have such a picture for when they stand or go, and El Viejo for when he is seen whole (`hunt_turn`, `return_turn`); no picture of a whole body is shown for one that hides. A sheet with one view only waits a moment between two flips. A shorter animal faces as before, and one that sits on a player's head turns with them at once. Drawing only, the same on every peer and for one offline player.

#### Scenario: Solo, a shark comes about
- **GIVEN** a solo player watching a reef shark that swims east
- **WHEN** it turns west
- **THEN** its up or down view is seen between its two sides

#### Scenario: Along a diagonal
- **GIVEN** a shark whose way wavers round 45 degrees
- **WHEN** it is drawn for a second
- **THEN** its view does not change

#### Scenario: A sheet with a turning picture
- **GIVEN** an animal whose frames have a `turn` animation
- **WHEN** it turns
- **THEN** that picture is shown, with no script edited

#### Scenario: Solo, a dog of the ring
- **GIVEN** one offline player and a feral dog that circles them, whose way to them passes from mostly sideways to mostly upward and back, always to the right
- **WHEN** it is drawn
- **THEN** its side is drawn on every frame, and its front never

#### Scenario: Solo, a look over the shoulder
- **GIVEN** one offline player and a dog that walks right and faces left for 0.08 s
- **WHEN** it is drawn
- **THEN** it is not seen to turn; and when it goes on to the left it is, once

### Requirement: The patrol's boats are seen from the side they show
The coast guard's launch and the jet ski SHALL be drawn from the stern while they head up the picture and from the bow while they head down it, and from the side otherwise. One that turns right round SHALL be seen from an end for 0.4 s between its two sides. Its position, its searchlight and its rules stay as they are, and the drawn hull lies on the boat's position in every view. Drawing only, the same on every peer and for one offline player.

#### Scenario: Solo, the lap goes round the point of the island
- **GIVEN** a solo player on the beach and the launch on its lap
- **WHEN** it turns north along the coast
- **THEN** its stern and the wash behind it are seen, not its side sliding up the picture

#### Scenario: It turns back
- **GIVEN** a launch that heads east
- **WHEN** it turns west
- **THEN** its bow is seen for 0.4 s before its other side

### Requirement: What stands off the screen is drawn less often
On each peer, a structure (a palm, a fire, a rain catcher, a raft and its site) on the screen or within 96 px of it SHALL have its look worked out every frame. One farther away SHALL have it worked out at least every 0.15 s, and its first frame SHALL be drawn wherever it is. A tall picture that turns see-through round whoever is behind it SHALL look for them only while some of it is on the screen or about to be (within 48 px), and SHALL be open in the frame it comes onto it. The same with one offline player and with four.

#### Scenario: Four players at sea
- **GIVEN** four players on a raft half way across, and the island they left out of the picture
- **WHEN** a frame is drawn
- **THEN** its huts look for nobody behind them, and its palms and fires wait their turn

#### Scenario: Solo, back to the hut
- **GIVEN** one offline player who comes back to a hut with a crab behind it
- **WHEN** the hut comes onto the screen
- **THEN** it is open round the crab in that frame

### Requirement: What goes over the side is seen to go
What a rider throws over, or lets go of as they fall in, SHALL fly out of their hands in an arc to where it floats, in 0.36 s, over the deck and whoever stands on it, and throw up the water where it falls. It SHALL start at the hands where they are drawn in that frame, also when a swell has put the body over the far side already. Afloat it SHALL be drawn down to its water line with a ring round it. Through its last 2 s it SHALL go under in whole pixels until nothing is left, and never blink. It SHALL follow the crossing's clock, so every peer draws the same and one who comes later finds it afloat. When and by whom it can be taken does not change. Solo the same.

#### Scenario: Solo, making room
- **GIVEN** a solo player, offline, on the raft with a full bag
- **WHEN** they throw a coconut over the side
- **THEN** it flies astern, splashes, floats in a ring and, if nobody takes it, sinks little by little

#### Scenario: Solo, thrown in with a coconut in hand
- **GIVEN** a solo player, offline, on the west side of the raft with a coconut in hand
- **WHEN** a swell from the west throws them over the east side
- **THEN** the coconut leaves their hands on the west side, and not the water on the east

### Requirement: A raft in tow goes down with its boat
When a boat breaks that a player has seen towing the party's raft, that player's screen SHALL not lose the raft in a frame: it stays where it lay for 0.9 s while its two ropes shorten, dragged down after the boat, then goes under by one end in 1.6 s, and the water boils where it went. It is drawing only: the raft is lost in the instant the boat breaks, and nobody can climb onto it. A player who comes in after that sees none of it. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, the launch breaks with the raft astern
- **GIVEN** exactly one player, offline, in the mended launch with their raft in tow
- **WHEN** the launch breaks
- **THEN** the launch goes down, the raft is dragged under behind it, both are gone in under three seconds, and no raft lies on the next island

### Requirement: Flames are the brightest thing at night
The flame of a lit camp fire, of a raft's lit stove, of a torch or a chismosa in a hand or on the ground, of a burning flare, of a lit candle and the bulb of a running generator SHALL be drawn in their own colours at every hour, whatever the sky's tint and the dark on the screen are. What they burn on SHALL stay in the dark with everything else. The embers of a fire just out, a lit stove and a lit candle SHALL open the night a little round themselves (24 px at most); that is drawing only, no light for any rule. The same with exactly 1 player, offline.

#### Scenario: Solo, a fire at midnight
- **GIVEN** one offline player beside a lit fire at night
- **WHEN** it is drawn
- **THEN** its flame has the colours it has at noon and its wood is as dark as the sand

#### Scenario: Embers to find it by
- **GIVEN** the same fire just put out
- **WHEN** ten seconds pass
- **THEN** some of its embers still glow in a small clear place, and no rule counts it as a light or a fire

### Requirement: A fire says how it burns
Every peer SHALL draw a camp fire by the moment of its life, worked out from its lit and low states and from the wood still on its way to it ("What is put in goes out of the hands"): it catches (a small flame, then a half one), burns whole in an uneven beat of its own, sinks to a small flame while it burns low, leaps higher than its wood with a handful of sparks when it is fed, and is beaten down in steps by a weather that will put it out, in time with the seconds that weather takes. Its light SHALL be weaker while it is small and its reach SHALL NOT change. A peer that joins SHALL see the fire as it is, with no moment played. With "Reducir destellos" on its light holds steady and the shape of the flame still tells. A lone offline player sees the same.

#### Scenario: Solo, the last minute
- **GIVEN** one offline player with a driftwood by a fire that has just begun to burn low
- **WHEN** they look at it, then feed it
- **THEN** its flame is small and its light weaker, then it leaps with sparks, and then burns whole

#### Scenario: A squall
- **GIVEN** a lit fire when a squall starts
- **WHEN** the seconds the squall takes to put it out go by
- **THEN** its flame is drawn whole, then half, then small, with the rain jumping off the wood, and it goes out when the host says so

#### Scenario: On a client
- **GIVEN** a host and a client by a fire of the host's
- **WHEN** it burns low and is fed on the host
- **THEN** it sinks, and leaps on the client when the wood lands, and nothing new was sent but the wood's flight

### Requirement: A fire dies
When a fire goes out every peer SHALL see its flame drop to a tongue and go, a puff of white smoke climb (thicker in the rain), thinner smoke for about two seconds, and the embers in its wood go out one by one within half a minute. A fire that leaves nothing behind SHALL also leave a burnt place on the ground that is gone within three seconds, the column that stood over it SHALL climb out from where it was, and its pool of light SHALL die down there; no fire's light SHALL grow as it goes out. A fire left behind with its island SHALL end with no sign on the next one. Solo, offline, it is the same.

#### Scenario: Solo, a fogatica burns out
- **GIVEN** one offline player by a fogatica
- **WHEN** it burns out
- **THEN** the fire is gone as before, and a burnt place and a last smoke are seen where it was, for a moment

#### Scenario: Solo, a low fire at night
- **GIVEN** one offline player by a fire in its last minute
- **WHEN** it goes out
- **THEN** its pool only ever gets weaker, and is dark within half a second

#### Scenario: The party sails
- **GIVEN** a lit fogatica on the beach
- **WHEN** the party arrives at the next island
- **THEN** no smoke and no burnt place are drawn there

### Requirement: Smoke tells the truth
Every smoke of a fire SHALL be one kind of column: puffs that are born at its foot, climb in whole pixels, grow, lean with the wind the palms lean in and break up at the top, with nothing left to chance. A puff SHALL keep the height, the life and the foot it was born with, so a column that changes changes from the ground up and no part of it jumps. A lit fire's column SHALL be tall (56 px, and 78 px over the signal fire somebody else lit) on exactly the cells, in exactly the phases of the day, where the patrol's smoke rule (`guardacostas-stealth`) would alert a boat in sight, and a short wisp (18 px) everywhere else, on every peer, by the island that peer stands on. A fire that burns low, or that a squall is putting out, SHALL keep its tall column while the rule still sees it. The raft's stove, which is no lit fire for the patrol, SHALL raise no column. The tone tells what burns: pale from wood, dark from scrub on fire, from a fire somebody else lit and from an engine, red from a flare, white from water on the fire. Solo, offline, it is the same.

#### Scenario: Every cell of two islands
- **GIVEN** the sandbar and the coast cay as built
- **WHEN** each phase of the day is asked of every third cell of land
- **THEN** the column is tall on every cell where the patrol's rule qualifies the fire and on no other

#### Scenario: Solo, by day and by night
- **GIVEN** one offline player with a fire 3 tiles from the sea
- **WHEN** it is day, and then night
- **THEN** its smoke stands tall by day and is a wisp at night

#### Scenario: The rain
- **GIVEN** a fire a boat would see and one it would not, in a squall that has not put them out yet
- **WHEN** they are drawn
- **THEN** the first still smokes tall and the second has no smoke

### Requirement: Scrub on fire looks it
A patch of smouldering scrub SHALL be drawn as embers under a thin pale smoke, lower than a fire's that is seen from the sea. Flared, a flame SHALL grow out of the embers under a thick dark column, tall where the patrol's rule sees it and lower where it does not. Stamped, rained out or burnt out, its last smoke SHALL climb out where it was; an island left behind leaves none. When it starts, flares and ends is the host's, as before. A lone offline player sees the same.

#### Scenario: Solo, left alone
- **GIVEN** one offline player and a patch near the sea by day that they do not stamp out
- **WHEN** its window ends
- **THEN** a flame grows from it and its smoke turns thick, dark and tall

### Requirement: Lights come up and die down
The pool of a light and the clear place it opens in the night SHALL come up over about a third of a second and die down over half a second, in hard steps, and the pool of a flame SHALL waver by a table of its kind, each light on its own beat, its reach by the rule never passed. Only the drawing eases: on the frame a light is lit or goes out, who it shows to a patrol, what it holds back and where it is dark SHALL be what the rules say then. A lamp or a torch set down or picked up SHALL burn on without a dip or a jump. With "Reducir destellos" on every pool is steady at its table's mean. The same with exactly 1 player, offline.

#### Scenario: Solo, a torch put away
- **GIVEN** one offline player with a lit torch at night
- **WHEN** they put it away
- **THEN** no light is counted for any rule from that frame on, and its pool dims for half a second

#### Scenario: Never wider than the light
- **GIVEN** a fire lit at night
- **WHEN** the clear place round it opens
- **THEN** no step of it is wider than the fire's reach

### Requirement: A light in the hand
A lit torch or chismosa SHALL be drawn in the hand of the body that carries it, as that peer draws the body: to the side faced, before it when it comes towards us and behind it when it goes away, up with the step and down in a crouch, and not at all while the body lies, swims or is hidden. Its flame SHALL stand upright at rest and be blown back by a walk and by a strong wind. One lamp changed for another in one press SHALL be the other at once, for the eye and for every rule. Set down, the flame SHALL burn on the lamp from the hand to where it lies, and a beached raft's lamp SHALL stand on its planks on whichever shore. Every peer draws it from the light it already knows. The same with exactly 1 player, offline.

#### Scenario: Solo, four ways
- **GIVEN** one offline player with a lit torch
- **WHEN** they walk right, left, down and up, and stop
- **THEN** the torch is on the side they face, mirrored to the left and behind them going up, its flame trails while they walk and stands when they stop

#### Scenario: On a client
- **GIVEN** a host carrying a torch and a client
- **WHEN** the client draws the host's body
- **THEN** the torch is in its hand, and gone when the host puts it away

### Requirement: A flare is seen thrown
A flare thrown SHALL be seen to leave the hand of the one who threw it, whoever stands nearer to where it falls, fly in an arc of about a third of a second to where the host says it burns, bounce once and open its pool as it lands; it burns with sparks and red smoke that leans with the wind, and its burnt stick smokes for a few seconds. For the patrol it SHALL be a decoy from the moment the host throws it, as before. A peer that joins while it burns SHALL find it lying there. The same with exactly 1 player, offline.

#### Scenario: A teammate in the way
- **GIVEN** a player who throws a flare past a teammate
- **WHEN** either of them sees it thrown
- **THEN** it leaves the thrower's hand on both screens

#### Scenario: Solo, a throw
- **GIVEN** one offline player with a flare at night
- **WHEN** they throw it
- **THEN** it crosses the dark in a small light of its own, lands and lights the beach red, and leaves a smoking stick when it is out

### Requirement: What cooks shows its heat
A pot on a lit fire or a lit stove SHALL have the flames round it, two small licks at its sides while the fire burns low or the rain is putting it out, and with something in it bubbles and steam; off the boil, none. What roasts SHALL send up a thin wisp while it is raw over a lit fire, and when it is done three quick white puffs and a hop of the pieces, once, on every peer that saw it raw. A still that drips SHALL be seen to drip: the drop swells, falls and leaves a ring. What hangs on a drying rack SHALL swing by a pixel. Stirring, feeding a fire and putting one out SHALL throw chips as other work does. Nothing here changes what is cooked or when. The same with exactly 1 player, offline.

#### Scenario: Solo, a stew
- **GIVEN** one offline player with a pot of fish on a lit fire
- **WHEN** the fire goes out
- **THEN** the pot bubbled and steamed until then, and is still after

#### Scenario: Solo, a roast across the camp
- **GIVEN** one offline player who left a fish over the fire
- **WHEN** it is done
- **THEN** three white puffs go up and the fish hops once

### Requirement: Water drawn and water caught are seen
A well's bucket SHALL go down and come up in steps: from the curb over the water, its rim under, and out of sight, and the same way back when its wait ends or its rope is mended. A rain catcher SHALL show how many cups it holds, each number its own pool, and while it rains drops SHALL fall in its tarp, bouncing off the dry cloth and ringing in the water; none with "Reducir destellos" on. Drawing only: the cup, the wait and the fill are what they were, and it is the same with exactly 1 player, offline.

#### Scenario: Solo, a cup from the lighthouse's well
- **GIVEN** one offline player at a well whose bucket is on the curb
- **WHEN** they draw a cup
- **THEN** the cup is theirs at once, and the bucket swings over the water, dips and is gone, and comes back the same way 20 seconds later

### Requirement: The power cut is seen
When a generator starts or is fixed every peer SHALL see it cough three times with puffs and a bulb that stutters, and its far light SHALL come up with the same beats; while it runs its engine shakes by a pixel, behind whoever stands before it, and its exhaust leans with the wind. When an apagón cuts it, its light SHALL brown out, stutter for less than a second and close in, and black smoke SHALL rise from it. Whether it gives light for any rule SHALL change on the frame the host says. A peer that joins SHALL see it as it is. With "Reducir destellos" on nothing stutters. The same with exactly 1 player, offline.

#### Scenario: Solo, the cut
- **GIVEN** one offline player in the light of a running plant
- **WHEN** the apagón cuts it
- **THEN** no rule counts its light from that frame, and on the screen it browns out, stutters and closes in

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on
- **WHEN** the plant is fixed
- **THEN** its bulb and its light come up with no stutter

### Requirement: What grows answers the wind
The trees, shrubs, low plants and brush of an island SHALL bend in the wind the palms lean in (`PalmWind.blow`), each about its own foot, in whole pixels, a few steps a second, and over a thicket, whose leaves are one canopy, the bend SHALL pass as a wave inside an outline that stands: downwind and steady in the trade wind, the other way and hardest in a storm's gusts, front by front as the palms do. In a weather whose data has a `breath`, small puffs SHALL cross the island to the east every few seconds and stir what they pass, turning a few of its leaves to their pale side; palms do not answer a puff. In a weather with no breath, and while a storm with a build-up is warned, no puff blows. The wind is a pure function of the day clock, the weather and the place, so every peer sees the same. It costs no node a plant. Drawing only, and the same with exactly 1 player, offline.

#### Scenario: The brisa bends the grass
- **GIVEN** one offline player on an island with grass, shrubs and palms, in the brisa
- **WHEN** a few seconds pass
- **THEN** grass and shrubs lean the way the palms do and swing about that lean, each plant in its own time, their feet where they were

#### Scenario: Dead air
- **GIVEN** one offline player on the same island in the calorón, or while a hurricane is warned
- **WHEN** a minute passes
- **THEN** no plant moves

#### Scenario: One gust for palms and grass
- **GIVEN** a squall over one offline player's island
- **WHEN** a gust crosses the view
- **THEN** the wind over the grass is the wind over the palms at every column of the view

### Requirement: What stands by itself bends in the wind
The casuarinas, the lighthouse's mango and the scarecrow SHALL bend in the wind that bends the trees and the grass beside them: they lean downwind, swing about that lean in whole pixels, slower the taller they are, and stand still in dead air. Their foot SHALL never move, and each tree of a picture that holds several swings in its own time. They still open round whoever stands behind them. With "Reducir destellos" on they lean and do not swing. Drawing only: the ground, who hides where and the simulation are untouched, and it is the same with exactly 1 player, offline.

#### Scenario: Solo, a squall over the storm key's casuarinas
- **GIVEN** one offline player beside the casuarinas in dead air, who sees them still
- **WHEN** a squall breaks
- **THEN** the trees lean to the west and swing, their feet where they were, and the player behind them is still seen

### Requirement: A rag on a pole answers the wind
The red rag that marks what somebody left far inland SHALL hang from its knot in still air, stir as a puff goes by, and fly from the side the wind comes from, faster in a storm, in the wind that bends the plants beside it. It is a few whole pictures, never bent or turned smoothly; its knot stays on its pole in every state of the thing it marks, and it is see-through where that thing is. Drawing only, and the same with exactly 1 player, offline.

#### Scenario: Solo, a brisa and a squall
- **GIVEN** one offline player by the raft that never left
- **WHEN** the brisa blows, and later a squall
- **THEN** the rag flies to the east in the brisa and to the west in the squall, and in dead air it hangs

### Requirement: Small life on an island
Every island SHALL show small living things, drawing only, from `small_life_tuning.tres`: shoals of small dark fish in the open shallows, that scatter from a player who wades near and gather again; butterflies on its flowers at dawn and by day, that leave a flower a player walks up to; dragonflies over its sweet water and pools by day and at dusk; cocuyos beside what grows at night, that go dark near a player and are never near a lit fire; and now and then by daylight a flock of small white birds that passes over the view and never comes down, its shadows crossing the ground. Where they live SHALL be laid by the island's art key, the same on every peer, at most one in each of the tuning's blocks. They SHALL stay out of rain, of a storm and of a storm's warning; the fish stay until it blows. They SHALL answer only to the view, the players, the lit fires, the hour and the weather, and never to a creature. They SHALL never be an entity, be synced, block a step, be offered to a player, be drawn at the size of an item, or change anything. Only what is near the view is stepped, and a part is drawn again only when it looks different. It works the same with exactly 1 player, offline.

#### Scenario: A solo player wades by
- **GIVEN** one offline player on a calm morning, at the shallows where a shoal rests
- **WHEN** they wade toward it
- **THEN** the fish dart apart away from them and gather again in open water farther on, and nothing the player can do or lose has changed

#### Scenario: Each in its hour
- **GIVEN** one offline player's island
- **WHEN** a morning, a night and a warned squall come
- **THEN** butterflies are out in the morning and no cocuyo; cocuyos at night and no butterfly; and nothing on the flowers or in the air once the squall is warned

#### Scenario: A hidden creature stays hidden
- **GIVEN** a shark under a shoal and a patrol in the brush by a flower, with one offline player far from both
- **WHEN** a minute passes
- **THEN** no fish and no butterfly does anything it would not do without them

### Requirement: A cloud's shadow crosses the ground
In fair weather the shadows of a few small clouds SHALL cross the land and the shallows to the east, slowly, in whole pixels, over whatever stands there and under the signs and names: all day in the trade wind, and in a calm only outside the midday heat. There SHALL be none at night, in rain, fog or the calorón, nor under a storm or its warning. Each is faint, at most a fifth of its colour, and fainter with "Reducir destellos". Where they are SHALL be a pure function of the day clock, so every peer sees the same, and they SHALL shade nobody: no meter reads them. They are a few pictures, not a pass over the screen.

#### Scenario: Solo, a morning and a noon
- **GIVEN** one offline player on open sand in calm weather
- **WHEN** the morning passes into the midday heat
- **THEN** a cloud's shadow crosses the sand now and then in the morning, and in the heat there is none

### Requirement: Water rings what stands in it
A ring SHALL open now and then, each in its own time, at the foot of whatever stands in the water while the ground under it is water: a dock's piles, a moored or stranded hull, a drowned tree and the mangrove's roots; in the mangrove's black water the ring is dark and bubbles come up. Where the foot is, is data of the piece of scenery (`DecorLook.water_feet`). Over a still pool a short light slides now and then by day, in fair weather and without "Reducir destellos". Drawing only, the same for 1 player.

#### Scenario: Solo, the tide leaves a hull dry
- **GIVEN** one offline player by a hull that stands in the shallows at high tide and on sand at low tide
- **WHEN** the tide goes out
- **THEN** rings open at its foot while it stands in water, and none once the ground there is dry

### Requirement: The tide creeps
At a turn of the tide the sea's edge SHALL run over the cells that turn, in whole pixels and along an uneven line of foam, from the water's side to the land's as it comes in and back as it goes out, and never jump a cell. A turn or a flood step the clock foresees SHALL be drawn in the six seconds before it, so the edge arrives as the ground turns, and the king tide, which comes with a turn, is foreseen with it; a rise nobody foresees (the hurricane's surge) in the three seconds after it, unless it is deep. Whoever comes to an island SHALL find the tide drawn as it stands, never a turn that was over before they came, and only what the sea takes or gives back moves its edge: not a plate of a deck that gives way, nor a cave's chamber that falls dry. What comes out of the sea SHALL be drawn wet and dry in steps over half a minute. A bush SHALL go under, or come out, as the edge passes its own cell, and the brush of a cell that keeps its ground SHALL never leave the picture, so what hides a body is always drawn over it. The ground rules read SHALL turn at the same moment, all at once, as before, and once the edge has run its way every tile and mask is what the whole ground drawn again would have. Drawing only, with nothing sent.

#### Scenario: Solo, the sea comes in over the band
- **GIVEN** one offline player on the band of a coast cay in the last seconds of low tide
- **WHEN** the turn comes
- **THEN** the edge of the foam comes up the sand and reaches the last cell as the ground under their feet turns to shallows, and not a cell turned before that

#### Scenario: Solo, the final bar floods
- **GIVEN** one offline player on the final bar, seconds before its next ring goes under
- **WHEN** the step comes
- **THEN** the sea has run over that ring, and only that ring, by then

#### Scenario: Solo, the surge reaches the thicket
- **GIVEN** one offline player hidden in the brush beside a ring of land the hurricane's surge takes
- **WHEN** the sea runs over that ring
- **THEN** the bushes there go under one after another, and the bush the player is in is drawn all the while

### Requirement: An item catches the light
A pick-up lying in the open SHALL show a small star on the brightest pixel of its icon for a third of a second every eight, each item in its own time. One that lies concealed SHALL never show it, nor any with "Reducir destellos" on. It says nothing of what the item is. Drawing only, the same for 1 player.

#### Scenario: Solo, two jugs on the sand
- **GIVEN** one offline player near two items laid one after the other, and a concealed one
- **WHEN** eight seconds pass
- **THEN** each of the two has caught the light once, not at the same moment, and the concealed one not at all

### Requirement: A sighting comes and goes
A carrier's picture SHALL not appear or vanish from one frame to the next where the party can watch: when its window opens a boat SHALL slide to its place from farther out over the water, and when it shuts slide off again; a dolphin pod SHALL surface one dolphin after another, each nose, back and tail and the ring it leaves, turning back at the end of its run, and leave by staying under. Whoever lands in the middle of its hour SHALL find it in its place. It SHALL be offered, called and used from the moment its window opens until it shuts, wherever it is drawn. Drawing only.

#### Scenario: Solo, the fishing boat's hour
- **GIVEN** one offline player on the shore a fishing boat is called from, before its hour
- **WHEN** the hour comes and later ends
- **THEN** the boat slides in from out at sea within five seconds, stays, and slides off within four; and it could be called from the first moment of its hour and not after the last

#### Scenario: Solo, landing at dawn
- **GIVEN** one offline player who lands while the dolphins' window is open
- **WHEN** the island is first drawn
- **THEN** the pod is already there, never more than two of the three up at once

### Requirement: Everybody's body lives
Every standing person who is no player SHALL be drawn alive on every peer: breathing and blinking in a time of their own, so two of them never move together, with legs that keep the pace of the way they go, in whole pixels. One SHALL turn to a player who comes within 3 tiles in plain sight and turn back to how they stood when that player has gone past 4 tiles, and SHALL never turn to a player who hides. A person who waits hidden, crouched where they are to be found, turns to nobody, and nor does one whose hurt is drawn on them (Dayana and her splinted ankle), so that it stays in sight. All of it is drawing, never moves the person, and is the same with exactly 1 player, offline.

#### Scenario: A solo player walks up to Ramón
- **GIVEN** one offline player ten tiles from Ramón, who stands facing the sea
- **WHEN** they walk up to him from his left, wait, and walk away again
- **THEN** he breathes and blinks all along, turns to his left when they are 3 tiles away, and faces the sea again a second after they have gone

#### Scenario: One who hides is not given away
- **GIVEN** a solo player hidden in a bush two tiles from a neighbour
- **WHEN** the neighbour is drawn
- **THEN** they do not turn to the bush

### Requirement: Whoever talks moves their hands
While a person's talk window is open, or a line they call out shows over them, their hands SHALL move on every peer that sees it: for as long as the window is open, or for a time that goes with the letters of the line, between 0.8 and 2.6 seconds. In a talk between several people only the one whose line shows moves theirs.

#### Scenario: A solo player hears a call
- **GIVEN** one offline player beside a companion
- **WHEN** the companion calls out a line
- **THEN** its hands move while the line can be read, and then rest

### Requirement: Companions walk with their legs
A companion on an island SHALL be drawn on every peer with the frames of the way it goes: walking, running with dust behind it when it hurries, wading on its feet in the shallows as deep as a player beside it, swimming with its arms in deep water, cut at the water line, and treading water where it stops. One whose walk a status slows (a broken ankle) limps: it goes down a pixel at every other step until it is cured. At rest it breathes, looks at the nearest player when they have moved or it has called out, and otherwise at nothing for long. Its status overlays, its shadow and its marks go with the figure. The drawing SHALL never move the companion's body, and with the art stripped the companion works the same.

#### Scenario: Solo, Papo comes after you
- **GIVEN** one offline player with Papo in the party
- **WHEN** they walk off to the right and he follows
- **THEN** he is drawn from the side with all the frames of a walk, and stands breathing when he arrives

#### Scenario: Dayana's ankle
- **GIVEN** a solo player with Dayana in the party, her ankle not yet cured
- **WHEN** she follows them
- **THEN** she limps, and walks like anybody once it is cured

#### Scenario: Into deep water
- **GIVEN** a companion that follows its player off the beach
- **WHEN** the water is over its head
- **THEN** it is drawn swimming, cut at the water line, with no shadow on the water

### Requirement: The party keeps apart
Companions whose places are within a few pixels of each other SHALL be drawn beside each other, each in a slot that depends on its order in the party, so none hides another, on dry ground only, and at most 14 pixels from its place. They go to the slot and back a pixel at a time. A dead companion SHALL lie at its own place, the same on every peer: it goes back there as it falls, and makes no room for whoever comes near. The place itself, the talk point, the aura and every reach stay where the host has them.

#### Scenario: Three companions, one player
- **GIVEN** one offline player who stands still with Papo, Dayana and Yusnavy in the party
- **WHEN** the three have come as near as they come
- **THEN** each of the three faces can be seen, and the prompt for each is at its own place

#### Scenario: Solo, a friend's body
- **GIVEN** one offline player with a companion who has died on the sand
- **WHEN** another companion comes to stand there, and leaves
- **THEN** the body does not move

### Requirement: Companions work beside you
While a build moves on near a companion whose skill makes that build faster, the companion SHALL be drawn stepped up to it, at most 20 pixels, with its hands at work, on every peer. The raft, and a job on it, is near from anywhere along its picture, and the companion steps up to the nearest side of it, not along it and not onto it, and is turned to where the hands of whoever works there are turned. A mend, a fitting and a fire go on by themselves, so while whoever began one holds something else beside it, the companion stays at it. It stops within a second of the build stopping. A companion whose skill does nothing for the build, or reaches nobody who works at it, SHALL not be drawn working.

#### Scenario: Solo, Papo at the raft
- **GIVEN** one offline player with Papo and Dayana beside the raft site, its materials in
- **WHEN** the player holds the work
- **THEN** Papo steps up and works with his hands, Dayana does not, and Papo steps back when the player lets go

#### Scenario: Solo, at the far end
- **GIVEN** one offline player who builds the raft from its far end, five tiles from the cell it is built from, with Papo beside them
- **WHEN** the player holds the work
- **THEN** Papo steps up to that end, turned to it, and works with his hands

#### Scenario: Solo, the player's hands elsewhere
- **GIVEN** one offline player who began a mend of the raft, with Papo beside it
- **WHEN** they hold interact on something else within reach while the mend goes on
- **THEN** Papo stays at the mend, and it goes on twice as fast as without him

#### Scenario: Solo, too far from who works
- **GIVEN** one offline player who builds the raft from one end, and Papo beside its other end, farther off than his skill reaches
- **WHEN** the player holds the work
- **THEN** the work goes no faster for him, and he stands with free hands

### Requirement: What a companion needs and fears shows on its body
A standing companion that has meters SHALL show thirst and hunger with the same gestures ("Meter idles") and from the same points as a player's body does. A companion that is frightened SHALL be drawn with its back to the nearest lit fire, trembling a pixel in short bursts. Neither shows while it walks or swims.

#### Scenario: Solo, El Chino by the fire
- **GIVEN** one offline player with El Chino, who fears a fire in view of a patrol
- **WHEN** the player lights one beside him at night
- **THEN** he turns his back to it and trembles

### Requirement: A companion's arm is seen
When a companion throws its stone or its rope, every peer SHALL draw the arm going out and the stone on its way to the animal it hits, in at most 0.2 seconds, or the rope to the swimmer it brings in and the swimmer coming along it to the beach. What the throw does, and when, does not change.

#### Scenario: Solo, Yusnavy's rope
- **GIVEN** one offline player swimming within reach of Yusnavy's rope
- **WHEN** he throws it
- **THEN** a rope goes from his hands to the player, and the player's figure comes in along it to where the body already is

### Requirement: A companion's death is seen
A companion that dies before a player's eyes SHALL fall over its feet toward the side it faced, as a player does, lie there, and turn grey half a second later. One first seen dead lies there from the start, and one the water took was not on its feet: it does not stand up to fall.

#### Scenario: Solo, he falls
- **GIVEN** one offline player who sees a companion die
- **WHEN** it is drawn
- **THEN** it turns to the ground over about a third of a second, on a lying shadow, and only then loses its colour

### Requirement: Companions aboard live
A companion seated on a crossing's deck SHALL breathe, look out to sea now and then, turn to a swell that is coming, tremble in the last moments before it lands (not with "Reducir destellos"), slide 4 pixels along the planks when it lands and come back, stand and reach out to a rider in the water, and throw its arms up when the rider is back, and only then: nobody cheers one the sea kept. When the deck breaks it SHALL swim from its seat to its place in the water. Every peer draws the same from the crossing's own clock and plan. A companion is drawn at no work aboard that it does not do.

#### Scenario: Solo, a swell with Papo aboard
- **GIVEN** one offline player on a raft with Papo
- **WHEN** a swell comes from the west and throws the player into the sea
- **THEN** Papo turned west before it landed, slides with it, gets up, reaches out to the player, and cheers when they are back on deck

### Requirement: What a companion gives is seen
On every peer, a thing a companion found SHALL leave its hands with its arm's swing and fly from there to before the player's feet. A companion that tends SHALL, once every 5 s while a hurt player who is up stands within its skill's range, put its hands to them for 1.5 s when they are 2 tiles away or less, and a small green cross SHALL go up beside that player. A companion aboard that plugs leaks SHALL get up from its seat while the shared deck has a leak, walk along the planks to the oldest one, work at it with its hands and go back to its seat once it is plugged. None of it SHALL give, heal or plug anything: the host's own rules do.

#### Scenario: Solo, a coconut
- **GIVEN** one offline player with Yusnavy two tiles away
- **WHEN** he tosses a coconut
- **THEN** his arm swings and the coconut goes from his hands to the sand before the player

#### Scenario: Solo, Dayana's hands
- **GIVEN** one offline player with 60 health and Dayana beside them
- **WHEN** 5 s pass
- **THEN** her hands were on them for a second and a half and a green cross went up

#### Scenario: Solo, Papo at the leak
- **GIVEN** one offline player at sea with Papo seated aboard
- **WHEN** a leak opens and is then plugged
- **THEN** he walks to it, works at it and is seated again

### Requirement: Soldiers show what they are doing
Every peer SHALL draw a shore soldier turned the way it really looks while it stands. When it starts a chase it SHALL hop and show a mark over its cap for 0.7 seconds, and run with the frames of a run and dust at its heels. While it searches a place it SHALL bend over it and rise again. When it catches a player its arm goes out. A peer that first sees a soldier already chasing SHALL see it run, with no hop and no mark. All of it is read from the soldier's synced place, state and facing.

#### Scenario: A solo player is seen
- **GIVEN** one offline player who steps out of a bush in a soldier's cone
- **WHEN** the soldier starts after them
- **THEN** it hops, a mark shows over its cap, and it runs

#### Scenario: A client sees the same
- **GIVEN** a host and a client, a squad ashore
- **WHEN** a soldier sees the host's player
- **THEN** the client also sees the hop, the mark and the run

### Requirement: The squad comes ashore in its boat
While a squad's dinghy is on its way, every peer SHALL draw the squad in it, a figure a soldier, in the looks the soldiers will have: seated and pulling with the oars over water, out of it and hauling it over dry sand, with sand flying at the stern. The soldiers who come ashore SHALL be drawn stepping from the boat's side to their own places. When the boat leaves, each soldier SHALL walk round the hull, never through it, to a place of their own at its side and wait there; they haul it to the water with its bow where it lay, get in one after another and row it out, the way they came out, backwards. Where the tide has covered the landing meanwhile they get in the same way, one after another, from where each of them stood. No soldier is drawn standing in the hull while it lies on the sand, and none is drawn in two places or in none. A dinghy players stole is still drawn nowhere.

#### Scenario: A solo player watches them land
- **GIVEN** one offline player whose spot brings a squad
- **WHEN** the dinghy comes in, reaches the sand and lands
- **THEN** three soldiers row it, then haul it up the beach, then walk away from its side, and at no moment is the boat empty or does a soldier appear from nowhere

#### Scenario: Solo, they leave
- **GIVEN** exactly one offline player who watches a squad come back to its boat
- **WHEN** the last soldier is there and the boat rows out
- **THEN** each of the three stands at the hull's side, hauls it from there and then sits down in it, and from one frame to the next none of them, nor the bow, jumps

#### Scenario: Solo, the tide has come up
- **GIVEN** exactly one offline player who watches a squad whose landing the sea has covered since it came
- **WHEN** the squad leaves
- **THEN** the three get in one after another from the places where they stood at the hull, and from one frame to the next none of them jumps

### Requirement: Captives are led on their feet
A captive who is not downed SHALL be drawn on every peer standing and walking with their hands before them, never as a body dragged on its back, with a rope from their hands to the hand of the soldier who leads them, and sitting in the squad's boat while they are held in it. Whichever way they are led, down the picture as well, the figure SHALL be drawn so far from the soldier, behind him on the way or to one side of him, that he hides neither them nor the rope, in whole pixels and even steps, on the same side on every peer that saw the way so far; let go, it goes back to their own place, which the rules never moved. The rope goes when they are freed or sit in the boat, and stays while a squad that leaves takes them there. It is drawn from the soldier who leads them for whoever is caught, while the captain's scene plays as well.

#### Scenario: A solo player is caught
- **GIVEN** one offline player in good health whom a soldier catches
- **WHEN** the soldier leads them to the boat
- **THEN** they walk behind it on a rope with their hands tied, and sit down in the boat

#### Scenario: A client sees the captive
- **GIVEN** a host and a client, the client's player caught
- **WHEN** both draw them
- **THEN** both show them on their feet with their hands tied, until they are freed

#### Scenario: Solo, while the captain talks
- **GIVEN** exactly one offline player whose capture scene has started
- **WHEN** the soldier leads them over the sand under it
- **THEN** they are drawn on their feet, on the rope, a step behind the soldier, to the boat

#### Scenario: Solo, led down the beach
- **GIVEN** exactly one offline player who was caught north of the landing
- **WHEN** the soldier leads them south to the boat, toward the bottom of the picture
- **THEN** their face, their tied hands and the rope are seen all the way, the mark of the rope is over their head and not over his, and from one frame to the next the figure never jumps

#### Scenario: A guest is led
- **GIVEN** a host and a client, the client's player led down the picture
- **WHEN** both draw them
- **THEN** they are on the same side of the soldier on both screens

### Requirement: What is dragged has weight
A downed teammate who is dragged SHALL be drawn with a rope to whoever drags them, coming along in tugs, leaving a furrow and dust in dry sand. The dragged figure SHALL be drawn behind the one who drags, clear of their feet, and the one who drags in front of it; it is eased there and back in whole pixels, and only the drawing is. The rope SHALL stay between the same two for as long as the drag lasts, on every peer, however far ahead the one who drags has gone and whoever else stands by the way. What is said, written, marked or offered over the dragged one SHALL stand over their figure, not over their body's place. A heavy find carried by one SHALL be drawn low on the ground on such a rope, with the same tugs and furrow; carried by two it hangs between them and bobs with their steps; let go, it drops and the sand jumps. The furrow fades. Their real places and speeds do not change.

#### Scenario: Solo, a drum
- **GIVEN** one offline player hauling a drum over the beach
- **WHEN** they stop and let go
- **THEN** a rope and a furrow showed while they hauled, and the drum lies on the ground as before

#### Scenario: A host drags the client's player
- **GIVEN** a host dragging the client's downed player
- **WHEN** both peers draw them
- **THEN** both show the rope between the two, though only the host is told who drags

#### Scenario: The one who drags does not wait
- **GIVEN** a host and two clients, the host dragging one of them past the other
- **WHEN** the host walks on until they are more than eight tiles ahead
- **THEN** all three peers still show the rope from the host's hands to the one they drag, and it is gone when they let go

#### Scenario: The dragged one speaks
- **GIVEN** a host who dragged the client's downed player and let go
- **WHEN** the downed player says a quick phrase, and a wound of theirs is healed
- **THEN** on both peers the bubble's tail comes down on the lying figure, and "Sin sangrado" rises over it

#### Scenario: Solo, nobody to drag
- **GIVEN** one offline player who goes down
- **WHEN** they lie there
- **THEN** their figure lies on its body, with no rope and no shift

### Requirement: Getting up takes a moment
A player who is on their feet again SHALL be drawn sitting, then kneeling, then standing, over about a third of a second, and the nearest teammate standing beside them reaches out a hand. A step cuts it short, so nobody waits for it.

#### Scenario: Solo, up again
- **GIVEN** one offline player whose last stand ends well
- **WHEN** they get up and press nothing
- **THEN** they are drawn sitting, kneeling and standing in that order

#### Scenario: Walking at once
- **GIVEN** a player who has just been raised
- **WHEN** they walk at once
- **THEN** they are drawn walking from the first step

### Requirement: The body says it too
A quick-chat phrase SHALL move the body of the player who says it, on every peer, with the bubble: a hop for *¡Dale!* and *¡Vámonos!*, both arms up for *¡Ven pa'cá!* and the same with a jump for help, a hand to the mouth for water, a no with the whole body for *¡Espérate!*, a start with an arm out for *¡Cuidao!*, a nod for thanks. It never holds the player, and a player who is down, in the water or crouched makes none.

#### Scenario: A client calls for help
- **GIVEN** a host and a client, both standing
- **WHEN** the client says *¡Ayuda!*
- **THEN** both peers draw the client's player with both arms up

#### Scenario: Solo, a phrase to nobody
- **GIVEN** one offline player
- **WHEN** they say *¡Dale!*
- **THEN** their body hops once, as it would with others there

### Requirement: Friends at play are seen playing
Two players at rock, paper, scissors SHALL be drawn face to face on every peer, each beating time with its fist while the hands are chosen and holding its hand out as both show, with the stone, the sheet or the scissors over it, the one that wins held higher than the one it beats; that one shakes and goes under, the loser's shoulders fall and the winner jumps. A draw begins again, and it ends at once when the game does. A thing thrown to somebody whose hands are busy SHALL make them start as it comes down on them. It is drawing only: nobody is held, moved or hurt, nothing more is sent, and it settles nothing. With one player there is nobody to play with and nothing is drawn.

#### Scenario: Paper against stone
- **GIVEN** a host and a client at rock, paper, scissors
- **WHEN** the host shows paper and the client stone
- **THEN** both peers draw the sheet over one hand and the stone over the other, the stone goes under, the client's shoulders fall and the host jumps

#### Scenario: A coconut nobody could catch
- **GIVEN** a player at a timed job
- **WHEN** a friend throws them a coconut
- **THEN** they start as it reaches them, their Salud is unchanged, and it lies at their feet

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they stand on the beach
- **THEN** none of this is drawn

### Requirement: A pitch is played with the body
From the moment a pitch is thrown (`al-bate`) until it is swung at or is in their hands, every peer SHALL draw its batter standing turned to whoever threw it, the stick back over the shoulder and never still. The ball SHALL spin in quarter turns on its way and stay at the batter's hands for as long as a late swing may still reach it; it is gone the instant the host says what became of it. A batted ball SHALL leave a short trail, longer for a long one, and raise sand or water where it comes down unless somebody stands there to catch it. The batter jumps after a long one and their shoulders fall after three strikes. It is drawing only: when a swing meets the ball is as before, nobody is held, and nothing more is sent. A peer that does not know which stick the batter holds draws a plain one. With one player nobody throws and nothing is drawn.

#### Scenario: A long one
- **GIVEN** a host with a stick and a client who throws them a coconut
- **WHEN** the host swings as it arrives
- **THEN** both peers see the stick held back until then, the ball fly off with its trail and raise sand where it falls, and the host jump

#### Scenario: Nobody swings
- **GIVEN** a pitch on its way to a player
- **WHEN** they do not swing
- **THEN** it ends in their hands, their arms come down to it, and they stand as before

#### Scenario: Solo
- **GIVEN** one offline player with a stick in hand
- **WHEN** they stand on the beach
- **THEN** there is no stance and no ball

### Requirement: The guard rows a friend back
A player the coast guard sets down on the landing beach (`sin-gasolina`) SHALL be seen to come from its dinghy on every peer that sees the beach: the boat lies at the nearest water within 7 tiles with two of the guard in it, the player is put over its side and lands with a puff of sand, and the boat rows out to sea and is gone within 4 seconds. The player stands where the host says and is free to walk from the first instant. With no such water near no boat is drawn. It is drawing only.

#### Scenario: Set down on the beach
- **GIVEN** a client the patrol took from an island the host is still on
- **WHEN** the guard brings them back
- **THEN** both peers see the dinghy at the water's edge, the client land on the sand, and the boat row away

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** a patrol catches them
- **THEN** no dinghy brings them back, as nobody is left ashore to bring them to

### Requirement: The crab has a life of its own
A dead player's crab (`de-cangrejo`) SHALL be drawn on every peer digging its way out of the sand, eyes first, and going down into it when its player stops, comes back or drops; one that is brought beside a friend goes down where it was and comes up there. What it carries rides at its whole size behind its eyes and is lifted from the ground and lowered to it. It lifts a claw now and then while it stands, both with a warning, and dances from side to side to its own joke. In the shallows its legs are under the water and it leaves rings. It is drawing only: the host moves it, its player walks it from the first instant, and the view leaves it the instant they stop.

#### Scenario: Going down and coming up
- **GIVEN** a dead client who watches the host
- **WHEN** they become the crab, and later stop
- **THEN** both peers see it dig out beside the host, and dig in where it stood, and the client's view is on the host again at once

#### Scenario: A joke
- **GIVEN** a client who walks as a crab
- **WHEN** it jokes
- **THEN** every peer reads the joke and sees it dance

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they die
- **THEN** there is no crab, as the run is over

### Requirement: The dominoes have a table
While players sit at the dominoes, every peer SHALL draw a table between them, each player sitting round it and facing it, at most 14 pixels from their own place. With one player the table stands beside them and the nearest companion who may take the seat is drawn sitting across from them. Tiles are laid one after another with a lean and a slap, and washed when the hand is out, at a hand's own pace however fast the night runs meanwhile. The table is set down when the game starts and fades when it ends. It is drawing only: nothing is sent, and the rules of the game do not know of it.

#### Scenario: Solo, a game with Papo
- **GIVEN** one offline player with Papo and the dominoes, by a fire at night
- **WHEN** they deal
- **THEN** a table stands between them, both sit at it face to face, tiles come down in turn, and the table is gone when the player gets up

#### Scenario: Two peers, one table
- **GIVEN** a host and a client at the dominoes
- **WHEN** each draws it
- **THEN** both have the table in the same place with both players sitting at it

### Requirement: The smugglers come and go in their boat
When the smugglers' boat comes ashore while a peer is on the island, that peer SHALL see it run up from the water with the smuggler in it, who hops off onto the sand; when they shove off, the smuggler gets in and the boat slides back, out to sea and out of sight. With the tide out it is pushed the last of the way over the sand. The figure and the boat at rest are as before. They can be talked to, or are gone, from the moment the host says so, whatever is still being drawn. A peer who arrives with them already there sees no trip.

#### Scenario: Solo, dusk on the far island
- **GIVEN** one offline player on the island where the smugglers will stand
- **WHEN** night falls
- **THEN** the boat comes up the beach with white water at its stern, the smuggler hops off, and at dawn both leave the same way

### Requirement: Sunstroke sees double
While the watched player has sunstroke, the blur over their screen SHALL be the picture seen twice: a second one a few whole pixels off, drifting slowly, with the rows of both swimming a pixel or two, under a light warm wash. No pixel of it is softened. It SHALL come and go in a few steps in about half a second, and be there at once when whoever is watched has it already. With "Reducir destellos" on it is double and nothing in it moves. It goes when the watched player dies, as the haze does. What stays sharp under it, when it begins and when it ends are otherwise unchanged. Drawing only, on that player's screen alone, and the same with exactly 1 player, offline.

#### Scenario: Solo, the sun wins
- **GIVEN** one offline player whose Calor reaches 100
- **WHEN** half a second passes
- **THEN** they see everything twice, the second picture whole pixels off, and once their Calor falls below 60 it is gone in half a second

#### Scenario: Reduced flashes
- **GIVEN** the same with "Reducir destellos" on
- **WHEN** ten seconds pass
- **THEN** the second picture stays where it is

### Requirement: A theft is seen
What a creature takes off a player SHALL be seen on every peer going from that player's hands to the thief, in the flight of "What is won flies to the hands" but lower, whole to the end and within 0.25 s. A thief that steals beside its nest is home before that: the thing SHALL fly on to where the thief went in, and be seen half in there for 0.08 s, also when the thief was gone before the theft was drawn. What a thief carries off SHALL from the flight on be drawn on it, whole and in whole pixels: over the claws of a crab, in the mouth of a rat or a dog, in the beak of a bird, where its art entry says. It stays there until the thief is home, has eaten it or drops it; what it took off the ground is picked up where it lies, with no flight. A thief that is killed keeps it until the blow is seen to land, and then it flies out with the rest; one killed while the thing is still in the air drops it with the blow, too. It SHALL leave the thief in the same frame in which it is first seen on its way to the ground, so that no frame shows two of it or none, whatever the length of the frames. A creature whose art entry gives no place for it (the pelican, whose bag shuts on the fish; the remora, under the water) SHALL show the flight only. Which thing it is and whom it came from SHALL come from the host with the creature, only when it changes, and to a friend who joins later too. The rules of the theft are unchanged. The same with exactly 1 player, offline.

#### Scenario: Solo, a raid crab and a coconut
- **GIVEN** one offline player with a coconut in the bag and a raid crab that pinches them
- **WHEN** it takes the coconut
- **THEN** the coconut is seen flying from the player's hands to the crab, and the crab walks home with it over its claws

#### Scenario: Solo, the thief is killed
- **GIVEN** one offline player and a raid crab that carries their coconut home
- **WHEN** they kill it with a machete
- **THEN** the coconut is over its claws until the stroke lands, and then flies out to the ground, and in no frame are there two of it or none

#### Scenario: Everybody sees it
- **GIVEN** a host, a client and a raid crab that robs the client
- **WHEN** it walks home
- **THEN** both peers see the same thing over its claws, from the flight on

#### Scenario: A friend's blow beside it
- **GIVEN** a thief with a coconut that one player has just killed
- **WHEN** a friend's blow at another one a hand's breadth away is still to land
- **THEN** the dead thief stands with the coconut until that one lands too, and only then the coconut is seen to fly out

#### Scenario: Solo, off the ground
- **GIVEN** one offline player and a land crab that comes on a fish somebody left
- **WHEN** it takes it
- **THEN** nothing flies, and the fish goes with the crab

#### Scenario: Solo, beside the nest
- **GIVEN** one offline player with a coconut who runs past a crab nest
- **WHEN** a crab pinches them within a step of the nest and is home at once
- **THEN** the coconut is seen flying from the player's hands into the mouth of the nest, and is gone there

#### Scenario: Everybody sees it go in
- **GIVEN** a host, a client and a crab that robs the client beside its nest
- **WHEN** the crab is gone on both screens
- **THEN** on both the coconut flies on to the nest

### Requirement: The boa goes round the one it holds
While a hidden ambusher that keeps to its hole holds a player (the boa), it SHALL be drawn round that player, who stands in its coils, sliding there from its hole in three whole-pixel steps within 0.25 s and back the same way when it lets go. Drawing only: its place, its reach and where a blow finds it are its hole's. Every peer draws it by the player it already sees held. One that drags its prey (the crocodile) moves itself and is drawn where it is. The same with exactly 1 player, offline.

#### Scenario: Solo, held from beside the hole
- **GIVEN** one offline player who stands a tile from a boa's hole
- **WHEN** it takes hold of them
- **THEN** within a quarter of a second its coils are round their feet, and the boa's own position has not changed

#### Scenario: Solo, it lets go
- **GIVEN** the same player, held
- **WHEN** they break free
- **THEN** it slides back to its hole and goes under there

### Requirement: Animals on one spot are told apart
The crabs, the rat, the feral and the stray dogs, the hutía, the iguana, the reef and the bull shark, the gulls, the pelican and the frigatebird of one session that stand on the same spot (within 6 px of each other) SHALL be drawn a few whole pixels apart, side by side, the same on every peer: each on the side of the other it stands on, or, where neither is to one side, by their names. They step apart and together a pixel at a time, stay apart until there is a clear gap between them, and never change sides back and forth. What stands over a body and what a blow throws up follow the drawing. Every other animal stays where it is, and so does one of these on a perch or a head and one that holds somebody. Drawing only. The same with exactly 1 player, offline.

#### Scenario: Solo, two raiders of one nest
- **GIVEN** one offline player and a stirred nest that sends out two raid crabs on one path
- **WHEN** both stand before the player on one spot
- **THEN** two crabs are seen, 8 px apart, and their places in the rules are what they were

#### Scenario: Solo, no jitter
- **GIVEN** one offline player and two crabs whose gap wavers between 4 and 9 px for two seconds
- **WHEN** they are drawn
- **THEN** each changes its side offset once at most

### Requirement: The castaway aboard is seen
From the moment he is pulled up until the crossing ends, the castaway SHALL be drawn on the deck in a seat after the companions', with the face of the man in the water, and SHALL live there as a companion does ("Companions aboard live"). When the deck breaks he swims beside the riders. Every peer draws him, also one who joins afterwards. The same with exactly 1 player, offline.

#### Scenario: Solo, pulled aboard
- **GIVEN** one offline player on a raft with the castaway in reach
- **WHEN** they pull him aboard
- **THEN** he is seen seated on the deck, and nobody was there before

#### Scenario: Solo, with Papo aboard
- **GIVEN** the same player with Papo aboard
- **WHEN** the castaway climbs up
- **THEN** Papo keeps his seat and the castaway takes the next

### Requirement: What comes over the sea comes from outside the picture
On a crossing whatever comes over the sea or goes away over it, a swell, a cutter, a boat, a rock, driftwood, a mat, a waterspout, flotsam, a thing that floats by, a bird that flies off, SHALL enter over the edge of the picture and leave over it, and SHALL NOT appear or vanish inside it. The edge is the picture's own, for any window, zoom or phone, and not the sea's the rules count by; a kick of the camera does not move it. A fish that leaves the hull (the remora shooed off, the needlefish at daybreak) goes down into the sea as it swims off: in 6 steps, 2 px lower and fainter at each, until nothing of it is seen, before it is gone. The sperm whale, once its flukes stand out of the water, goes under in 6 steps too, 3 px at each. When it reaches the vessel, and what can be met, grabbed or touched, do not change. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, a wider window
- **GIVEN** one offline player on a crossing whose picture is wider than another's
- **WHEN** a swell is called on both
- **THEN** each crest starts beyond its own picture, and both land on the same second

#### Scenario: Solo, a waterspout goes by
- **GIVEN** one offline player and a waterspout that has passed the raft
- **WHEN** its foot has left the picture
- **THEN** what is left of it over the edge is still drawn, until nothing is

#### Scenario: Solo, the booby leaves
- **GIVEN** one offline player with a booby on the raft
- **WHEN** a squall sends it off
- **THEN** it flies until it is out of the picture, and is not gone over open water

#### Scenario: Solo, the remora is shooed off
- **GIVEN** one offline player who shoos the remora off the hull
- **WHEN** it swims away
- **THEN** it sinks and pales a step at a time, and nothing of it shows in the frame in which it is gone

#### Scenario: Solo, the whale dives
- **GIVEN** one offline player on a far crossing beside a sperm whale that has breathed
- **WHEN** it goes down
- **THEN** its back goes, its flukes stand up, and they are under before it is gone

### Requirement: The stern line is worked by hand
On every peer, whoever pays out the stern line SHALL be seen casting it, from the timed hold that peer already has: the arm goes back, the float flies out astern and splashes, and the line hangs from the hand. As the line is out the float SHALL run on astern from there to its trailing place in 0.4 s; let go before that and it comes back in. When a fight ends with the line still out, the float SHALL run back out from where it was in half a second. A landed fish SHALL come out of the water at the hook with a splash. While a fish is fought, how far in it is and how far the line is loaded SHALL be drawn over everybody aboard, under the feet of whoever holds the line, or held it last in that fight. Whoever joins finds the line where it is. The holds, their times and the odds do not change. The same with exactly 1 player, offline.

#### Scenario: Solo casts
- **GIVEN** one offline rider at the stern with a fishing line
- **WHEN** they hold interact for the cast
- **THEN** the arm goes back and out, the float splashes astern within the hold, and it runs out to its trailing place with no jump

#### Scenario: Solo reads the strain
- **GIVEN** the same rider with a fish on, standing at the point
- **WHEN** they reel while it runs
- **THEN** both bars show whole at their feet, over the figure

#### Scenario: A client watches the host
- **GIVEN** a host and a client on one raft
- **WHEN** the host casts, fights and lands a fish
- **THEN** the client sees the same arm, the same float, the bars at the host's feet and the fish fly to the host's hands

### Requirement: Over the side they hung on
Whoever climbs aboard, or is pulled, SHALL be drawn climbing over the side they hung on and walking from there to their place, on every peer, whichever of the host's messages comes first: their place or their state. Whoever the host has on a deck that floats SHALL be drawn as aboard, whatever their state still says. Whoever it has in the water SHALL be drawn as a swimmer, however hard they swim at the hull and however late or bunched their steps reach the host: no climb SHALL begin, the way back aboard, their own prompt and a teammate's hold on them, SHALL stay offered, and on every guest's screen the hull SHALL hold them at its side. The same with exactly 1 player, offline.

#### Scenario: The place comes first
- **GIVEN** a client that sees a rider hang at the raft's east side
- **WHEN** it is told their place on the deck some frames before it is told they are aboard
- **THEN** they climb over the east side and walk in, and are in no frame a swimmer in the planks

#### Scenario: A guest swims at the hull on a slow line
- **GIVEN** a guest in the water at the raft's side whose steps take 0.15 s to reach the host
- **WHEN** they keep the stick toward the raft
- **THEN** on their own screen they stay in the water at its side, with the prompt to climb aboard, until the host has them aboard, and in no frame inside the planks

#### Scenario: The third one watches a swimmer
- **GIVEN** a host and two guests, the first in the water swimming at the hull, their steps reaching the host eight at a time
- **WHEN** the second guest holds on to pull them in
- **THEN** on the second guest's screen the first is in the water in every frame, and the hold is not broken off

#### Scenario: Solo
- **GIVEN** one offline rider at the raft's side
- **WHEN** they climb aboard
- **THEN** they come over that side

### Requirement: A bubble keeps its side and its shape
A speech bubble SHALL choose its side (over its speaker or under them) and the width of its rows while it opens, in its first quarter of a second, and keep both for as long as it shows. For whatever comes near it later it moves by the pixels it needs on its own side. It SHALL change side only when part of it has been out of the picture or behind a window of the HUD for half a second and all of it can be read on the other side; it is then there at once, and does not cross its speaker. When it cannot be read whole there either, and can in wider and fewer rows (up to 256 px) on one of the two sides, it SHALL take those rows, at once and for as long as it shows. The rule holds for exactly 1 player, offline, and each peer decides it for its own screen.

#### Scenario: Solo at sea, the crossing's line comes and goes
- **GIVEN** a solo rider, offline, whose line hangs under them because the crossing's bar and its line are over the raft
- **WHEN** the crossing's line goes, and another comes
- **THEN** the bubble stays under the rider in the same rows until it ends

#### Scenario: Solo walks out of the picture's reach
- **GIVEN** a solo player whose bubble is over them
- **WHEN** they walk to where its rows are cut by the picture's top for longer than half a second
- **THEN** the bubble is under them from one frame to the next, and stays there

#### Scenario: Solo at sea, a line of two rows comes down with large letters
- **GIVEN** a solo rider, offline, with large letters, whose line of three rows is over them, and a prompt under them
- **WHEN** the crossing's line comes with two rows and covers the first of the three
- **THEN** within a little more than half a second the rider's line is whole in fewer rows, and keeps them until it ends

### Requirement: Thoughts wait while something hunts
What a player thinks aloud in their turn (the weather, the island, the smell of the red tide, what a cave looks like) SHALL wait while something hunts them: an animal within 7 tiles that chases, circles, stalks, strikes, rises off its nest or stands at bay, the crabs of a raid that is out or guards who search or chase, wherever these are on their island, or a shark that was called at sea. Whoever has the news keeps it until the hunt is over: what is no longer so by then is not said, and which way a thing lies is worked out as it is said. What waited behind another line as the hunt began waits 15 s at most and is then not said; a talk opened meanwhile holds it back as well (ui-shell "Your own head waits its turn"). A line already up stays, but for one that does not warn as the hurricane comes in (ui-shell "Telling the hurricane"), and what is held back does not follow a player who leaves the island. What answers a deed or warns of a danger does not wait: the dangers of ui-shell "A danger does not wait for a talk" (the king tide, the way out of a flooding cave, the last tide, the hurricane's warning and its start, a hat that a squall takes within 15 s), that the hat is gone, and what a squall is good for while the guards are ashore. These are said in their turn, after the line that is up, but for the way out of a flooding cave, which is said at once, over it; and no hunt holds any of them back; that the hurricane has passed is a thought. With exactly 1 player, offline, the same.

#### Scenario: Solo, a dog in the way of a thought
- **GIVEN** a solo player, offline, chased by a wild dog
- **WHEN** they would remark on the island's sandbanks
- **THEN** nothing is said until the dog has let go, and then it is

#### Scenario: Solo, a squall that has come in meanwhile
- **GIVEN** a solo player, offline, with guards after them as the air turns heavy
- **WHEN** the guards give up once the squall is here
- **THEN** nobody says that it will rain

#### Scenario: Solo, the sea comes for the sand
- **GIVEN** a solo player, offline, on the sandbar of a king-tide run, a patrol searching the island
- **WHEN** it is 45 s to the king tide
- **THEN** they say so with the patrol there

#### Scenario: Solo, the hat
- **GIVEN** a solo player, offline, with a hat on, a squall warned and a wild dog after them
- **WHEN** the squall is 15 s away
- **THEN** they say that the wind will take it, dog or no dog

#### Scenario: Solo, a talk opened before the hunt is over
- **GIVEN** a solo player, offline, whose thought waits for the guards who search the island
- **WHEN** they open a talk with somebody and the guards give up
- **THEN** the thought is not said over the talk, and is said once the talk is closed, if it is still so

#### Scenario: Solo, the storm comes in on a hunt
- **GIVEN** a solo player, offline, on the hurricane's key with a wild dog after them
- **WHEN** the storm comes in
- **THEN** they say so with the dog there, at once if what they were saying warned of nothing, and once it has been read if it did

### Requirement: What hunts is seen through a bubble
A speech bubble that lies over an animal in a hunt, a guard, or a shark on its pass at sea SHALL be drawn see-through enough to see them, going there and back in steps, and stay readable; at night no more than leaves what is behind it as dark as the night beside it. The marks of "Speech bubbles keep clear of the marks beside them" and the bubble's place do not change by it. With exactly 1 player, offline, the same.

#### Scenario: Solo, the dog behind the words
- **GIVEN** a solo player, offline, whose bubble is on show
- **WHEN** a wild dog that chases them goes behind it
- **THEN** within 0.15 s the dog can be seen through the plate, and the plate is whole again after it has left

### Requirement: The night opens where the bubble is drawn
The part of the night's dark that a speech bubble leaves clear SHALL be where the bubble is drawn in that frame, also while it walks to its place, so no dark lies on its words and no lit hole beside it. With exactly 1 player, offline, the same.

#### Scenario: Solo, a prompt comes under a line at night
- **GIVEN** a solo player, offline, at night with a line over their head
- **WHEN** a prompt comes and the bubble goes up to make room
- **THEN** in every frame of its way the clear part of the dark is under the plate

### Requirement: A float falls where its thrower stands
The float of a line thrown SHALL fall on the same water on every peer: it is measured from where the host has the line thrown, never from where the thrower is drawn. Drawing a cast SHALL end whatever the ground under that place is, deep water included. When a line can be thrown, its time and what bites SHALL NOT change. With exactly 1 player, offline, that place is where the player stands.

#### Scenario: One player by the deep
- **GIVEN** exactly 1 player, offline, on the shore by deep water with the line in hand
- **WHEN** they throw it
- **THEN** the float falls on deep water, one to three tiles out

#### Scenario: Read from over the deep
- **GIVEN** exactly 1 player, offline
- **WHEN** the float's place is asked for from a cell that is deep itself
- **THEN** the answer comes at once: deep water beside it, or a tile below when there is none

#### Scenario: A friend just out of the water
- **GIVEN** a host and a client, and the host's player who comes out of the deep
- **WHEN** they throw the line while the client still draws them over the deep
- **THEN** the client's game goes on, with the float where the host has it

### Requirement: Whoever lies over water lies in it
A player downed, dragged or dead over water, on an island or off a vessel, SHALL be drawn in it on every peer: the water line crosses the lying figure so that the legs, half the chest and no more than the near cheek are covered and both eyes are not, the shadow goes as soon as they lie in water, and once it is deep enough to float them a ring of foam goes round it and it rises and sinks one pixel as a swimmer does. Who was up when they went down there SHALL go in with one splash; a body first seen lying in the water SHALL not. On sand the tide comes over, the figure SHALL go under step by step as the water rises, and come out as it falls. Which water it is SHALL be read under the figure as it is drawn, also when it lies off its body's place, behind whoever dragged it. At sea there is no shore between the water and a deck: who is hauled aboard while down SHALL be drawn dry on the planks in the frame this peer first hears of it, by their place or by their state, whichever comes first. Getting up in the water is a swimmer's coming up from the first frame, wherever they last stood dry: nobody stands on the water, dives in again or makes another splash, also while the body's own state has not yet said that it swims. Afloat, nothing of the legs nor of a skirt over them SHALL show. Beside a vessel that floats, whoever lies in the water SHALL be drawn off its sides, the whole of them, drifting out to there from where a swimmer holds on, halfway between two boards that float side by side, whoever rides them, and clear of each where the one between them is gone; one who dies there stays there and SHALL not be drawn on the deck. Who died on a deck SHALL lie in the water once it has broken; and whoever a raft that floats again comes up under SHALL lie dry on it, wherever they died. A vessel that breaks lets go of whoever is in the water beside it little by little, with no jump. A companion who dies in water SHALL lie in it in the same way, with the same line, foam and bob and no shadow. What the body does and where it is do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, downed off the beach
- **GIVEN** one offline player swimming off the beach
- **WHEN** they go down there
- **THEN** one splash is thrown up, and they lie with the water over their legs, foam round them and no shadow, their face clear

#### Scenario: The tide comes in
- **GIVEN** a solo player who lies on wet sand at low tide
- **WHEN** the water rises over the sand
- **THEN** the water comes up over the figure step by step, with no splash

#### Scenario: Seen by the other
- **GIVEN** a host and a client, the client's player swimming
- **WHEN** the client's player goes down
- **THEN** both peers draw them in the water, with a splash on each

#### Scenario: One who joins late
- **GIVEN** a host lying in the shallows
- **WHEN** a client joins
- **THEN** the client draws them in the water with no splash

#### Scenario: Solo, raised in deep water
- **GIVEN** one offline player who lies in deep water
- **WHEN** they are raised, and their next step comes some frames later
- **THEN** their head comes up where they lay and they swim, with no jump, no dive and no splash

#### Scenario: Hauled aboard while down
- **GIVEN** two riders on a raft, one of them down in the water
- **WHEN** the other pulls them out
- **THEN** every peer draws them dry on the planks at once, with their shadow, and with no water line or foam

#### Scenario: Left at the edge of the beach
- **GIVEN** a host who drags the client's downed player out of the sea and lets go as soon as their body is on the sand
- **WHEN** both peers draw them, their figure still over the water
- **THEN** both show it lying in the water, and dry once it has been dragged onto the sand

#### Scenario: Solo, down beside the raft
- **GIVEN** one offline player in the water who holds on to the side of the raft
- **WHEN** they go down there, and then die
- **THEN** they drift out until nothing of them is over the hull, with no jump, and are still there once dead, while their body has not moved

#### Scenario: Solo, a companion who dies in the sea
- **GIVEN** a solo player whose companion swims
- **WHEN** the companion dies
- **THEN** they lie in the water with foam round them, their legs under it, and no shadow lies on the sea

#### Scenario: Beside a friend's board
- **GIVEN** three riders on three boards, one of them swimming toward a friend's
- **WHEN** they go down anywhere between two boards that float side by side
- **THEN** every peer draws them in the middle of the water between the two, over neither

#### Scenario: Dead aboard a raft that breaks
- **GIVEN** two riders on a raft, one of them dead on its planks
- **WHEN** it breaks
- **THEN** the dead one lies in the water with foam round them and no shadow, also for a client who joins after it

#### Scenario: A raft that comes up under somebody dead
- **GIVEN** a raft that broke, and a rider who died in the water where its deck was
- **WHEN** a friend makes it float again
- **THEN** the dead one lies dry on its planks, on every peer

### Requirement: The wind is not a walk
A body on its feet that presses nothing SHALL keep its pose and the side it faces while the wind carries it: it stands, crouches or works as it did. One who stands still, seen from the side, with free hands and no gesture running, has the feet apart and planted, and on loose ground (not on rock, coral or a deck) every few pixels a few grains run off under them, down the wind. One that walks SHALL be drawn walking the way it presses, against the wind or with it. Each peer SHALL tell the two apart from what it has: the motion it draws and the wind of the hour; nothing is sent. A frame that takes long does not change this: a figure that is drawn on past the last word of it, ahead of the wind, SHALL be drawn standing there until the wind has come as far, and the wind SHALL be counted for all the time that is drawn, also where the frame says that less has gone by. So it holds however long a computer stops, on its own screen and on everybody else's. A roof, a wall or a lee that stops the wind stops this too. "Reducir destellos" changes nothing here. The same with exactly 1 player, offline.

#### Scenario: Solo, standing in the hurricane
- **GIVEN** one offline player on open sand in the hurricane, facing the sea, who presses nothing
- **WHEN** the wind carries them four tiles
- **THEN** they are drawn standing, facing the sea, and grains run off at their feet, and no step is drawn

#### Scenario: Into the wind
- **GIVEN** the same player
- **WHEN** they press against the wind
- **THEN** they are drawn walking against it, though they gain little ground

#### Scenario: A client sees the host carried
- **GIVEN** a host and a client in the hurricane, both standing
- **WHEN** the wind carries both
- **THEN** each peer draws both standing

#### Scenario: A long frame
- **GIVEN** the same two in the hurricane, both standing with their backs to us
- **WHEN** one of the computers stops, for a third of a second or for two seconds, and goes on
- **THEN** on both screens each is drawn farther down the wind, still with their back to us, and takes no step

#### Scenario: A friend who walks after a stop
- **GIVEN** a friend who walks with the wind
- **WHEN** the other computer stops for a second and goes on
- **THEN** they are drawn walking again on its screen within a tenth of a second

### Requirement: Giving is seen
While a player holds the use of something on somebody else, or holds on to hand it over, every peer SHALL draw them turned to who it is for with the thing held out in their hand: on their feet with the arm out to one who stands, on a knee beside one who lies, and in the water treading it with an arm out on it, whoever it is for: there the thing SHALL be held over the water line, never in it, and whoever faces us, of whom only the head shows, SHALL hold it out before the ring of foam, clear of their own face. Whoever has no energy left SHALL hold it out from where they crawl. Beside somebody who is closer than the arm is long it SHALL be held between the two, under the giver's own eyes, and beside a swimmer over the height of their eyes. Two who hold something out to each other side by side SHALL each hold it nearer to themselves, so that more than half of each thing is seen. Held out to somebody above in the picture it SHALL be beside the head of the giver, on the side of whoever it is for, with more than half of it in sight, on the ground and in the water. A swimmer who holds out the only inner tube they have, the one they swim in, SHALL no longer be drawn in it: not while it is held out, nor on its way, nor after. A swimmer who comes up, ducks, swims off or goes down holds nothing out. The arm SHALL go out and back on a beat that starts with it stretched out, and the thing SHALL be drawn over whoever takes it, from the start of the hold until it ends or is let go; what is handed over SHALL stay held out until the host has answered, so that it leaves the hand ("What is won flies to the hands") or, refused, is put away. What comes to somebody who holds something out, or what they drink from a friend's hand meanwhile, SHALL NOT hide it, and SHALL NOT turn them away from the one it is for, whoever it comes from. The giver's own peer SHALL draw it at once and tell the host in one short message; the host SHALL check that the thing and the person are there and within reach and tell the others, and it SHALL be over by itself when no hold can still last. The host tells of no two offers of one player in less than 0.15 s: one that comes sooner SHALL wait, and be told then if it has not been let go. Whoever walks off holds nothing out. What is handed to an animal goes at a press, and to a companion at the end of a short hold: once it is given every peer SHALL draw it held out to them for about half a second, on a knee beside an animal. So it is with the thing that a companion's favour takes, wherever in the bag it was. What an animal takes in its mouth to eat aside SHALL be drawn going to its mouth, and not in the hand. It SHALL be seen on every island of the run. It gives nothing and changes no time. With exactly 1 player there is no other player to give to, and what they hand to a companion or an animal is seen the same way, offline.

#### Scenario: Water for a friend
- **GIVEN** a host and a client standing together, the client bleeding and the host not
- **WHEN** the host holds the use of an aloe leaf beside them
- **THEN** both peers draw the host turned to the client with the arm out, the leaf in hand, until the wound is closed or the leaf is let go

#### Scenario: A friend on the ground
- **GIVEN** a host and a client, the client's player down with their head towards the host
- **WHEN** the host holds the use of a home-made serum on them
- **THEN** both peers draw the host on a knee, turned to them, with the bottle in sight over them, until they get up

#### Scenario: Let go
- **GIVEN** the same hold, half way
- **WHEN** the host lets go
- **THEN** both peers draw the host standing again, with empty hands

#### Scenario: Solo, food for a companion and for a dog
- **GIVEN** one offline player with a hungry companion and a stray dog beside them
- **WHEN** they hand food to one and then to the other
- **THEN** each time the player is drawn turned to them with the food held out for about half a second, on a knee for the dog

#### Scenario: Solo, bait for a shark
- **GIVEN** one offline player who swims with the sleeping bait in hand and a shark that comes near
- **WHEN** the shark takes it
- **THEN** the player is drawn turned to it, an arm out on the water and the bait held over the water line, the ring of foam whole

#### Scenario: Solo, a shark below
- **GIVEN** the same player, and the shark comes from the lower side of the picture
- **WHEN** it takes the bait
- **THEN** the player is drawn facing us with the bait held out before the ring of foam, their eyes and their mouth in sight

#### Scenario: A friend who is down in the sea
- **GIVEN** a host and a client in deep water, the client's player down
- **WHEN** the host holds the use of a home-made serum on them
- **THEN** both peers draw the host treading water, turned to them, with the bottle held out over the water until they come up

#### Scenario: Refused
- **GIVEN** a client who hands the host a coconut, and a host who has just filled their bag
- **WHEN** the host refuses it
- **THEN** on every peer the coconut is held out until the answer and then put away, and flies nowhere

#### Scenario: On the next island
- **GIVEN** a host and a client who have landed on an island
- **WHEN** one of them gives the other something
- **THEN** it is seen on both peers as before

#### Scenario: Solo, what a favour asks for
- **GIVEN** one offline player whose companion Yunior asks for a solar charger, the charger in the bag and a machete in hand
- **WHEN** they give it to him
- **THEN** the player is drawn turned to him with the charger held out, and not the machete

#### Scenario: Solo, meat for a wild dog
- **GIVEN** one offline player with raw fish in hand beside one of the resort's wild dogs
- **WHEN** they give it the fish
- **THEN** the fish is drawn going to the dog's mouth, and the player's hands hold nothing out

#### Scenario: Let go and offered again
- **GIVEN** a client who holds something out to a friend, lets go and holds it out again within a tenth of a second
- **WHEN** a fifth of a second has gone by
- **THEN** every other peer draws the client with it held out

#### Scenario: Solo, to somebody above
- **GIVEN** one offline player with a hungry companion right above them in the picture
- **WHEN** they hand the companion a coconut
- **THEN** the player is drawn from behind with the coconut beside their head, more than half of it in sight

#### Scenario: Solo, with no energy left
- **GIVEN** one offline player with no energy, who crawls, and a stray dog beside them
- **WHEN** they give the dog something to eat
- **THEN** it is seen held out to the dog for the same half second, as low as from a crouch

#### Scenario: A drink while giving
- **GIVEN** a host with a full bag who holds a coconut out to a client, and the client hands them a cup
- **WHEN** the host drinks it
- **THEN** on both peers the coconut stays in sight in the host's hand, and the host turned to the client

#### Scenario: Three in a row
- **GIVEN** a host between two clients, holding a coconut out to the one on the right
- **WHEN** the one on the left hands or throws them a fish
- **THEN** on every peer the host stays turned to the right with the coconut held out, and the fish comes into their hand on the left

#### Scenario: The tube they swim in
- **GIVEN** a client who swims in the one inner tube they have, and a host who swims beside them
- **WHEN** the client holds the tube out and hands it over
- **THEN** on every peer it is in the client's hand, then on its way, and in no frame round the client too

#### Scenario: One of two tubes
- **GIVEN** a client who swims with two inner tubes in the hand
- **WHEN** they give or throw one to the host
- **THEN** on every peer the other stays round them in every frame

### Requirement: What is put in goes out of the hands
What a player puts somewhere SHALL be drawn going out of their hands to the place where it will lie, on every peer: materials into a build site or a raft job, food onto a fire's sticks, the pot onto a fire and what goes into the pot, food onto the drying rack, a stack into the raft's locker, wood into a fire or into the raft's stove, bait into a nasa. Each kind SHALL be drawn once however many go in, one after another a tenth of a second apart, in whole pixels and at its own size, and the body of whoever puts it in SHALL bend, turned to the thing it goes into. Whoever walks on meanwhile SHALL neither turn nor bend, and it leaves their hand on the side they go; one who crouches is bent already and only turns. The place SHALL show the thing only once it has landed, and only what is really in it, and what is seen to answer to it waits for it too, while its sound comes with the press: a low fire leaps, flames come round the pot on a stove and a nasa shows its bait when the thing is there, not while it is on its way; on a build site or a raft job it lands with a small puff of the ground's dust. From a player who faces away from us it SHALL come out from behind their figure; where what it goes into is drawn over them, as a fire they stand on is, it goes over them too, also when they step onto it or off it meanwhile; and where the place is no higher than their head, so that their back would hide the whole way, it SHALL go up over the head and down into its place. It SHALL never pass behind what it goes into. A heavy find goes in from where it lies, at the same moment as the first thing from the bag. The rack SHALL show one catch hanging for each thing on it, up to four, the same picture whatever it is. The rules have the thing at once, as before, and nothing waits for the picture: what is taken back before it lands is not drawn there. A peer that was not there when it was put in sees it lying there with no flight. All of it is the same with exactly 1 player, offline.

#### Scenario: Solo, the first materials
- **GIVEN** a 1-player run, offline, at the marked raft site with two tubes, four boards and three ropes in the bag
- **WHEN** the player presses on it
- **THEN** the site has them at once and is drawn empty; a tube, a board and a coil fly from the hands one after another, and the tubes, the boards and the ropes are drawn in their places as each lands, with a puff

#### Scenario: Solo, a fish on the fire
- **GIVEN** a solo player beside a lit fire with a raw fish in hand
- **WHEN** they put it on
- **THEN** they bend, the fish flies from their hands to the bar, and the sticks are drawn with it once it lands

#### Scenario: Solo, wood for a low fire
- **GIVEN** a solo player beside a camp fire that burns low, a pot on it
- **WHEN** they feed it
- **THEN** it burns low until the wood is in it, and then leaps with its sparks

#### Scenario: Solo, a stove with its pot on
- **GIVEN** a solo player at the raft's cold stove, the pot standing on it
- **WHEN** they light it
- **THEN** the tin catches and the flames come round the pot together, when the wood is in

#### Scenario: Solo, cooking from below
- **GIVEN** a solo player who stands below a fire, their back to us
- **WHEN** they put a fish on its sticks or in its pot
- **THEN** it comes out from behind them and goes up before the flame, never behind it

#### Scenario: Solo, bait for a nasa
- **GIVEN** a solo player beside a robbed nasa with a fish in hand
- **WHEN** they bait it
- **THEN** it is drawn torn until the fish has come down in it, and there is never a second fish

#### Scenario: Taken back at once
- **GIVEN** a solo player whose fish is still on its way to the sticks
- **WHEN** they take it off again
- **THEN** nothing is drawn on the sticks

#### Scenario: A client sees the host give
- **GIVEN** a host and a client by the raft's site
- **WHEN** the host puts a board in
- **THEN** on the client the board leaves the host's hands, and lies in the site only once it has landed

#### Scenario: A late joiner
- **WHEN** a client joins after materials went into the site
- **THEN** they lie in it with no flight and no puff

#### Scenario: Solo, cooking on the fire they stand on
- **GIVEN** a solo player whose feet are on a lit fire
- **WHEN** they put a fish on its sticks or in its pot
- **THEN** the fish is before their body all the way, and hangs there before it

#### Scenario: Solo, into the raft's box from below
- **GIVEN** a solo player who stands right below the raft's locker, their back to us
- **WHEN** they stow a coconut
- **THEN** it goes up over their head and down into the mouth of the box, and the lid shows it once it is in

### Requirement: What a crab says stands over its name
What a dead friend says as a crab SHALL stand over the name the crab wears, with a load on its back or without, so that both can be read and it is seen whose words they are. With exactly 1 player there is no such crab, and what signs and the coast guard say stays where it was.

#### Scenario: Two friends dead, and one tells a joke
- **GIVEN** three players, two of them dead and walking as crabs side by side
- **WHEN** one of the crabs tells a joke
- **THEN** its words are over its own name, and the living read both

### Requirement: The cross of a companion's care stays at the shoulder
The green cross that goes up beside a player a companion looks after SHALL start at the shoulder of the player's figure and rise a pixel with each of its pictures. In every frame it SHALL stand where that puts it, beside the figure as it is drawn on that screen, and never at the feet in between.

#### Scenario: Solo, Dayana looks after them
- **GIVEN** one offline player with 60 health and Dayana beside them
- **WHEN** the cross goes up
- **THEN** in each frame it is at the shoulder or higher, and no frame shows it lower than the one before

#### Scenario: On a bad line
- **GIVEN** a client that draws a friend a few pixels from where the host has them
- **WHEN** a companion looks after that friend
- **THEN** the cross goes up beside the figure the client sees

### Requirement: Whoever is in a guard's boat sits in it
Whoever is in the squad's dinghy or on the launch's deck, a captive or a swimmer hauled aboard, SHALL be drawn on every peer as a figure in the boat's own drawing, in their own look and clothing colours: over the hull and behind its near side, moving with it to the pixel, seated. A swimmer the launch pulls out of the sea SHALL be seen lifted over its side from where they swam, in at least three pictures, and then sit. On every peer that has them seated, whoever is freed from the beached dinghy SHALL get out over a side of its hull in the steps the squad gets in by, a dry side when there is one and one where nobody stands (whoever sits in the boat stands on neither), whoever is down lifted over it as they sat, their eyes shut, and be drawn standing beside it for as long as their place is in it; when they walk they go round the hull to their own place, never through it, and from one frame to the next they never jump, also when they run off in the instant they are freed. Caught again beside it, they get in from where they stand. Whoever is in a boat keeps their place in it for as long as they are there, whoever else gets out. If the boat goes meanwhile they are at their own place. The boat never opens round them, as it does for whoever is hidden behind it; once they are clear of it, or it is gone, pictures open round them again as round anybody. It is drawing only.

#### Scenario: Solo, in the dinghy
- **GIVEN** exactly one offline player seated in the beached dinghy
- **WHEN** the frame is drawn
- **THEN** the hull has no hole, the player sits over it and behind its near side, and their own body is not drawn a second time

#### Scenario: Solo, hurried off beside the hull
- **GIVEN** exactly one offline player on the rope beside the beached dinghy, not in it yet
- **WHEN** the scene is hurried to its end and the party lands on the next island
- **THEN** they are seen through a house they walk behind there

#### Scenario: Solo, hauled aboard
- **GIVEN** exactly one offline player whom the launch hauls out of the water
- **WHEN** it has them
- **THEN** they are lifted from the water over its side, sit on its deck, and do not walk on the spot while it sails

#### Scenario: A client sees the same
- **GIVEN** a host and a client, the client's player hauled aboard
- **WHEN** both draw the boat
- **THEN** both show the client's figure on the deck in the client's colours

#### Scenario: Solo, freed in the dinghy
- **GIVEN** exactly one offline player seated in the beached dinghy, with dry sand on one side of it
- **WHEN** they are freed, stand still, and then walk off past the other side
- **THEN** they climb out over the dry side in several pictures, stand beside the hull with their own figure whole, go round it as they walk, and at no moment has the hull a hole

#### Scenario: Solo, off at once
- **GIVEN** exactly one offline player seated in the beached dinghy
- **WHEN** they are freed and run off from that very instant, to whichever side
- **THEN** they climb out over the side they began to, go round the hull when it lies between, are with their own place in a second or so, and from one frame to the next never jump

#### Scenario: Solo, caught again beside it
- **GIVEN** exactly one offline player who was freed from the beached dinghy and stands beside it
- **WHEN** they are caught there again
- **THEN** they climb back in from where they stand, on their feet or down, and sit in it once

#### Scenario: Two captives in one boat
- **GIVEN** a host and a client, both seated in the dinghy, or both on the launch's deck
- **WHEN** one of them is freed, and caught again
- **THEN** on both screens the other stays where they sit all the while, and nobody sits on anybody

#### Scenario: Freed by a friend
- **GIVEN** a host and a client, either of them seated in the dinghy
- **WHEN** they are freed
- **THEN** both screens show them climb out over the same side

### Requirement: The launch comes from the open sea
When a patrol boat begins its lap, ends it, or is sent home, every peer that watches SHALL draw it sail in from the open sea or out to it, over one to two seconds, in whole pixels and even steps, with its lamp and its light on the water. The boat's rule does not change: it is at its place when its lap begins, its light catches nobody on its way, and it is out of play from the instant it leaves. A launch that a raft's start calls from out of sight is at its place by its rule at once, and SHALL be drawn sailing in to it all the same, its dinghy coming with it at its side and showing no sooner than it. A peer that first sees a boat already there draws it there. Its dinghy SHALL be let down at a side of its hull, be taken up there again, and be at the landing when it always was. On neither way does it go through the launch: with the hull between them and the beach they row round an end of it, by the shortest way over water, whatever the tide is as one looks, out the way they came in, and a peer that first sees the dinghy half way sees it on that same way.

#### Scenario: Solo, it comes and goes
- **GIVEN** exactly one offline player on the beach, looking at the sea where the launch's lap begins
- **WHEN** the lap begins, and when it ends
- **THEN** the launch is seen to sail in and to sail out, and from one frame to the next it is never simply there or gone

#### Scenario: Solo, called by a raft
- **GIVEN** exactly one offline player on the beach by day, the launch away
- **WHEN** it sees them start the raft, and docks
- **THEN** it is seen to sail in from the open sea with its dinghy beside it, and the squad lands when it always did

#### Scenario: Solo, a squall
- **GIVEN** exactly one offline player who watches the launch as a squall breaks
- **WHEN** its captain calls everybody back and it goes home
- **THEN** it sails out to the open sea with its light, and its rule is out of sight from the instant it was before

#### Scenario: Solo, the dinghy goes down
- **GIVEN** exactly one offline player whose fire brings a squad
- **WHEN** the launch lowers its dinghy
- **THEN** it shows beside the hull, whole and dry, and rows from there

#### Scenario: Solo, a beach north of the launch
- **GIVEN** exactly one offline player on a beach whose launch lies off it to the south
- **WHEN** its dinghy brings the squad in and takes it back, with the player in it or not
- **THEN** it rows round an end of the launch both times, and nobody in it is ever hidden by the hull or drawn on its deck before they climb aboard

#### Scenario: A guest looks up half way
- **GIVEN** a host and a client who first sees the dinghy in the middle of its way
- **WHEN** both draw it
- **THEN** it is at the same place on both, its bow to the same side

### Requirement: Soldiers stand in the water they are in
Every peer SHALL draw a shore soldier, the squad's crew at its boat, and a captive led on their feet, sunk to the depth of the water where they stand, by the same rule as a player: wading in the shallows, swimming where it is deep, a ring on the water round them and no shadow on it. It is drawing only.

#### Scenario: Solo, the bar under water
- **GIVEN** exactly one offline player on a sandbar that a spring tide has covered, with a squad ashore
- **WHEN** a soldier crosses the shallows
- **THEN** its legs are under the water, a ring goes with it and it throws no shadow; on dry sand it stands on its shadow as before

#### Scenario: Solo, led through the high water
- **GIVEN** exactly one offline player, caught while the tide covers the sand
- **WHEN** the soldier leads them to the dinghy
- **THEN** they go through the water as deep as the soldier does, and never on top of it

### Requirement: The hurricane is seen to take what it takes
As the hurricane comes in, each thing it takes SHALL be seen going on every screen that has it in view, for between one and two seconds: an untied raft rises, comes apart and goes in pieces over the ground into water near it, a way with the wind counting as some tiles nearer than one across or against it (with none within 8 tiles they are blown off with the wind and thin away), with planks and splinters flying and spray where a piece meets the sea; a rain catcher and a solar still tumble the same way, turned by quarters; a boat lost to it drifts out and thins away. Pieces SHALL move in whole pixels, at most 12 steps a second. The site that takes the raft's place SHALL be drawn once the raft has gone. Drawing only: what is taken is taken, and the site can be used, at the same moment as ever. Off the screen nothing is drawn, and a peer whose screen comes to the island later sees it as it is. The same with exactly 1 player, offline.

#### Scenario: Solo, the raft that was not tied
- **GIVEN** one offline player beside an untied raft on the storm key
- **WHEN** the hurricane comes in
- **THEN** the raft lifts, breaks and goes into the sea in pieces, and the empty site is seen after it

#### Scenario: The family's boat
- **GIVEN** a host and a client who have the family's untied boat in view
- **WHEN** the hurricane comes in
- **THEN** both see it drift out to sea and thin away within two seconds, and neither can use it from the first of them

#### Scenario: Solo in the house, the raft out of view
- **GIVEN** one offline player whose view does not reach the raft
- **WHEN** the hurricane takes it
- **THEN** nothing is drawn for it, and when they come back the empty site is there

### Requirement: A tied raft looks tied
A raft tied down against the hurricane SHALL be drawn with ropes from its corners to pegs on the land round it, under whoever walks there, for as long as it is tied, on every peer, a joiner's and a kept run's too. No peg SHALL stand in the sea. The same with exactly 1 player, offline.

#### Scenario: Solo ties the raft
- **GIVEN** one offline player who has just finished tying the raft down
- **WHEN** they look back at it
- **THEN** ropes hold it to pegs in the sand, and they are there until it sails

### Requirement: The boat's tarp goes on in a puff
When a carrier that lies in view changes its picture because the work on it is done (the family's boat tied down under its tarp), a puff of dust, the one of any finished work, SHALL open on it on every peer. One that is so already when the island is first drawn SHALL open none.

#### Scenario: Solo ties the family's boat
- **GIVEN** one offline player at the end of the hold on the family's boat
- **WHEN** the tarp and the ropes are on it
- **THEN** the puff opens on the boat in the same frame

### Requirement: What is over a figure goes where the figure is
What is written or marked over a player (the name tag, a speech bubble and its tail, the change floats, the marks over the head, the dots of one who sees what is not there, the chevron over one who is down, a prompt over them) SHALL stand over the figure as it is drawn, not over its place in the rules, wherever the two part: dragged, on the way over the side and back, held on to a hull, led on a rope, in a guard's boat or beside it, or swimming beside a hull whose picture is wider than its deck. What is written or marked over a creature (the scrap and the marks of a note, the window of a call) SHALL go with its figure by the same rule: over a soldier at the side of his boat, not over the middle of its hull. The rock of the sea is left out, so no words go up and down with it. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, beside the raft
- **GIVEN** one offline player in the water against the raft's side, drawn 12 px or more off their place
- **WHEN** they say something
- **THEN** the bubble's tail points at their head and not at the planks

#### Scenario: Solo, a soldier waits at the dinghy
- **GIVEN** exactly one offline player in hiding who watches a soldier stand at the side of the beached dinghy
- **WHEN** they take notes of him, and when he calls out
- **THEN** the scrap, the mark of his note and the tail of his window are over him, and nothing hangs over whoever sits in the boat

### Requirement: A light on the sea goes with what it is on
By night the pool of clear water round a rock, a piece of driftwood or flotsam SHALL be where that thing is drawn: one that has struck a hull and is pushed aside takes its pool along, driftwood that came apart has none once its halves are under, and a shove of the sea slides the pools with all the rest. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, a rock at night
- **GIVEN** one offline player on a night crossing whose raft a rock strikes
- **WHEN** it is thrown aside and goes on astern
- **THEN** the pool of clear water is round it all the way, and none runs beside it over empty water

#### Scenario: Solo, driftwood at night
- **GIVEN** one offline player on a night crossing whose raft a piece of driftwood strikes
- **WHEN** its halves have gone under
- **THEN** no pool of clear water is left over the empty sea

### Requirement: The sea takes what it reaches
What lies on the ground that a rising sea takes for good (the hurricane's surge, the king tide, the high tide that takes a pool's catch back) SHALL be drawn where it lies, whole, for as long as any of the ground under it that the sea takes is drawn dry, and SHALL go under as the drawn edge of the water gets to it, wherever in its cell it lies, by the water or by the land; ground beside it that stays dry SHALL NOT hold it back. It goes in three steps of 0.15 s, lower at each, with what is under the water line cut off, its foot on that line, in whole pixels, with no shadow and no sparkle. It SHALL NOT be gone in one frame, neither from dry sand nor from the open sea. A pool is water already: its catch goes down as the tide turns. What is on its way there from a hand, or still waits for the swing that throws it, comes down first and goes under after.
A lamp or a torch that burns there SHALL go out with its first step down: its flame is gone in that frame, and its pool and the clear place it opens in the night close in steps as those of any light that goes out. None of them SHALL be drawn on the open sea, nor come on again when the host takes the thing. Every rule reads the light as before, until the host takes it.
Each peer SHALL draw this by its own edge, with nothing sent, for the things that the rules' turn found there: those that do not float. One who comes in as a ring goes under SHALL see go what that ring takes, and what lies on the rings before it stay. A thing SHALL be offered to a player until it has gone under on their own screen, and not after; whoever picks it up before has it. A guest's press is the host's to judge, by what lies there and not by its own drawing: a guest can still take a thing that has gone under on their screen until the host takes it, and only their prompt stops. What goes under and is not taken after all SHALL be seen again, whole. The everyday tide, which takes nothing from its band, and the final bar's flood leave things lying as before. The same with exactly 1 player, offline.

#### Scenario: Solo, a rope on the second ring
- **GIVEN** one offline player on the storm key in the hurricane, with a rope and a tied bundle lying on the second ring
- **WHEN** the surge takes that ring
- **THEN** the rope lies there whole, and can be picked up, until the edge of the sea is over it; then it goes down in three steps and is gone, and the bundle stays

#### Scenario: Solo, a lamp on the second ring at night
- **GIVEN** one offline player on the storm key in the hurricane at night, with a lit chismosa set down on the second ring
- **WHEN** the surge takes that ring
- **THEN** it burns until the edge of the sea is over it, its flame is out with its first step down, its light closes round it, and the open sea is dark there from then on

#### Scenario: Solo, the king tide's edge comes first
- **GIVEN** one offline player on a king-tide run's sandbar, with a rope by the water and a cloth well up the sand
- **WHEN** the edge of the king tide comes in over them, in the seconds before 15:00 and after it
- **THEN** the rope goes under first and the cloth when the edge gets to it, and neither is seen lying whole on the sea

#### Scenario: Solo, a lamp by the water's side of its cell
- **GIVEN** one offline player on the storm key in the hurricane at night, who sets a chismosa down with their feet almost in the water, on the second ring, and another two steps farther in
- **WHEN** the surge takes that ring
- **THEN** the first goes under as soon as no dry ground is drawn under it, though most of its cell is still dry, and the second burns on until the edge has got to it too

#### Scenario: Solo, a rope beside the ground that stays
- **GIVEN** one offline player on the storm key in the hurricane, with a rope set down on the landward side of the last cells that the second ring takes
- **WHEN** the surge takes that ring, and the computer stops for a second while the edge runs in
- **THEN** the rope begins to go under as the edge gets to where it lies, though the sand behind it stays dry, and is not gone whole from the sand when the host takes it

#### Scenario: Solo, a rope let go of as the sea comes
- **GIVEN** one offline player in the king tide, with the edge of the sea just over the sand before them
- **WHEN** they let a rope go there
- **THEN** it is seen whole on its way down, lies there, and goes under then

#### Scenario: Solo, a tide that does not come
- **GIVEN** the same player, with a rope that has gone under before the turn
- **WHEN** the turn does not come after all
- **THEN** the rope is seen again where it lay, whole

#### Scenario: Two screens
- **GIVEN** a host and a guest on the storm key, whose edges are not at the same place in the same frame
- **WHEN** the surge takes a ring with a rope and a cloth on it, and the guest's player picks up the cloth before the water gets there
- **THEN** each screen shows the rope going under, and a lamp beside it going out, as its own edge gets to them, the cloth is the guest's, and the rope is gone on both when the host takes it

### Requirement: One rope, to the soldier who leads
Whoever is led on a rope ("Captives are led on their feet") SHALL be drawn with one rope at most, and it goes to the soldier who has them: another of the squad who comes past, however near, gets none, and a soldier who leads somebody never holds the rope of another captive too. So it is from the catch to the dinghy, also while the squad goes back to its boat. A guest is not told who leads. It draws the rope to the one it saw lead them, else to the one who is as far from them as whoever is led follows, and never to two; when he walks off and another fits better, the rope is the other's. It is the same with exactly one player and with frames of any length.

#### Scenario: Solo, another one comes past
- **GIVEN** exactly one offline player just caught, and a second soldier who had run up to them too
- **WHEN** the squad goes back to its boat and the second one, who drags nobody, walks past them
- **THEN** there is one rope all the way, from their hands to the soldier who caught them

#### Scenario: A guest who saw nothing of the catch
- **GIVEN** a host and a client who first sees the squad on its way back, a soldier who leads nobody beside the captive
- **WHEN** he goes on ahead
- **THEN** the client has drawn one rope at every moment, and in the end it goes to the soldier who leads on the host's screen

#### Scenario: Two in one file
- **GIVEN** a host and a client who are both caught, a few pixels from each other, by two soldiers of one squad
- **WHEN** they are led to the dinghy in one file, and the squad is called back on the way
- **THEN** on both screens each captive has one rope at every step, each soldier holds one, and on the host's it goes to the soldier who leads them

### Requirement: Nobody sits in a guard's boat in the colours of a blow
Whoever gets into a guard's boat, or is hauled aboard, in the moment after a blow SHALL be drawn whole in it from the first picture ("Whoever is in a guard's boat sits in it"): the white, the blink and, with "Reducir destellos", the red of the blow stay with their own figure, which rests meanwhile, and end there. It is drawing only.

#### Scenario: Solo, bitten just before
- **GIVEN** exactly one offline player in the water whom a shark has bitten a quarter of a second ago
- **WHEN** the launch hauls them aboard
- **THEN** their figure is seen on the deck in every picture, in its own colours, with "Reducir destellos" on or off

### Requirement: You are seen through a friend's words
A speech bubble of another player that lies over the drawn body of the player whose screen it is SHALL be drawn as see-through as one over what hunts, going there and back in the same steps, and stay readable. In the dark it therefore stays as strong as the night is, so that no window of daylight opens round the words, and the figure shows only faintly. The player's own bubble, and what the people of the island say, do not change by it, nor does any bubble's place. With exactly 1 player, offline, no other player speaks and no bubble thins out by this.

#### Scenario: A friend is hungry while you work
- **GIVEN** two players by day, one three tiles below the other, who builds the raft
- **WHEN** the one below says a line of three rows and it lies over the builder
- **THEN** on the builder's screen the figure is seen through the plate within 0.15 s and the words are read; on the speaker's own screen the plate is whole

#### Scenario: Solo, one's own words
- **GIVEN** a solo player, offline
- **WHEN** they say something and the bubble hangs over or under them
- **THEN** its plate is whole
