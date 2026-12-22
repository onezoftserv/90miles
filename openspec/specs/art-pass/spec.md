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
`game/assets/CREDITS.md` and the game's credits data SHALL list every pack whose files are tracked, with pack, author, licence, source and whether the files were modified. Each CC-BY pack SHALL carry its required wording: "DawnLike" by DragonDePlatino with the palette by DawnBringer; "Tiny, Tiny Heroes - Animals" by Kacper Woźniak (thkaspar); "Kyrise's Free 16x16 RPG Icon Pack" © 2018 by Kyrise.

#### Scenario: Every CC-BY pack credited
- **GIVEN** tracked files from DawnLike, Tiny, Tiny Heroes - Animals and Kyrise's icons
- **WHEN** the credits check compares the `License.txt` files with the credits data and `CREDITS.md`
- **THEN** each of the three has an entry in both with its author, "CC BY 4.0" and its source page, and the check passes

#### Scenario: A CC-BY pack without its credit
- **GIVEN** a tracked folder whose `License.txt` says CC BY and no credits entry for that pack
- **WHEN** the credits check runs
- **THEN** it fails and names the pack

### Requirement: Credits screen
The title screen SHALL offer *Créditos*, a screen that shows every credits entry in Spanish, the CC-BY entries first, then the CC0 packs and the OFL fonts. Each CC-BY entry gives its author, "CC BY 4.0" and its source page, under a heading that gives the licence's address once (`https://creativecommons.org/licenses/by/4.0/`). The text is Press Start 2P at 8 px, readable at 640×360. The list scrolls when longer than the screen, with a cue while more of it lies below, and the screen returns to the title on back or Esc. It needs no network: a solo player, offline, reaches it from the title.

#### Scenario: A solo player reads the credits
- **GIVEN** the title screen, offline, with no session
- **WHEN** the player presses *Créditos*
- **THEN** the screen lists DawnLike (DragonDePlatino, paleta de DawnBringer), Tiny, Tiny Heroes - Animals (Kacper Woźniak) and Kyrise's icons, each with "CC BY 4.0" and its source page, under a heading with the licence's address, above the CC0 packs; no network port is opened, and Esc returns to the title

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
Every character, creature, item and structure frame SHALL have a closed 1 px outline: each opaque pixel that touches a transparent pixel on one of its four sides is one of the palette's outline colours. A piece gets it from the pipeline's rim step, not by hand: the step recolours the piece's own edge pixels to outline colours, and grows a 1 px ring only round a piece with no edge ring of its own. Terrain tiles, water, foam, shadows and decals have no outline.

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
- **GIVEN** a grid holding one cell of each of the 15 terrain kinds
- **WHEN** its tile layers and its sea mask are built
- **THEN** each of the 12 land cells gets a tile from the terrain art data, each of the 3 water cells its own step of the depth mask, and none is drawn in a fallback colour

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
Water cells SHALL show one moving sea under the land layers: a seamless water texture drifting at a steady speed, with shallows drawn a palette step lighter than deep water and brackish water in a step of its own, every colour on the master palette. A weather's presentation data may raise that speed; the change eases in and out, so the water never jumps. The steps SHALL meet in a curved line that does not follow the cell squares, and each water cell's centre is drawn in its own step while the line is at rest. The sea's motion comes from its own clock, which keeps running under a solo pause, and never from simulation state; only the current weather's pace sets how fast that clock runs.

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
Tide pools SHALL be drawn as rock-pool tiles on their cells, which the sand layer and the shoreline count as land, so a pool gets no foam ring; and the ground at the foot of each palm, the workbench and a layout's shaded cells (under the sandbar's lean-to, round the coast cay's watch post) SHALL get a soft shade decal, so tall things sit on the ground. The raft site's shade comes with its stage ("Raft site and raft"), never from a decal on bare sand. Decals never block or change movement. A solo player sees the same pools and shade.

#### Scenario: Pools and shade on the sandbar
- **GIVEN** the sandbar's three tide pools and six palms
- **WHEN** the island is drawn
- **THEN** each pool cell shows a rock-pool tile and each palm base has a shade decal under it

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
A player SHALL face down, up or sideways (the side frames mirrored for left), chosen on each peer, the host included, from the change of the drawn position over a short window: the larger of the horizontal and vertical motion wins, a tie faces sideways, and a body slower than a small dead zone keeps its last facing. Facing is never sent over the network. A solo player faces where they move.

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

### Requirement: Player poses
A player SHALL be drawn in the pose for the state every peer already receives: idle, walk (6 frames), run (the walk frames faster), crouch (also used while crawling), swim and float, dive, downed, dragged (the downed frames, facing the drag) and dead. Every peer picks the same pose from the host's movement, stealth and downed states, and the owning client from its predicted state. A solo player sees their own poses.

#### Scenario: Poses follow the replicated state
- **GIVEN** a host and one client, the client's player swimming
- **WHEN** the client's player dives, surfaces, crouches on the beach and is then downed
- **THEN** both peers draw it in the dive, swim, crouch and downed poses in that order

#### Scenario: Dead is not downed
- **GIVEN** a solo player whose last stand ends in death
- **WHEN** their body is drawn
- **THEN** it shows the dead pose, which has no breathing frame, not the downed pose

### Requirement: Crouch pose
While crouching, a player SHALL be drawn in the crouch pose at full width with the feet where they were, and the hidden mark sits just above the crouch pose's head anchor, or above the name tag while it shows ("Head anchor"). Teammates see the same pose. A solo player sees their own crouch pose.

#### Scenario: A solo player crouches in brush
- **GIVEN** a solo player standing in brush
- **WHEN** they crouch until hidden
- **THEN** the crouch frames are drawn at their full 32×32 size with the feet line unchanged, and the hidden mark sits just above the crouch head anchor

### Requirement: Swimmers at the water line
A swimming or floating player SHALL be drawn sunk so the water line lies on the feet line, with the rows above it at full opacity and the rows below it not drawn, an animated ripple ring (a dashed light oval wider than the shoulders) round the body at the line, and no drop shadow; the two swim frames differ above the line by a small bob; a diving player SHALL show only a small ripple ring where they are. A solo swimmer looks the same, and teammates see the same ring.

#### Scenario: Swim and dive
- **GIVEN** a solo player swimming in deep water
- **WHEN** they swim, then dive
- **THEN** while swimming only their upper body is drawn, the ripple ring marks the line and no shadow is drawn; while diving only the dive ripple ring is drawn

#### Scenario: The line is a cut, not a painted row
- **GIVEN** a solo player built for one offline player, swimming
- **WHEN** their frame is drawn through the player material
- **THEN** no texel on the water line is turned to the foam colour, every row below the line is clear, and the ring is its own sprite drawn under the body sprite

#### Scenario: A swimmer bobs
- **GIVEN** the composed look of slot 0
- **WHEN** its two swim frames of a facing are compared above the water line
- **THEN** they differ, and the swim head anchor is the same as before

### Requirement: Layered player look
The player SHALL be drawn from layers on one frame grid, back to front: body (its skin-tone row), outfit, hair and one signature item, all from a `PlayerLookData` resource of part ids, so a new hair, outfit or item is data and never a script edit. A part SHALL have a frame for every pose it shows in, or it is not offered. This pass ships four looks, one per look slot, picked by the slot alone on every peer; a solo player draws slot 0's look.

#### Scenario: A look built from parts
- **GIVEN** a solo offline game whose look is skin row 2, hair 0, the default outfit and no item
- **WHEN** the player walks, crouches, swims and is downed
- **THEN** every drawn frame stacks those layers with matching poses, and changing the look's hair id in data changes only the hair layer

#### Scenario: Four slots, four looks
- **GIVEN** a host and three clients in look slots 0 to 3
- **WHEN** each peer draws the four players
- **THEN** slots 0 and 2 show the man's body and slots 1 and 3 the woman's, the four hairs differ, every peer draws a given slot with the same parts, and no look data beyond the slot is sent

### Requirement: Player look slots
When a player body spawns, the host SHALL give it the lowest look slot (0–3) that no other body holds and send it with the spawn, so every peer and every late joiner draws the same slot; if all four are held (a dropped body still waiting out its 90 s), it takes the lowest slot a dropped body holds. A rejoiner who reclaims their body keeps its slot; a removed player's slot becomes free. A rematch keeps each player's slot ("Look slots in a rematch"). A solo player is slot 0. The slot changes only drawing.

#### Scenario: Join, removal and a new joiner
- **GIVEN** a host in slot 0 and two clients who joined in that order and got slots 1 and 2
- **WHEN** the first client is removed and a third client joins
- **THEN** the third client gets the freed slot 1, and the second client keeps slot 2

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
A creature SHALL count as moving while its drawn position changed within the last 0.15 s, longer than the 0.1 s between the creature positions a client receives, so a moving creature plays one steady animation on the host and on clients alike. A solo player sees the same.

#### Scenario: A client's crab scuttles steadily
- **GIVEN** a client receiving a walking crab's position 10 times a second
- **WHEN** it draws 60 frames a second for 1 s
- **THEN** the crab plays `move` on every frame, and `idle` once 0.15 s pass with no new position

### Requirement: Facing variants for creatures
When a creature's frames have facing variants of an animation (`<name>_down`, `<name>_up`, `<name>_side`), the variant for its synced facing SHALL play, the larger of the horizontal and vertical facing winning; side variants are mirrored while it faces left. Frames without variants play as they are.

#### Scenario: A gull flying north
- **GIVEN** a test creature with the seagull's behaviour whose frames have `swoop_down`, `swoop_up` and `swoop_side`
- **WHEN** it swoops facing mostly up
- **THEN** it plays `swoop_up`, and so does the shipped seagull, whose flight frames have `swoop_*`, `flee_*` and `return_*` facings, while frames with only `idle_*` and `move_*` play `move_up`

### Requirement: The sandbar's creatures
The reef shark SHALL be drawn as a dorsal fin above the surface over a dark body cut at the water line, the crossing's passing shark too; the land crab as a side-on crab that scuttles and raises its claws when it steals or pinches; the seagull standing in its nest palm's crown while perched, and flying, with its shadow on the ground below it, while it swoops, flees or returns. The same holds with exactly 1 player.

#### Scenario: A solo player meets all three
- **GIVEN** a solo sandbar run with a swimmer near the shark, a crab at night and a gull by day
- **WHEN** the shark circles, the crab pinches and the gull swoops
- **THEN** the shark shows only its fin and a dark shape under the water, the crab raises its claws, and the gull flies with its shadow below it on the ground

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
A palm SHALL be drawn with its trunk base at its position and its crown rising over the rows above it, showing as many coconuts as it holds up to three, and with a gull nest in its crown when the island layout lists it as a nest palm. The coconuts shown on a peer follow the count that peer holds. A solo player sees each climb take a coconut off the palm.

#### Scenario: A solo climb
- **GIVEN** a solo player under a nest palm holding 2 coconuts
- **WHEN** they climb it once
- **THEN** the palm shows its nest and 1 coconut

### Requirement: Lean-to over the hut
The sandbar's hut SHALL be drawn as a palm-frond lean-to standing on the hut's back edge, its posts and roof rising over the row north of it, so everything on the hut's cells, its pick-ups and whoever stands there, draws in front of it and only what is north of the hut goes behind the roof. The lean-to reads as a frond shelter: a ragged eave whose frond tips hang below it, closed top corners with nothing showing through, and a contact shadow at each post's foot. The hut's shade is darkest at its north edge, under the roof, and fades south, and every shaded cell keeps its shade. Which layouts get a shelter, and which shelter, is art data: the sandbar and the hidden cay get the lean-to, and the coast cay's watch post gets a ruined garita ("A garita over the watch post"). A solo player in the hut stays visible.

#### Scenario: Standing in the hut
- **GIVEN** a solo player standing on the hut's back row beside its tarp and driftwood
- **WHEN** the hut is drawn
- **THEN** the player, the tarp and both driftwood are drawn in front of the lean-to, on the shade decal

#### Scenario: Behind the roof
- **GIVEN** a solo player one tile north of the hut
- **WHEN** the hut is drawn
- **THEN** the lean-to's roof is drawn over them

#### Scenario: The shade is darkest under the roof
- **GIVEN** the sandbar built for one offline player
- **WHEN** the shade decals of the hut's shaded cells are read
- **THEN** all 12 shaded cells have a shade decal, and on each the shade's alpha is highest on its north rows and falls toward the south

#### Scenario: A closed roof
- **GIVEN** the lean-to's frame
- **WHEN** its pixels are read
- **THEN** the frame keeps its 64×48 size and its anchor, no transparent pixel lies inside the roof's outline, and the eave's lowest row is not one straight run across the frame

### Requirement: Camp structures
The workbench, the fire, the rain catcher and the island signs SHALL each be drawn from their own sprites, their look following the state that peer holds: the fire a flickering flame while lit and embers once out; the rain catcher with water showing while it holds at least one cup. The lagoon's drink spots draw nothing of their own: the brackish water shows where to drink. A solo player sees the fire they built light up.

#### Scenario: A solo fire
- **GIVEN** a solo player who finishes building a fire
- **WHEN** it lights and later burns out
- **THEN** it shows the flickering flame and then the embers

### Requirement: Raft site and raft
The raft build site SHALL show its stage: a staked outline while empty, the deposited materials once any are in, and a half-built frame from half its work; once built, the raft replaces it. The raft SHALL be one 64×32 sprite set used on the beach, a beached raft included, and as the crossing deck: whole above 66 integrity, worn from 66, breaking from 33; at 0 the deck sinks at once and no raft is drawn. On the beach, the site's frames and the raft are drawn shifted toward the land beside the site by an art-data offset, so the hull rests on the sand, and the half-built frame and the raft have a wide soft shadow under the hull while the marked site and its materials have none; the structure itself, its interaction and the crossing deck do not move. With exactly 1 player the same stages show.

#### Scenario: A solo build
- **GIVEN** a solo player at the empty raft site
- **WHEN** they deposit every material, work half the build and then finish it
- **THEN** the site shows the outline, then the materials, then the half-built frame, and then the whole raft in its place

#### Scenario: Damage states
- **GIVEN** a raft on the crossing at integrity 100
- **WHEN** it drops to 60, to 30 and to 0
- **THEN** the deck shows worn, then breaking, and then no deck, because it sank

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
- **THEN** it stands on the crossing's deck rect exactly as before, with no beach offset

### Requirement: Crossing look
The crossing SHALL draw the same sea in its deep-water step, scrolling with the crossing's own scroll, under everything in the crossing; the raft deck by its integrity, above the sea and under every rider; and riders in the water cut at the water line. A swimmer north of a drawn deck's or board's top edge, within its span, SHALL be drawn under that deck, so only their head shows above the planks; a swimmer beside it or south of it is drawn over it. A client and a late joiner draw it from the crossing state they already receive. A solo crossing looks the same.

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

### Requirement: Draw order by foot position
Players, creatures, pick-ups, palms and structures SHALL be drawn in order of their foot position, lower on screen in front, without moving any node in the scene tree, while terrain, water, foam and decals stay beneath them. A palm crown or a lean-to roof therefore covers a player standing behind it and not one in front. A solo player is sorted the same.

#### Scenario: Behind and in front of a palm
- **GIVEN** a solo player one tile north of a palm
- **WHEN** they walk to one tile south of it
- **THEN** the crown is drawn over them at first and under them after, and no node changed its parent

### Requirement: Drop shadows
Every player, creature and pick-up on land or in the air SHALL have a soft dark ellipse at its feet, sized to it, drawn over the ground and under every actor; a flying creature's shadow lies on the ground below it, and swimmers, divers, the shark fin and a gull perched in a crown have none. A pick-up that another capability conceals (secret-cay) has no shadow while concealed. A solo player has a shadow.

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
No actor or structure animation SHALL have more than 6 unique frames per facing or play faster than 12 frames per second; a creature animation SHALL have at most 4 unique frames, and a character's frames at most 48 unique 32×32 frames in all. Longer holds repeat frames instead of drawing new ones. Terrain, sea and foam overlays, such as the 8-frame shoreline, are not actor animations and are exempt.

#### Scenario: Too many frames
- **GIVEN** a creature animation with 5 unique frames
- **WHEN** the frame-budget check runs
- **THEN** it fails and names the creature and the animation

### Requirement: Drawing never changes the simulation
Art SHALL only read state: no art node writes a synced or simulated value, art adds no replicated property (the player's synchronizer lists the same property paths with every art node present or freed), and a scripted host run on the sandbar gives the same positions, meters, inventories and creature states with the art present or stripped. A solo run is checked the same way.

#### Scenario: Same run with and without art
- **GIVEN** a solo sandbar run with fixed intents for 600 physics frames
- **WHEN** it runs once with every art node and once with them all removed
- **THEN** the players' positions, meters and inventories and every creature's position and state are equal at every frame, and the player's synchronizer lists the same property paths both times

### Requirement: Look slots in a rematch
In a co-op rematch (coop-networking "Rematch with the same party") the host SHALL give each player still connected the look slot their body had when the run ended, whatever order their join requests come in. A player new to the party takes the lowest slot that nobody holds or keeps for a connected player. A kept slot of a player who disconnects before the run starts becomes free. Solo has no rematch: a solo player is slot 0.

#### Scenario: The same looks again
- **GIVEN** a host in slot 0 and clients Papo in slot 2 and Dayana in slot 1, after a player who held slot 1 was removed and Dayana joined
- **WHEN** the host picks "Otra vez", Papo and Dayana answer in that order, and the host starts the run
- **THEN** Papo is drawn in slot 2 and Dayana in slot 1 on every peer

#### Scenario: A newcomer to the rematch
- **GIVEN** a rematch lobby where the host keeps slot 0 and Papo keeps slot 1
- **WHEN** a new client joins the lobby before Papo's join request arrives, and the host starts the run
- **THEN** the newcomer gets slot 2 and Papo keeps slot 1

### Requirement: Firelight at night
A lit fire SHALL cast a warm pool of hard concentric rings, drawn 1:1 with the screen, whose outer edge lies exactly at the fire's company radius from the survival tuning. Its strength follows the sky's darkness: none by day, full at night. It flickers with the flame's frames, never by chance, and holds steady while "Reducir destellos" is on. A fire that is out, and every other structure, casts none. The light only draws. A solo player by their fire sees the same pool.

#### Scenario: A solo player by the fire at night
- **GIVEN** one offline player on the sandbar beside a lit fire, at night in calm weather
- **WHEN** the fire is drawn
- **THEN** its look has a light that is on, whose texture is drawn 1:1, whose outer ring's radius is the company radius in pixels (80 px with today's tuning) and whose energy is above 0 and below 1

#### Scenario: No light by day, none once out
- **GIVEN** one offline player beside a lit fire
- **WHEN** it is day, and later the fire has burnt out at night
- **THEN** by day its light is off, and once it is out its light is off, while a lit rain catcher or workbench never has one

#### Scenario: The light follows the company radius
- **GIVEN** a survival tuning whose company radius is 6 tiles
- **WHEN** a lit fire is drawn at night
- **THEN** its light's outer ring is 96 px from its centre

#### Scenario: Steady with reduced flashes
- **GIVEN** a lit fire at night and "Reducir destellos" on
- **WHEN** its flame plays every frame of its animation
- **THEN** its light's energy is the same on every frame, while with the setting off it follows the flame's frame

### Requirement: Squall on screen
While a weather whose data names an overlay runs, every peer SHALL draw it over the world view, under the name tags and inside the sky's tint. The squall's overlay is rain: thin diagonal streaks in light palette colours covering at most a quarter of the view, light then heavy, with splash ticks placed by a hash, never by chance. A weather's pace data speeds the foam, easing in and out so it never jumps. All of it only draws. A solo player sees the same squall.

#### Scenario: A solo squall
- **GIVEN** one offline player on the sandbar in calm weather
- **WHEN** a squall starts, and 120 s later ends
- **THEN** while it runs a rain overlay is shown inside the tinted world, and the sea's and the foam's pace rise to the squall's; once it ends the overlay is gone and both paces ease back to calm's

#### Scenario: Rain stays thin
- **GIVEN** the rain overlay's frames
- **WHEN** their opaque pixels are counted
- **THEN** the light frame covers at most 12% of its pixels and the heavy one at most 25%, every pixel a master palette colour, fully opaque or fully transparent

#### Scenario: The foam speeds up without a jump
- **GIVEN** the island's foam clock in calm weather
- **WHEN** a squall starts and every frame is stepped at 60 frames per second
- **THEN** the foam's clock never advances more than the squall's pace times the frame time in one step, and at the end of the ease it advances at the squall's pace

#### Scenario: Rain on the crossing
- **GIVEN** one offline player on a raft crossing when a squall starts
- **WHEN** the crossing is drawn
- **THEN** the rain overlay covers the crossing's view inside the tint, and the crossing's sea runs at the squall's pace

### Requirement: Life on the open sea
The crossing SHALL draw crests on its sea in the deep water's own colours, never white, so none reads as a fin; a wake at the bow and stern of the shared vessel and of each intact board, none for a sunk deck or a swimmers' route; and each flotsam piece as its item riding a waterline, or as a plank, readable as loot. All of it follows the scroll and lateral position every peer receives, and nothing is synced. A solo crossing looks the same.

#### Scenario: A solo raft crossing has crests and a wake
- **GIVEN** one offline player on a raft crossing at integrity 100
- **WHEN** the crossing is drawn
- **THEN** crests are shown on the sea under the wake, every crest pixel a deep-ramp colour or the deep glint, none white, and a wake is shown at the raft's north and south edges under the deck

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

### Requirement: The fin stays off the deck
While a crossing shark is warned beside a vessel, circles it, strikes it or leaves, every drawn pixel of its frames SHALL lie outside each intact deck's and board's rect and inside the crossing's sea. Art never moves the shark: it is drawn at its synced position, bobbing at most 1 px in place, so the shoo point stays on the fin. A solo crossing looks the same.

#### Scenario: A solo raft crossing's shark pass
- **GIVEN** a 1-player raft crossing, offline, whose shark pass names the east side
- **WHEN** the fin is drawn on every frame from its warning to its retreat
- **THEN** the box of its frame's drawn pixels, at its drawn position, never overlaps the deck's rect and stays inside the sea's rect

#### Scenario: A solo board crossing's shark pass
- **GIVEN** a 1-player board crossing, offline, whose shark pass comes
- **WHEN** the fin is drawn from its warning to its retreat
- **THEN** its drawn box never overlaps any intact board's rect

### Requirement: The shark reads from every side
The reef shark SHALL be drawn as a fin over a tapered body under the water line, with the line marked by the fin's base and a broken foam dash rather than a solid bar, and SHALL have facing variants of its patrol, circle and move animations: side frames, and an edge-on fin for up and down. No frame's drawn pixels reach more than 15 px from its centre on either side, and the fin keeps its contrast on shallows and deep water. A solo player sees the same shark.

#### Scenario: A solo player sees a shark head north
- **GIVEN** a sandbar built for one offline player, its reef shark patrolling and heading mostly north
- **WHEN** it is drawn
- **THEN** it plays `patrol_up`, an edge-on fin, and when it turns east it plays `patrol_side` unmirrored

#### Scenario: No solid foam bar
- **GIVEN** every side frame of the shark sheet
- **WHEN** the water-line row is read
- **THEN** no run of opaque pixels on it is longer than the fin's base plus a short dash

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
A downed, dragged or dead player SHALL be drawn lying along the ground with the face upright, the eyes side by side, made by a pose rule from the walk frame so every look part follows with no hand-drawn lying cell, and with a lying shadow about 22–24×5 px in place of the standing one. The downed pose keeps its breath frame and its eyes open; dead keeps no breath frame and shuts its eyes. A solo player sees their own lying pose.

#### Scenario: A solo player is downed
- **GIVEN** a sandbar built for one offline player
- **WHEN** the player is downed
- **THEN** their body plays the lying downed frames, wider than tall, and the shadow under it is the lying size, not the 12×7 standing size

#### Scenario: Every look part lies the same way
- **GIVEN** every look part sheet
- **WHEN** the lying rule is applied per layer and the layers are composited
- **THEN** the result equals the rule applied to the composite

### Requirement: Land and water read apart by value
The beach and the dune SHALL stand apart from the shallows by value, not by hue alone: the mean colour of the sand ground and of the dune ground SHALL each reach a contrast ratio of at least 1.6:1 with the mean colour of the shallows, the shallows staying lighter than deep water and brackish water lying between them, every colour on the master palette. The sand's 1 px wet lip SHALL show at the water's edge below the foam. The threshold is art tuning data, and a solo player sees the same coast.

#### Scenario: The coast reads in greyscale
- **GIVEN** the art tuning's ground means for sand, dune, shallows, brackish and deep
- **WHEN** their contrast ratios are computed
- **THEN** sand and dune each reach at least 1.6:1 against the shallows, shallows against brackish at least 1.4:1, and deep is darker than brackish and brackish darker than the shallows

#### Scenario: The wet lip shows below the foam
- **GIVEN** the straight sand edge tiles and their foam pieces
- **WHEN** each of the 8 foam frames is laid over its sand tile
- **THEN** the sand's last opaque row, its lip, is covered by no foam pixel in at least 2 of the 8 frames, the ones where the wave has drawn back, while the foam still touches the sand in every frame (on the lip or the water pixel beyond it)

#### Scenario: A solo player's beach on the sandbar
- **GIVEN** the sandbar built for one offline player
- **WHEN** the sea's shallows step and the sand tiles under its shore cells are read
- **THEN** the shallows use the darkened ramp, every colour is on the master palette, and the swimmer's and the fin's contrast checks against shallows and deep still pass

### Requirement: A palm stands in its dune
A palm cell SHALL be drawn on the dune layer when at least 3 of its 4 orthogonal neighbours are dune or scrub, so the dune round it keeps its corners, and SHALL never be drawn on the brush layer. Walking, climbing and hiding treat the palm's cell as before. A solo player sees the same.

#### Scenario: A palm on the dune's edge
- **GIVEN** the sandbar built for one offline player, whose palm at (23, 31) has dune or scrub on all four orthogonal sides and beach at its south-east diagonal
- **WHEN** its dune tile is picked
- **THEN** the palm's cell is on the dune layer with corner mask 7, and the dune cells beside it keep the corner they lost before

#### Scenario: A palm out on the beach
- **GIVEN** a palm with only one dune neighbour
- **WHEN** the dune and brush layers are built
- **THEN** the palm's cell is on neither, and its sand tile is unchanged

#### Scenario: Enclosed palms are whole dune
- **GIVEN** a handmade layout and every palm in it whose eight neighbours are all dune or scrub
- **WHEN** their dune tiles are picked
- **THEN** each takes the full dune tile, mask 15

### Requirement: Dune corners are rounded
The dune layer's corner tiles SHALL be rounded like the beach's. An outer dune corner ends in a quarter arc round its dune corner; an inner corner, and each side of a diagonal, ends in a rounded bite as deep as the straight edges allow. Neighbouring dune tiles join without a jog. The straight edges, their tufts and the hand-drawn islet stay as they are. A solo player sees the same dune.

#### Scenario: Dune corners have no stair step
- **GIVEN** the dune tiles of the outer corners, the inner corners and the two diagonals
- **WHEN** their pixels are read
- **THEN** each outer corner's dune lies on a quarter ellipse round its dune corner, reaching along the two border strips as far as today's straight edges do, at most 4 px off it; and each inner corner and diagonal side ends in a bite at least 2 px deep along the diagonal
- **AND** every pair of dune tiles that can sit side by side meets at the cell border without a jog, and the straight edges and the islet are unchanged

#### Scenario: The sandbar's dunes, solo
- **GIVEN** the sandbar built for one offline player
- **WHEN** the dune tile of each dune cell with a corner or diagonal mask is read
- **THEN** it is one of the rounded tiles, and its four corner pixels still say which of its corners are dune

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

### Requirement: The beach shows no grid
The beach SHALL be drawn in one sand tone without the pack's diagonal stripes, its whole cells showing one of four distinct picks (none a mirror of another) chosen by the cell's hash with weights from art data, about 70% of cells taking the clean pick, so no pattern repeats on the 16 px grid. The dune's lip stays 1 px. A solo player sees the same beach every build.

#### Scenario: The picks are weighted
- **GIVEN** the sandbar built for one offline player
- **WHEN** the sand picks of its whole sand cells are counted
- **THEN** between 60% and 80% of them take the clean pick, and every peer and rebuild gives the same picks

#### Scenario: No stripes
- **GIVEN** the sand tiles of every mask
- **WHEN** their fill pixels are read
- **THEN** none holds the second stripe tone, and the four picks differ from each other and from each other's mirror images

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
The coast cay's watch post SHALL be drawn as an open-front, ruined concrete garita standing on the post's back edge over its shaded cells, with a faded slogan band and no legible letters. Everything on the post's cells draws in front of it, and only what is north of the post goes behind its roof. It is drawing only: no cell becomes solid. A solo player at the post stays visible.

#### Scenario: A solo player inside the garita
- **GIVEN** the coast cay built for one offline player, standing on the post's back row beside its nails, its mirror and the radio
- **WHEN** the post is drawn
- **THEN** the garita is drawn behind the player, the pick-ups and the signs, and every post cell is as walkable as with no art

#### Scenario: The garita's look
- **GIVEN** the garita's frame
- **WHEN** its pixels are read
- **THEN** it has low walls on the back and sides and none in front, two posts, a sagging tin edge, a dark window hole and a red slogan band, and it is no taller than 48 px

#### Scenario: Behind the garita's roof
- **GIVEN** the coast cay built for one offline player, standing one tile north of the post
- **WHEN** the post is drawn
- **THEN** the garita's roof is drawn over them

### Requirement: Signs show what they are
An island sign SHALL be drawn by its data's optional look: a dead radio on a crate, two crossed sticks in a sand mound, a concrete fragment with a painted band, or, with no look or an unknown one, today's board. A new look is an art data entry with no script edit. The coast cay's radio, its two wall slogans and its crossed sticks use their looks. A solo reader sees the same signs.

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
Every part of an item icon SHALL be at least 3 px thick, so the outline never swallows it, and outline pixels are at most half of an icon's opaque pixels. The nails, the tarp, the cooked crab, the cooked hutía and the cooked iguana are redrawn to meet it, and the dry-grass sheaf is kept. A solo player sees the same icons.

#### Scenario: Thick enough to read
- **GIVEN** every item icon
- **WHEN** its opaque and outline pixels are counted
- **THEN** no icon is more than half outline, and no two icons share a silhouette

#### Scenario: A solo player picks up nails
- **GIVEN** a solo player on the coast cay's post
- **WHEN** they pick up the nails
- **THEN** the redrawn nails icon shows on the ground and then in their strip slot

### Requirement: Palms vary
Each palm SHALL be drawn in one of several looks picked from a hash of the layout and its cell, never from a random generator the simulation uses, so every peer and every rebuild shows the same palm. Every look keeps its trunk base on the palm's position, its foot shade centred under it, and its nest and perch point at the same height, so a perched gull and the coconuts sit where they did. A solo player sees the same palms.

#### Scenario: The sandbar's palms, solo
- **GIVEN** the sandbar built for one offline player, twice
- **WHEN** its six palms are drawn
- **THEN** more than one look is used, every palm has the same look both times, and every nest palm's nest point is at the same height

#### Scenario: A gull perches on any look
- **GIVEN** a solo player near a nest palm of each look
- **WHEN** a gull perches
- **THEN** it stands on the crown's nest point of that look, drawn over the crown

### Requirement: The rain catcher shows its tarp
The rain catcher SHALL be drawn with a tarp funnel tied over its barrel in every frame, the water showing in the funnel's mouth while it holds at least one cup, in the same frame size. A solo player sees the same.

#### Scenario: A solo player's catcher fills
- **GIVEN** a solo player who built a rain catcher
- **WHEN** it is empty and then holds one cup
- **THEN** both frames show the tarp funnel, and the second shows water in its mouth

### Requirement: Shore soldier look
Every peer SHALL draw each shore soldier as a person of the people pack recoloured into an olive uniform, boots and a patrol cap, outlined in black. Three looks tell soldiers apart by skin and build, and each soldier keeps one look, the same on every peer. Soldiers walk with the player's walk frames, stand still when still and face the way they move. Drawing reads the soldier's synced state only. A solo player sees the same soldiers.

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
Every peer SHALL draw the patrol boat, while it is in sight, as a launch whose opaque bounds are wider and taller than the raft's frame, seen side-on and mirrored by its heading, with its searchlight starting at the lamp on its roof. Its dinghy, while out, SHALL show with oars: rowing between the boat and the landing, and lying on the landing beach while the squad is ashore, sorted by its own place on the beach. Both are outlined in black.

#### Scenario: The boat is bigger than the raft
- **GIVEN** the boat's frames and the raft's frames
- **WHEN** their opaque bounds are measured
- **THEN** the boat's are wider and taller than the raft's in every frame

#### Scenario: A solo player sees the dinghy land
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the dinghy reaches the landing and the squad steps ashore
- **THEN** the dinghy shows rowing on the way in, then lying on the landing beach with its oars in, and a player walking past it sorts in front of or behind it by foot position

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
The crossing SHALL draw each rock and each piece of debris on the sea from its own hand-drawn art: an outlined body exactly as wide as the lane it hits, at the vessel's pixel scale, centred where the crossing places it, with a foam collar at its waterline that reaches at most 2 px past it a side. Each outline ring and collar reaches 3:1 on the deep ground, and no hazard uses the fin's white foam. A solo crossing draws the same.

#### Scenario: A solo raft crossing's rock and debris
- **GIVEN** one offline player on a raft crossing whose plan brings a rock in one lane and debris in another
- **WHEN** both are on the sea
- **THEN** each is drawn from its art, centred on the place the crossing gives it, its outlined body exactly its lane's width, with a collar at its waterline in light foam colours that are not white

#### Scenario: Readable on deep water
- **GIVEN** the rock, the debris and their collars
- **WHEN** their contrast is measured against the deep ground
- **THEN** each outline ring and each collar reaches at least 3:1

### Requirement: Crossing leak look
The crossing SHALL draw each open leak as a jet of water rising from a dark crack, at the leak's place, over the deck and under the riders. A solo crossing draws the same.

#### Scenario: A solo raft crossing's leak
- **GIVEN** one offline player aboard a raft crossing with an open leak
- **WHEN** it is drawn
- **THEN** a jet rising from a dark crack is drawn at the leak's place, over the deck and under the rider

### Requirement: Crossing hazard frames and drawing only
The hazards' collar and jet frames SHALL step with the crossing's plan clock, so every peer, a late joiner included, draws the same frame at the same moment. The hazards' drawing changes nothing the crossing simulates: a hazard's hit width, lane, timing, warning lead and drain stay the crossing's, and nothing drawn moves a hazard off its place. A solo crossing behaves the same.

#### Scenario: The same frames on every peer
- **GIVEN** a host and a client in a raft crossing with a rock on the sea and an open leak
- **WHEN** both draw it at the same plan time
- **THEN** both show the same collar frame and the same jet frame at the same places

#### Scenario: Drawing changes nothing the crossing simulates
- **GIVEN** a solo raft crossing with rocks, debris and a leak
- **WHEN** it runs with the hazards drawn and again with their drawing turned off
- **THEN** the vessel's integrity, the riders' states and every hazard's lane and time are the same in both runs

### Requirement: Drawn creature tells
Every creature SHALL have a `Tell` look in `art_view` that draws, on every peer, from the creature's synced `windup` and state and nothing else. While `windup` is above 0 a creature that walks on land shows two claws rising over it, going from yellow to red and blinking in the last part; a creature that does not shows a fin that rises and then dips. While the creature's state is `GIVE_UP` it shows three dots, one after the other across the data's `give_up_s`, its sprite is paled, and its `give_up_sound_id` plays once if the creature is within half a screen of this peer's player (always, with no session). The tell SHALL never write the creature. One offline player sees all of it.

#### Scenario: Claws before a bite
- **GIVEN** a raid crab whose `windup` is 0.5, then 0.9, then 0
- **WHEN** the tell is drawn
- **THEN** it shows claws at half height, then blinking, then nothing, and the creature's position and `windup` are unchanged

#### Scenario: Give-up dots and sound
- **GIVEN** a land crab in `GIVE_UP` with a 1 s tell and the sound `compass_rattle`
- **WHEN** 0.05 s, 0.45 s and 0.85 s of it are drawn
- **THEN** one, two and three dots show, and the sound was played once

### Requirement: Ambient wildlife scatters before a threat
Islands and crossings SHALL show ambient wildlife from `wildlife_tuning.tres`, drawing only: on an island each kind stands on free cells of its terrains (no pick-up, palm, spawn, bench, site, sign or decor cell; a set gap apart; clear of the landing spawn), on the same cells on every peer; on a crossing the flying kinds keep station beside the vessel. A kind is out only in its day phases. The wildlife SHALL never be a session entity, be synced, block a step, be interacted with or change any meter, inventory or creature.
Each peer SHALL read the threats from the host-synced state: every creature whose data has `scare_radius_tiles`, a patrol boat's dinghy while its squad is out (the boat's radius), and a crossing's warned shark fins that were not shooed (the reef shark's radius). An animal inside a threat's radius SHALL wait its own short reaction time and then get away along the line from the threat through itself: a flyer lifts and fades, a burrower runs and digs in. It stays gone while a threat reaches its spot and returns after the kind's `return_s` of calm. A player coming close SHALL only make it sidestep, never scatter. One offline player sees the wildlife between them and a threat go off before the threat arrives.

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

### Requirement: Meter idles
A player drawn in the standing pose SHALL show their worst need on their body, picked on every peer from the meters it already has: Sed, Hambre, Energía and Ánimo under their lines and Calor over its share of the sunstroke level (all in `body_tell_tuning.tres`), the deepest past its line winning. Each need has its own marks over the figure (hand at the throat, hands on the belly, hands on the knees, a fanning hand, a sunk figure under a sagging line). A need on show holds for the tuning's time before another replaces it and goes at once when it is met. A body that moves, crouches, swims, is downed, on a last stand or dead shows none. It is drawing only: no meter, position or message changes. Solo, the one player's own body shows it the same way.

#### Scenario: A solo player is parched
- **GIVEN** a solo run, offline, with exactly 1 player standing still
- **WHEN** their Sed falls under the line
- **THEN** a hand is drawn at their throat, inside the figure, and their position and Sed are unchanged

#### Scenario: The worst need wins
- **GIVEN** a standing player under both the Sed and the Hambre lines
- **WHEN** Hambre is further past its line than Sed
- **THEN** the hungry marks show, after the hold if the parched ones were on show

#### Scenario: Walking hides it
- **GIVEN** a standing player showing a need
- **WHEN** they walk
- **THEN** no need is drawn and the sprite is at the walking pose's own offset

#### Scenario: A teammate's need over the network
- **GIVEN** a host and a client
- **WHEN** the host player's Sed falls under the line on the host
- **THEN** the client draws the hand at the throat on the host player's body, and no message was added for it

### Requirement: The fall
A player drawn on their feet who goes down or dies SHALL fall: for the tuning's fall time their standing frame turns over the feet toward the side they last faced, then the lying frame is drawn and holds still for the tuning's hold. A body first seen lying, one that goes down in the water and one being dragged do not fall, and a downed body that dies does not fall again. Drawing only. Solo, the one player's death falls the same way.

#### Scenario: A solo death falls
- **GIVEN** a solo run, offline, with exactly 1 player on their feet
- **WHEN** they die
- **THEN** the figure turns for the fall time, then the dead frame shows with no turn and lies still for the hold

#### Scenario: A late view does not replay it
- **GIVEN** a teammate already downed
- **WHEN** a peer first draws them
- **THEN** they are drawn lying at once

### Requirement: The squall builds on screen
Every scene that tints its world SHALL show the squall's build-up, drawn under the tint from the sky state every peer already has: nothing in a clear sky; a thin grey veil and a few wind streaks while a squall is forecast; through the warning the veil and the wind growing in the tuning's whole steps, never falling back, with a light rain near its end; while the squall falls its own tint and rain as before, with the wind at its most and no veil; and after it ends, on a screen that saw it fall, the veil and a light rain stepping back out to nothing over the tuning's time. A screen that did not see the squall fall, and a warning that comes to nothing, show no passing. Every number is in `storm_ramp.tres`. It only draws: the sky, its tint and the simulation are never changed, and nothing is sent. One offline player sees all of it.

#### Scenario: Build, blow and back out
- **GIVEN** one offline player's screen in a clear sky
- **WHEN** a squall is forecast, then warned, then nearly due, then falls, then ends
- **THEN** the overlay is nothing, then a thin veil with wind and no rain, then a darker veil, then darker still with a light rain, then no veil under the squall's own rain, then a lingering veil and light rain that are gone after the passing time

#### Scenario: Whole steps
- **GIVEN** the shipped tuning
- **WHEN** the warning runs from start to end
- **THEN** the strength takes exactly the tuning's number of values, each higher than the last

#### Scenario: The sky is untouched
- **GIVEN** the overlay stepped through a whole squall
- **WHEN** the sky's state and tint are read
- **THEN** they are what the weather alone made them

### Requirement: Shelter thins the storm
While the viewed player's cell is shaded (a roof, a canopy, the raft's toldo), everything the build-up overlay draws and the squall's own rain SHALL be drawn at the tuning's share of themselves, reached over the tuning's ease time, and return to whole when the player steps out. With "Reducir destellos" on, no wind streak is drawn and the thinning is immediate. Drawing only.

#### Scenario: Under the hut
- **GIVEN** one offline player in a squall
- **WHEN** they step under cover and then out again
- **THEN** the rain and the wind thin to the tuning's share, and are whole again in the open

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on, in a squall
- **WHEN** the overlay is drawn and the player steps under cover
- **THEN** no streak is drawn and the thinning is at once

### Requirement: Work lands visibly
While a thing is being worked, each peer SHALL land a tick on it soon after the work starts and then on a steady beat, from state that peer already holds: a player's timed hold where holds are run (solo and the host, for every player), the peer's own timed hold as its prompt times it, and a build or raft job whose shared progress is rising, whoever works it. A tick SHALL shift the worked thing's sprites by at most two pixels and put them back within the tuning's wobble time, SHALL throw two or three small chips in the colours of the work's material, and SHALL play the material's tick sound from the side the work is on, quieter with distance. The material SHALL be the tuning row that lists the work's prompt id; work no row lists SHALL show nothing. The camera SHALL NOT move. A client SHALL also land a teammate's timed hold from the state the host sends for that player (coop-networking "A teammate's work is shown"): the thing worked is the client's own interactable standing within 4 px of the sent place, and the material is the row for the sent prompt id. This SHALL work the same with exactly one player, offline.

#### Scenario: A take-down, solo
- **GIVEN** one offline player holding interact on a rain catcher's take-down point
- **WHEN** the hold has lasted the first-tick time
- **THEN** the catcher's sprites shift by a pixel and return, two or three chips in wood colours fly, and the wood tick is heard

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

### Requirement: A joiner sees no old work land
A peer SHALL land no tick for build progress made before it held that build's state. A client SHALL read a synced build or raft job's progress for its work tells only once the host's state for that site has reached it, and the first progress it reads SHALL only seed. The host and a solo player hold every site's state. This SHALL work the same with exactly one player, offline.

#### Scenario: A joiner whose view runs before the site's state
- **GIVEN** a host whose fire site is half built and nobody working it, and a client joining whose work tells already run
- **WHEN** the site's copy spawns on the client at 0 and the host's state then brings it to half
- **THEN** no tick lands, no chip flies and no tick is heard on the client, and once the host's player works the site again the client's copy ticks in wood

### Requirement: Work tells respect Reducir destellos
With "Reducir destellos" on, a tick SHALL NOT move any sprite and SHALL NOT throw chips; its sound SHALL still play.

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
The lancha varada of the wreck-repair route SHALL be drawn at its sighting from its own sheet: half sunk until bailed, bailed with holes in its side while its care steps go in, mended with plank patches once it takes riders, and nothing once gone. Each look SHALL bob over two 48x32 frames and stand as the fishing boat does. Drawing only: each peer draws the care stage it holds. The same holds with exactly 1 player.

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
The solar still SHALL be drawn from a sheet of its own, built from a hand source by the structure builder and rimmed in the structures' dark outline tone, with one still 16x13 frame per look: `empty`, `one` and `two` by the cups waiting in it (any more than two show `two`), and `empty_drip` and `one_drip` while it counts sun with room for a cup. The frame stands on the still's ground line on whole pixels, where its old drawing stood. Drawing never changes the still's cups or its count of sun, and the same holds with exactly 1 player, offline.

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
The endings' pictures SHALL be drawn from the game's own art: the terrain art for the ground, the structure and creature art for props, the people's composed looks, and these hand-drawn pieces in master palette colours, rimmed in the dark tones as scenery: a white plastic chair (16×16), a public phone box on a post with no maker's mark (16×32), a plank pier with posts (48×112), the cutter's deck from above (208×80), a bare footprint (8×8), the coast's lights (320×8), and four small things left on chairs (a dented metal flask, a scratched internet card, a cap and a stitched baseball, 16×16 each). Each picture is data (`EndingArtData` in `game/assets/art/endings/`): its ground rows and their terrains, its tint, its props and where the people stand. The picture SHALL never change the simulation.

#### Scenario: Every ending has its picture
- **GIVEN** the five endings
- **WHEN** their pictures load
- **THEN** each has ground rows of one width whose glyphs all name a terrain, a tint, and a place for the party, and every prop names a texture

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
The sign look `pilote` SHALL draw the piling: a 16×32 concrete column standing in the water with a rusted board bolted to it, in the master palette with the 1 px dark outline, anchored bottom-centre on its cell like every sign. Drawing only.

#### Scenario: The piling has its look
- **GIVEN** the structure art
- **WHEN** the sign texture of look `pilote` is asked
- **THEN** it is a 16×32 texture, not the plain sign board

### Requirement: The glow of Key West
On an island of the final family the screen SHALL show a warm glow along its north edge: none by day, faint at dawn and dusk, strongest at night, under the HUD and over the world, read by every peer from its own sky. Drawing only; it never changes the simulation.

#### Scenario: The glow at night
- **GIVEN** a solo player on a final bar
- **WHEN** the phase is night, then day
- **THEN** the glow shows at night and is hidden by day; on a reef island it never shows

### Requirement: Storm key art
The storm key's standing POIs SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the family's house (48×48: a house of wreck planks and sheet metal with a porch, drawn over its roofed 3×3), the casuarina grove (48×48: three tall, wispy casuarinas leaning west) and the wreck field (48×32: broken planks, a hull rib, a buoy and rope on the sand). Their sources are hand-drawn files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The house stands over its room
- **GIVEN** island 5 of `storm_family` for a 1-player run
- **WHEN** it is drawn
- **THEN** the family's house is drawn over its roofed cells, the grove and the wreck field at their cells, each in master palette colours

### Requirement: Lightning on screen
Each peer SHALL draw a marked strike as a crackle on the ground at its spot, flickering for the whole tell, and a fallen one as a jagged bolt from the top of the view down to the spot, with a burst where it lands, for a fifth of a second. The bolt's jags come from the strike, so every peer draws the same bolt. The mark and the bolt are seen through the dark of the storm and the night. Drawing only.

#### Scenario: Marked and fallen
- **GIVEN** one offline player out in the hurricane
- **WHEN** a strike is marked at their feet and falls 1.5 s later
- **THEN** the crackle is drawn at their feet until the bolt falls, the bolt is drawn for 0.2 s, and then nothing is left

#### Scenario: The same bolt everywhere
- **GIVEN** a host and a client watching the same strike fall
- **WHEN** each draws the bolt
- **THEN** both draw the same jags

### Requirement: The flash and the thunder
When a bolt falls, each peer SHALL flash its whole screen white for a tenth of a second, fading out, and play the thunder crack at once, loud within the view and softer away from it. With "Reducir destellos" on, no full-screen white is drawn: the bolt and the crackle still are. Sound and drawing only: neither changes the simulation.

#### Scenario: Flash and crack
- **GIVEN** one offline player watching a bolt fall on screen
- **WHEN** it falls
- **THEN** the screen flashes white and fades within 0.1 s, and the thunder plays

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on
- **WHEN** a bolt falls on screen
- **THEN** no full-screen white is drawn, the bolt is drawn and the thunder plays

### Requirement: The iguana drawn side-on
The iguana SHALL be drawn from a hand-drawn side-on sheet of 16×16 frames in the master palette with the black creature outline: `idle` (two frames, the head bobbing), `move` (two), `bask` (flat on its belly, eyes shut), `bay` (head up, jaws open, the dewlap out) and `cower` (pressed flat, eyes open). The frames face right and are mirrored while its synced facing points left, so every peer sees which side its tail is on. Its windup is drawn as every creature's tell. The raw iguana has a hand-drawn icon that meets the item icon rules (parts at least 3 px thick, a black edge ring). A solo player sees the same.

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
The hotel's shell (48×64, two bare concrete floors, the lower one roofed over its 3×3), the pool (48×32, green water in a cracked tiled rim) and the generator shed (32×32, a rusted generator under a sheet-metal lean-to) SHALL be own-work art in the master palette, rimmed by the structure builder, and the two cups get 16×16 icons. Their hand sources sit in the art fixes folder with licence blocks in both licence files. Drawing only: the simulation reads none of it. Solo: the same.

#### Scenario: The resort stands drawn
- **GIVEN** island 5 of `storm_family` drawing the hotel, for a 1-player run
- **WHEN** it is drawn
- **THEN** the hotel's shell is drawn over its roofed cells and the pool and the generator shed at their cells, each in master palette colours

### Requirement: The feral dog drawn side-on
The feral dog SHALL be drawn from a hand-drawn side-on sheet of 24×16 frames in the master palette with the black creature outline: the stray dog's body with a dark brindle coat and eyeshine, as `idle` (3 frames), `move` (4), `growl` (2), `set` (2, crouched to spring) and `den` (2, lying, head up). FEAST, CALM and COWED play the `den` frames. Frames are mirrored while its synced facing points left. A solo player sees the same.

#### Scenario: A night on a client
- **GIVEN** a client drawing a feral dog that lies at its den, growls at a player, then by night crouches and darts at them, then eats a fish
- **WHEN** it draws each
- **THEN** it plays `den`, then `growl` facing the player, then `set` with the creature tell, then `move`, then `den`, each mirrored when the dog faces left

### Requirement: The village's art
The fishing village's standing pieces SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the fishermen's house (48×48: a plank house with a patched zinc roof, an open dark doorway and a net hung on its side, in three coats by "No two houses alike", the middle one faded sea green, drawn standing on its roofed 3×3 like the family's house, one over each of the village's three roofs; the island's shelter art for the coast cay's `caserio`, whose roofs take the hut shade) and the rusted well (24×24: the lighthouse well's stone ring with a rust-red frame, a broken crank and murky water, an upright decor). The dock on the bay has a picture of its own ("The village's dock"). The grapefruit, the grapefruit steak and the bicycle tube get their own icons (16×16). Their sources are hand-drawn files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The village stands drawn
- **GIVEN** island 2 drawing the village, for a 1-player run
- **WHEN** it is drawn
- **THEN** a fishermen's house is drawn over each of its three roofs, the rusted well and the dock at their cells, and no watch post, each in master palette colours

#### Scenario: The bunker keeps its post
- **GIVEN** island 2 drawing the standard coast cay
- **WHEN** it is drawn
- **THEN** the watch post is drawn over its block and no fishermen's house stands

### Requirement: The buoy's art
The steel deck SHALL be drawn on the plain layer with tiles of its own: a row of `plain.png` and a block of `plain_shore.png`, recoloured from the wreck interior's planks into grey steel plates with rivets and rust in the master palette, so a deck cell beside water shows the deck's edge and a flooded deck cell is drawn as shallows. The mast is drawn by its own sign look (`boya`): a yellow-painted mast with its dark lamp and the painted channel, 16×32 like the piling. The art never changes the simulation.

#### Scenario: Every terrain kind has its tiles
- **GIVEN** the terrain art table
- **WHEN** the steel deck is looked up
- **THEN** it has a layer, a plain row and a shore block, and the art check reports no problem

### Requirement: The living-room raft's house
The village house that holds the living-room raft SHALL be drawn with the raft's padded end jammed in its door and its tubes in the window while the piece is open, with its front wall down and planks on its floor after the wall, and as drawn after the other two choices, on every peer from the piece's state, by changing the house's own picture only. Both pictures are kitbashed from the fisherman's house in its palette with its outline, 48×48, and pass the art check.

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
Each new blow on a creature SHALL show a small star over its body on every peer, big then small, gone within about a seventh of a second, alternating sides for blows in a row. The count of blows a peer first reads SHALL show no spark. None of it changes the simulation.

#### Scenario: Solo, knife on a crab
- **WHEN** one player offline hits a land crab
- **THEN** a small star shows over the crab and is gone at once

### Requirement: The drawn body squashes and stretches
A player's drawn body SHALL squash on a hit, dip when an item it took reaches its hands, stretch when it sets off, settle when it stops and nod when thirst or hunger jumps up, each settling in about a quarter of a second about its feet line; a body standing still SHALL breathe one pixel, stepped. A body that swims, dives, lies, falls or is dragged SHALL be drawn at its own size. None of it changes the simulation.

#### Scenario: A crab's pinch
- **WHEN** a standing player loses 5 health
- **THEN** the drawn body is squashed with its feet on their line, and back to its size within half a second

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a coconut from the ground
- **THEN** the body dips as the coconut reaches the hands

### Requirement: A creature anticipates and recoils
A creature's drawn sprite SHALL crouch as its windup grows, stretch when a windup from halfway or more is released, and squash when it is struck, about its feet line, on every peer from the synced windup and hit count.

#### Scenario: A crab's bite
- **WHEN** a raid crab's windup reaches 0.9 and then the bite goes
- **THEN** it is drawn crouched, then stretched, then at its own size

### Requirement: A bush rustles when walked into
When a player walks or runs into a bush cell, the bush's front rows drawn over the body SHALL shake sideways by one pixel either way for about a third of a second and settle at the cell. A crouched or crawling player entering a bush SHALL not rustle it. None of it changes the simulation.

#### Scenario: Solo, into the scrub
- **WHEN** one player offline walks into a bush
- **THEN** the leaves in front of them shake briefly and settle

#### Scenario: Creeping in
- **WHEN** the player crouches into a bush
- **THEN** the bush does not move

### Requirement: A running body kicks up dust
A player's drawn body SHALL leave small sand puffs at its heels while its pose is RUN and it moves: two as it sets off, then one every 0.15 s, each rising and fading within 0.5 s where it was kicked up. Any other pose SHALL kick up none. None of it changes the simulation.

#### Scenario: Solo sprint
- **WHEN** one player offline runs along the beach
- **THEN** puffs trail behind the heels, and none remain 0.5 s after the body stops

#### Scenario: A careful walk
- **WHEN** the player walks or crouches
- **THEN** no dust is drawn

### Requirement: Speech bubbles keep clear of each other
A speech bubble that would cover an older one on screen SHALL move straight up until it is 2 px clear of every older bubble it covered; the older bubble keeps its place over its speaker. Bubbles that do not touch do not move. This holds for players', signs' and the coast guard's lines alike. With exactly 1 player, offline, the player's own lines keep clear of the coast guard's.

#### Scenario: The thought and the loudhailer
- **GIVEN** a solo run, offline, with exactly 1 player, swimming beside the patrol boat while it calls out
- **WHEN** the player's own line shows over them
- **THEN** it sits above the loudhailer's line and both can be read

### Requirement: The pod swims beside its riders on the crossing

On a dolphin route's crossing the dolphin pod SHALL be drawn beside the swimmers, under the riders, from the same frames its sighting uses, the pods out of step; on any other route it SHALL draw nothing. Drawing only: nothing in the simulation reads it.

#### Scenario: A lone swimmer with the dolphins
- **WHEN** one offline player crosses on the dolphin route
- **THEN** the pod is drawn on both sides of them, under them
- **AND** a raft crossing draws no pod

### Requirement: Every creature is drawn from frames
Every shipped creature that is not a weather or crossing boss proxy, a patrol boat or a shore soldier SHALL be drawn from its own sprite frames by its look, with an art entry of its own: the hutía, the stray dog, the fisherman's tied dog, the gull colony, the moray, the man o' war and the picúas included. A creature whose file has only a `drawn_shape` is still drawn from that shape by the mood until it has frames. Water creatures are cut at the water line with no shadow; land creatures stand on a drop shadow. The same holds with exactly 1 player, offline.

#### Scenario: A solo player on a beach with the hutía, the dogs and the colony
- **GIVEN** a single offline player and a hutía, a stray dog, a gull colony and a tied dog on a beach
- **WHEN** they are drawn
- **THEN** each plays `idle` from its own frames and the mood draws no shape for any of them

#### Scenario: The water creatures' states
- **GIVEN** a moray and a man o' war in the shallows
- **WHEN** the moray hides, rises and sinks, and the man o' war rests after a sting
- **THEN** they play `hidden`, `rise`, `sink` and `rest`, cut at the water line, with no shadow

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
El Tigre SHALL be drawn from frames of its own, not the reef shark's: larger than the reef shark's, with `idle`, `idle_up`, `idle_down`, `move_side`, `move_up`, `move_down` and a `strike` that plays once as it turns away, cut at the water line with no shadow.

#### Scenario: El Tigre against the reef shark
- **GIVEN** El Tigre and a reef shark
- **WHEN** their frames are compared
- **THEN** El Tigre's come from a different file, its idle frame is wider, and its art entry plays `strike` once on entering `retreat`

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
Each fitting shown on a raft, beached or at sea, SHALL be drawn from its own frame of the raft fittings sheet (the toldo's tarp, the defensas' fenders, the clavazón's planks, the float drum and the stuffed tube), never from the icon of the item it is made from; a fender on the deck's right half is drawn mirrored. The tarp sail SHALL be drawn from a frame of the sail sheet for its state: set, furled or ripped, and nothing when the vessel has no sail or has sunk. Drawing never changes the raft, the crossing or the sail, and the same holds with exactly 1 player, offline.

#### Scenario: A raft fitted for the crossing
- **GIVEN** a beached raft with the toldo, the defensas, the clavazón, the drum and the stuffed tube
- **WHEN** it is drawn
- **THEN** it shows seven frames of the fittings sheet, the right fender mirrored, and no item icon

#### Scenario: The sail through a squall
- **GIVEN** a raft at sea with the tarp sail
- **WHEN** the sail is set, then furled, then ripped
- **THEN** the mast draws `set`, `furled` and `ripped` in turn

#### Scenario: A solo crossing under sail
- **GIVEN** a single offline player on a raft with the toldo, the defensas and the tarp sail
- **WHEN** the crossing is drawn and the sail is furled
- **THEN** the deck shows the tarp and two fenders, the mast draws the furled sail, and the sail, the integrity and the fittings are unchanged by drawing

### Requirement: The title screen shows a raft
The title screen SHALL show a raft silhouette under its sail on the sea, clear of the menu and the description panel and never taking a click, swapping between two frames of the raft on the swell. Swapping frames on one title screen never changes another's.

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
While the sky's current or warned weather tells `PALMS_LEAN`, every palm SHALL be drawn with its crown leaning downwind about its trunk base (the weather's `wind_push`, else its `unsteered_drift`, else east), easing in from the weather's start and out over its end and swaying a little around the lean. Its coconuts and nest SHALL lean with it, and a perched gull SHALL stay on its nest. In any other weather a palm stands upright. Drawing only; the same with exactly 1 player, offline.

#### Scenario: The brisa leans the palms east
- **GIVEN** one offline player on an island with palms, in calm weather
- **WHEN** the trade wind starts and blows for a few seconds
- **THEN** every palm's crown leans east by about the tuning's lean, its coconuts and nest with it, and its trunk base has not moved

#### Scenario: Upright again in calm
- **GIVEN** palms leaning in the trade wind
- **WHEN** the trade wind ends and calm follows
- **THEN** every palm stands upright

#### Scenario: Still air
- **GIVEN** an island in calm weather or in a squall
- **WHEN** its palms are drawn
- **THEN** no palm leans

#### Scenario: A gull on a leaning palm
- **GIVEN** a gull perched on a nest palm
- **WHEN** the palm leans in the trade wind
- **THEN** the gull's feet stay on the palm's nest point and its synced position does not move

#### Scenario: No sway with reduced flashes
- **GIVEN** "Reducir destellos" on and the trade wind blowing
- **WHEN** a palm is drawn at different moments
- **THEN** it leans by the same amount each time

### Requirement: A picked look
A player with a picked look SHALL be drawn on every peer with that body, skin and hair, keeping the seat's outfit and clothing colour; a player without one is drawn in the seat's look. The host SHALL refuse a look off the lists (a companion's head, the olive cap, a skin row that doesn't exist) and draw the seat's look instead. Drawing only.

#### Scenario: Every peer draws the same look
- **GIVEN** a host and a client who picked looks in the lobby
- **WHEN** the run starts
- **THEN** both peers draw each player in their picked look

#### Scenario: A look off the lists
- **GIVEN** a join request whose look names a companion's head
- **WHEN** the host spawns the player
- **THEN** the player is drawn in the seat's look

### Requirement: A swing shows what is swung
When a player swings, every peer SHALL draw the item that was in their hand as the swing began sweeping with the swing's arc; a bare-hand swing SHALL draw the arc alone. Drawing only. Solo alternative: none needed.

#### Scenario: Solo, a spear swing
- **GIVEN** exactly one offline player holding a spear
- **WHEN** they swing
- **THEN** the swing drawn on them carries the spear's icon, moving through the arc

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand swings
- **THEN** only the arc is drawn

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
The dominoes SHALL have their own hand-drawn 16×16 icon in the master palette: a small open wooden box with two ivory tiles standing up in it, their pips dark and a grey line across each tile's middle, no lettering, no logo and no brand, with a silhouette no other item's icon shares. A seated player is marked on every peer by the rest's mark in the table's own text. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: The box's icon
- **GIVEN** the item icons
- **WHEN** the dominoes' icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo, the table's mark
- **GIVEN** one offline player at the dominoes table with a companion
- **WHEN** their body is drawn
- **THEN** the mark over it reads the table's text, not the sleeper's

### Requirement: The grave's look
A companion's open grave over a washed-up body SHALL draw the companion's own figure lying on its side, greyed, as a dead companion is drawn; over a body ashore the body itself is the figure. Once dug into, the open pit's look is drawn beside the body, fuller as the work grows. While the gulls have come, three gulls of the gull's flight frames circle over it. A closed grave SHALL draw the buried cache's mound under its cross. Drawing is client-side and never changes the simulation; no new art is added.

#### Scenario: The gulls drawn
- **GIVEN** an open grave whose gulls have come
- **WHEN** it is drawn
- **THEN** three gull frames circle over the body, and none once the grave is closed

### Requirement: The crew in the water's look
Each swimmer of an anchored boat's crew SHALL be drawn on every peer as one of the squad's soldier looks (`GuardacostasArt.soldier_looks`, dealt by the swimmer's number) composed as a player's and shown in the player's SWIM pose, lowered as a swimmer is, with the swimmer's ripple ring at the waterline, facing along its circle and animated while it swims. No new art is drawn: the boat is its own hull, still. The drawing reads the keeper and the clock and changes nothing.

#### Scenario: Three in the water
- **GIVEN** an anchored boat with a crew of three
- **WHEN** a peer draws the island
- **THEN** three soldier figures swim round the boat in the swim pose with their ripple rings, each with its own look

### Requirement: The bale's icon and the owners' look
The bale SHALL have its own hand-drawn 16×16 icon in the master palette with a black outline: a squat bundle in black plastic with grey tape crossing it, a pale wet sheen on its top, no lettering, no logo and a silhouette no other item's icon shares. At sea it floats as every item piece does, its icon cut at its waterline with the ring of foam, bobbing 1 px. The bale's owners SHALL have a look of their own made of the built parts (a man's body, a cap or bare head, clothing colours unlike the run's smugglers'), and their go-fast boat is drawn beached beside them as the smugglers' is, shown and gone with them. No other new picture is made. Drawing never changes the simulation. A solo player sees the same.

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
The talker and every mate SHALL be composed from the tracked character parts with clothes no player slot, soldier or companion wears. A mate walking SHALL be drawn with the walk frames of the way it goes, and one carrying something back SHALL show the item's icon over its hands. The pile SHALL be drawn from the icons of the goods in it. All of it is client-side drawing and works the same for one offline player.

#### Scenario: Solo watches a mate walk
- **GIVEN** one offline player near the camp
- **WHEN** a mate walks to a palm and back
- **THEN** it is drawn walking, and with a coconut on the way back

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
A set piece whose look is people SHALL draw balsero figures at places round its site, each in its own stance, sorted with the players, gone after the choices its look names. They are drawing only, on every peer and for one offline player alike.

#### Scenario: The queue goes
- **GIVEN** one offline player at the queue of three
- **WHEN** the piece closes
- **THEN** the three figures are no longer drawn

### Requirement: The wedding party
The wedding SHALL be drawn as five balsero figures on every peer: the couple facing each other, the bride in white, the one who marries them behind and a guest on each side. They SHALL stay when the piece closes.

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
A house where people live SHALL show lit windows while the sky is dark: the lighthouse keeper's, the storm key's family's and the fishing village's. Only the glass of the windows is lit, as the house's picture shows it at that moment, with a small warm pool on the wall and the ground before it, as strong as the sky is dark, and the night this peer sees opens round it. A building nobody lives in (the dark lighthouse's house, the resort's shell) SHALL show none. It is drawing only: a lit window is no light for any rule, so it neither shows a player to a patrol, nor holds a creature back, nor counts as company. Solo, offline, it is the same.

#### Scenario: Night at Caridad's
- **GIVEN** one offline player on the lighthouse key
- **WHEN** night falls, and then day comes
- **THEN** the windows of her house are lit, then dark, and the number of lights the rules know is the same throughout

#### Scenario: The raft in the living room
- **GIVEN** the village house whose picture has a raft before one of its windows
- **WHEN** it is night
- **THEN** the glass that shows is lit and the raft before it is not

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
The fishing village's dock SHALL be drawn as a wreck that runs from the sand out over the bay, more posts than planks, lying flat under whoever swims past it. No cell under it changes: the water stays water. Solo, offline, it is the same.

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
A crossing's waterspout and its sargassum mats SHALL be drawn from pictures of their own, hand-made in the master palette with no pure white, which is the shark fin's. The waterspout is a twisting column that turns as it comes, its foot on the beat's point and the ring of spray round it as wide as the lane it hits; north of the deck's middle it is drawn behind the vessel, south of it before the vessel and its riders. A mat is as wide as its lane, lies on the sea under the vessel and rocks; two in a row in the plan have different shapes. Every peer draws the same from the plan, with nothing rolled or sent. Drawing only; with exactly 1 player, offline, it is the same.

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
The big swell SHALL be drawn as a breaking wave the whole height of the sea in view, foam behind it and its dark face the way it goes, with no gap along its lip. Its lip SHALL be at the deck's near side as the swell lands. After that it rolls on the same way under the vessel and dies away within two seconds. Drawing only: when it lands and whom it throws are the crossing's. With exactly 1 player, offline, it is the same.

#### Scenario: One comes from the west at a lone rider
- **GIVEN** one offline player on a raft and a swell called from the west
- **WHEN** it comes, lands and passes
- **THEN** a wave facing east reaches the deck's west side as the raft is shoved, goes on under the deck thinner and thinner, and is gone

### Requirement: The cut trail
The trail cut through the mangrove SHALL be drawn as one path of trodden mud with cut stems along it: a cut cell's mud reaches a side only where the next cell on that side is cut too. Every peer draws the same path. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player finds the way back
- **GIVEN** one offline player who cut a trail with a corner in it through the mangrove
- **WHEN** they look at it
- **THEN** it is one path that turns the corner and stops at its two ends

### Requirement: Changing ground drawn without a freeze
When the ground of an island changes under the party (the day's tide, the king tide, the hurricane's surge, the final bar's flood), what is drawn SHALL be worked out off the main thread, SHALL differ in no tile or mask from drawing the whole ground again, and SHALL replace the old picture in one step when it is ready. The ground that rules read changes at once, whatever is drawn. The next island's drawing SHALL be worked out with the island, before the party lands on it.

#### Scenario: The tide goes out for one offline player
- **GIVEN** one offline player on the coast cay at high tide
- **WHEN** the tide turns
- **THEN** the band is land to their feet at once, no frame waits for the drawing, and within a moment the band is drawn as beach with its foam, the same as if the whole island had been drawn again

#### Scenario: Landing on a prepared island
- **GIVEN** the next island generated while the party was on this one
- **WHEN** the party lands
- **THEN** its ground is drawn from what was worked out then

### Requirement: Creatures out of the picture are drawn less often
On each peer, a creature on the screen or within 96 px of it SHALL have its look worked out every frame. One farther away SHALL have it worked out at least every 0.15 s. Its first frame SHALL be drawn wherever it is.

#### Scenario: One offline player walks toward a far crab
- **GIVEN** one offline player and a crab well outside the screen
- **WHEN** the player walks until the crab comes onto the screen
- **THEN** the crab is drawn every frame from before it is seen, in the pose and place it has then

### Requirement: Reduced flashes cover every blink
With "Reducir destellos" on, no light, mark or creature SHALL flash or blink: a struck creature shows its spark without turning white, a bolt and its crackle keep one pale colour, and the marks that blink to warn (a creature's windup, a swarm, the cutter's lamp and siren, the drone's light, a patrol chip, the arrow of a talk card) stay lit instead. Every warning still shows, for 1 player as for four.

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
Every peer SHALL draw the smugglers' go-fast boat beached on the sand beside their figure, side-on with its bow toward them and its stern toward the nearer water along their row (east when both are as near or there is none), from frames of its own sheet in the master palette, outlined in black. It SHALL show only while their figure shows and go when they leave. Drawing it never changes any state, and the same holds with exactly 1 player, offline.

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
A speech bubble whose plate would lie under a HUD window or past the picture's side SHALL move sideways by the least that clears both, its tail still over the speaker and at least 6 px from the plate's side. When no such place is that near, the plate SHALL hang under the speaker by the same rule, tail up, and stay there while there is room; with none there either it stays centred over the speaker. Each peer does this for its own screen. The rule holds for exactly 1 player.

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

### Requirement: What a bolt leaves at sea
A bolt of a crossing's squall that falls on a mast with its sail up SHALL be seen to burn it: flames along the yard for `LightningTuning.sea_fire_s` seconds, then smoke for `sea_smoke_s`, and from the end of the flames black rags on a charred yard in place of the torn sail. A sail torn by the squall's blow alone SHALL stay torn rags. A bolt on a mast whose sail is down SHALL leave smoke only. A bolt in the water SHALL throw up a column that falls back into a ring and is gone within a second, drifting as the sea does. Every peer draws it from the bolt it is told of, and nothing is sent for it. Drawing only. With exactly 1 player, offline, it is the same.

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
A route's carrier that swims or sails by (the fishing boat, the dolphins) SHALL be drawn out from the shore cell it is called from, by the shortest step up to its own reach that leaves its picture wholly on water, or the one that leaves least of it ashore when none does. A carrier that lies on the shore (a wreck, a moored boat, a turtle being tended) SHALL not move. The cell it is called from, and every rule read from it, SHALL stay the same. Drawing only.

#### Scenario: Solo, the boat off a straight beach
- **GIVEN** one offline player on a beach whose last cell of water is where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** all of it is drawn on the water, and it is called from the same place
