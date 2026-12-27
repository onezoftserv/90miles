# The hotel's ground: the paving, the causeway, the pool, the stage and the arch

![The whole hotel, by day, at its real size](boards/hotel_isla.png)
![Everything of this page beside a person](boards/hotel_piso_cosas.png)

Row 1: the loudspeaker, the microphone, the stage by day, the stage with the show on. Row 2: the arch's two pictures apart, and together with somebody under it. Row 3: the pool by day, and its basin lit. Row 4: the lobby's floor, the paving's two looks.

![The paving on beach, dune, meadow, rock, shallows and deep: by day, at dusk, at night and in fog](boards/hotel_piso_suelos.png)
![The pool by day, at dusk and at night](boards/hotel_piso_piscina.png)
![The road from the arch to the stop, by day and at night](boards/hotel_piso_pedraplen.png)

Whole screens, and the moment each is for:

![By day: the pool with its guests, and the stage with nobody on it](boards/hotel_piso_pantalla_dia.png)
![Nine at night: the show begins, with the longest line of the singer](boards/hotel_piso_pantalla_show.png)
![Dusk: somebody comes back from the stop and goes in under the arch](boards/hotel_piso_pantalla_arco.png)
![Half past three in the morning: the guard has walked somebody to the stop and says goodbye](boards/hotel_piso_pantalla_parada.png)

Painter: `python3 -I docs/v2/art/painters/hotel_piso.py`. It stops if a colour or an outline breaks the rules, or if one of the 270 paved cells of the map has no tile in the sheets. With `sheets`, `screens` or a board's name it paints only that. Its boards show what all six painters of the hotel draw, so it runs after the other five.

## The drawings

Points are island px (cell × 16). "Point" is where the picture's node stands and the row it is sorted by; "in the cell" is where that point lies in the picture. Nothing here is ever flipped: the light comes from the top left.

| What | Sheet and cell (x, y, w, h) | Becomes | Point, and in the cell | Frames | Over and under |
| --- | --- | --- | --- | --- | --- |
| The paving, two looks | `suelo_pavimento_fills.png`: 0, 0, 64, 64 and 0, 64, 64, 64 | column 15 of `terrain/fills.png` | laid by the world's position | 1 | |
| Its tiles by corner mask | `suelo_pavimento_plain.png`, 256×16, mask m at column m | row 10 of `terrain/plain.png` | the cell | 1 | layer `Plain`, z -27 |
| The same on shore cells | `suelo_pavimento_shore.png`, 256×256, sand mask s at column s, own mask d at row d | rows 160 to 175 of `terrain/plain_shore.png` | the cell | 1 | the same |
| Its thin pieces | `suelo_pavimento_thin.png`, 496×256, piece k of `THINS` at column k, sand mask s at row s | `terrain/paved_thin.png` | the cell | 1 | the same |
| What those four are cut from | `suelo_pavimento_tiles.png`, 64×192: the 16 masks, then the 31 thin pieces, four a row | `tools/art/fixes/terrain/paved.png` | | | |
| The causeway's stones and foam | `pedraplen.png`, 128×256: frame f at column f, the paved sides (N 1, E 2, S 4, W 8) at row | `sea/pedraplen.png` | the **water** cell beside the paving | 8, 6 a second, with the sea's foam | layer `Shore`, z -26 |
| The pool with its edge | `hotel_piscina.png`, row 0: k × 160, 0, 160, 80 | `terrain/hotel_piscina.png` | top left at 184, 296 | 4, 0.4 s each | flat, z -24: over the paving, under every shadow and everybody |
| Its basin lit | the same, row 1: k × 160, 80, 160, 80 | the same | the same | the same 4, in step | over row 0, unshaded, at night |
| The lobby's floor | `hotel_lobby.png`, 256×45 | `terrain/hotel_lobby.png` | top left at 480, 320 | 1 | flat, z -24, under the roof's shade |
| The stage | `hotel_tarima.png`, 64×32 | `terrain/hotel_tarima.png` | top left at 368, 336 | 1 | flat, z -24 |
| The masts and the string, bulbs off | `hotel_bombillos.png`: 0, 0, 72, 44 | `structures/hotel_bombillos.png` | 400, 338; in the cell 36, 42 | 1 | sorted: the trio stands in front |
| The lit glass alone | the same: 72, 0, 72, 44 and 144, 0, 72, 44 | the same | the same | 2, 0.5 s each | over the string, unshaded, while the show is on |
| The loudspeaker, with its palm-leaf hat | `hotel_altavoz.png`, 30×42 | `structures/hotel_altavoz.png` | the middle of (22, 20): 360, 328; in the cell 22, 36 | 1 | sorted; the game's `shadow_12x7` with its middle at 358, 332 |
| The microphone | `hotel_microfono.png`, 9×18 | `structures/hotel_microfono.png` | 400, 363; in the cell 4, 17 | 1 | sorted: beside the singer, who has a hand on it, and in front of the trio |
| The arch's two posts | `hotel_arco.png`: 0, 0, 74, 78 | `structures/hotel_arco.png` | 1016, 732; in the cell 37, 76 | 1 | sorted by 732; the game's `shadow_12x7` under the left post, its middle at 984, 731 |
| The arch's top | the same: 74, 0, 74, 78 | the same | the same | 1 | z 1, over everybody who walks under it |

The stop is the game's own `structures/parada.png` (76×64), the five palms are the game's own palms and the arrow post is the game's own `rumbo_post.png`. None of them is painted again.

**Over 40 px tall**, so they open round whoever stands behind (`game/scenes/art/see_through.gd`): the arch (both pictures, one point: 732), the string, the loudspeaker, the palms and the stop. The boards open them as the game does.

**The rows that copy them.** Tried in a scratch folder: every pixel comes back the same. For `tools/art/structure_sheets.json`, with the four sheets in `tools/art/fixes/structures/`:

```json
{"out": "structures/hotel_altavoz.png", "frame": [30, 42], "outline": "#323c39",
 "frames": [[{"hand": "hotel_altavoz.png", "rect": [0, 0, 30, 42]}]]},
{"out": "structures/hotel_microfono.png", "frame": [9, 18], "outline": "#323c39",
 "frames": [[{"hand": "hotel_microfono.png", "rect": [0, 0, 9, 18]}]]},
{"out": "structures/hotel_arco.png", "frame": [74, 78], "outline": "#222034",
 "frames": [[{"hand": "hotel_arco.png", "rect": [0, 0, 74, 78]}], [{"hand": "hotel_arco.png", "rect": [74, 0, 74, 78]}]]},
{"out": "structures/hotel_bombillos.png", "frame": [72, 44], "outline": "#222034",
 "frames": [[{"hand": "hotel_bombillos.png", "rect": [0, 0, 72, 44]}], [{"hand": "hotel_bombillos.png", "rect": [72, 0, 72, 44]}],
            [{"hand": "hotel_bombillos.png", "rect": [144, 0, 72, 44]}]],
 "loose": [{"rows": [7, 12], "colours": ["#5fcde4", "#99e550", "#d77bba", "#d95763", "#df7126", "#fbf236", "#ffffff",
            "#9badb7", "#ac3232", "#8a6f30", "#4a85a8", "#37946e", "#b57251", "#76428a"]}]}
```

And in the `copies` of `tools/art/terrain_tiles.json`, with the sheets in `tools/art/fixes/terrain/`:

```json
{"from": "hotel_piscina.png", "to": "terrain/hotel_piscina.png"},
{"from": "hotel_lobby.png", "to": "terrain/hotel_lobby.png"},
{"from": "hotel_tarima.png", "to": "terrain/hotel_tarima.png"},
{"from": "pedraplen.png", "to": "sea/pedraplen.png"}
```

## The paving

**What it is.** Slabs of pale concrete a metre wide, with a bit of coral or shell in them, and joints that are broken lines. Its second look, laid by the ground shader in broad patches as every ground's is, has sand blown over it and one cracked slab. Round it goes a kerb: whitewashed stones on all four sides, in shade to the north and west, with a dark foot to the south and east. Some stones have lost their whitewash.

**Its edge is the cell's own edge.** The other plain grounds stop half a cell short of what they meet and round it off. This one was laid with a string: every tile fills its cell to the last pixel, and only the sides with no more paving get a kerb. A corner mask and its links together say which sides those are, so the 16 masks and the 31 thin pieces are all it needs, on every ground alike. The map uses 13 of the masks and 14 of the thin pieces; the others are there for the next island that has paving.

**Told by day, at dusk, at night and in fog.** From sand by its grey and its white line; from rock (grey too) by the same line, the straight edge and the square joints; in the dark by the kerb, the lightest line on the ground inside the player's 38 px.

**In the sea it is a causeway.** The stones are drawn on the water cell, not on the paved one, so the road is as wide in the water as on land. To the south of the slab one sees its whole side, five rows of dark stones; to the east a sliver in shade; to the north and west only foam. A water cell takes the row of all the paved sides it touches. The guard's booth has one slab of its own beside the road, cell (65, 46), with the kerb round it and the stones under it: that is its floor.

**Under a roof** it is the same paving in the shade that roofs lay (`decals/shade.png`): the four porches of the bungalows. The lobby has tiles of its own over it, with a turquoise border, so that the hotel's door is told from its walk.

## The pool

Glyph `p`, 9×4 cells. The picture covers the rim's inner half too, so the water's edge is half a cell inside the paving, as a pool's is: a white lip, a row of turquoise tiles, a white line. Under the north lip one sees the wall, 13 px of tiles with a dark line, and the ladder goes down it. Round steps in the south-east corner.

- **Its water is not the sea's**: lighter, with the tiles of the bottom seen through it and a net of light that sways in four frames. No waves, no foam.
- **Whoever swims** is cut at the water line by the game, as in any shallows. Nothing else is needed.
- **At night** the basin's second row goes over the first, unshaded: two lamps in the north wall, one under each half, and the light they throw. On the wall between them there is a spot they do not reach. Nothing shines past the edge but a dim band on the rim.

## The stage and the show

**The stage is ground**: 4×2 cells (23 to 26, 21 and 22) that anybody walks over with no step. Boards with a turquoise edge and a varnish worn pale round the microphone.

**The masts** stand at its back corners, behind the trio. Seven sockets and six bulbs: the fifth is empty. By day, at dusk and whenever there is no show, the glass is dull. From nine to midnight the lit glass goes over it, and its two frames take turns so that every other bulb is a little stronger. With "Reducir destellos" the first lit frame stays.

**The microphone** never leaves its stand and its stand never leaves the stage. Somebody gave **the loudspeaker** a palm-leaf hat against the rain, and nobody has taken it off.

**The singer's words hang 66 px over her point** (390, 360): over the string. Any lower and they cover the bulbs and the trio's faces.

## The arch

White and turquoise with a faded coral trim, over the road's three cells. On the white, a palm, the number 26 and a palm: the second has come off, and its pale shape and five screw holes are left. On the turquoise, five stars; the fifth has swung down on its one nail and hangs half under the board, clear of the post and of the booth's roof, with its pale shape above it.

The left post stands on the paving, a pixel over the kerb. The guard's booth stands in front of the right-hand one and hides all but its top. Whoever walks through passes in front of the posts or behind them by their own row, and always under the top.

**It carries its own words.** It is one decor scene of two pictures (made as the buildings' of `hotel-casas.md`), hung on the glyph `A` (61, 46), with `carries_words` on and both pictures at (32, -12) from that cell's middle, which is the point of the table. The sign on `A` has no `look` of its own, so the game draws no board: whoever stands on that cell, at the left post, or beside it, reads the arch.

## The stop

`parada.png` stands on the yard with its foot at 1016, 1088, the south edge of row 67, which leaves the guard and the four he may bring two clear rows in front of the bench. The game draws that picture 8 px under its cell's middle, so it hangs on **(63, 67)**, the glyph `t`.

Its signpost is part of the picture, over cell (65, 67), the glyph `Z`. That sign has no `look` of its own either, and the stop has `carries_words` in the game already, so no board is drawn and its words are read at the stop's own cell, (63, 67), in front of the bench.

The shelter stands across the end of the road, so whoever walks from the yard to the road passes behind it, and it opens round them.

## The lights

| Light | How | Numbers | When |
| --- | --- | --- | --- |
| The pool | row 1 of its sheet, unshaded, and ten circles of the night (`NightDarkness`, group `night_glints`); no light of its own on the ground | radius 42 at x 212, 238, 264, 290, 316 on y 328 and y 344 | while the windows of a house are lit |
| The bulbs | the lit glass, unshaded; two circles of the night; one `PointLight2D` as a window's (energy 0.75, `#df7126`) | circles of radius 72 at 384, 350 and 416, 350; the light 72 at 400, 350 | while the show is on |

The stage's light holds the trio, the string and the whole front row of whoever dances, at its full brightness, and ends at the ranchón's foot. So where the guard's own circle ends, beside it, nobody is cut in two.

All of them stay still, and the night's three steps soften their edges. The night takes 32 circles at most: these are 12, and the players', the guard's, the booth's, the lobby's and the buffet's come on top.

## What the code has to give

- **`PAVED`, terrain 18.** In `terrain_art.tres`: `layer_of` 18: `Plain`; `plain_row` 18: 10; `plain_thin_sources` 18: 19, with source 19 of `terrain_tiles.tres` on `paved_thin.png`. `fills.png` gains column 15 and `fill_keys.png` a sixteenth texel, `#5b6ee1`, which no terrain sheet uses. The shader counts the keys by itself.
- **`tools/art/terrain.py`** has to take a plain row whose tiles are drawn and not cut: `{"id": "paved", "thin": true, "drawn": "paved.png"}`. It lays the 16 masks along the row, repeats mask d on every sand mask of the shore sheet, and piece k on every sand mask of the thin sheet. The four sheets here are what must come out, but for column 15 of the shore sheet, the whole sand: there the game takes the tile of `plain.png`, and its tests want that column empty. Row 0 of `pedraplen.png`, a cell with no paving beside it, is empty and gets no tile. `tools/art/ground.py` takes the fill: the painter's `paving()`, with its `FOSSILS`, as one more ground called `paved`, in the list of fills, with the key `U` in `FILL_KEYS` and in the list of the plain rows.
- **The foam.** A paved cell takes no foam (`ShoreRule.foam_tile`). A water cell with paving on any side takes source 2 of `sea/shore_tiles.tres`, `pedraplen.png`, at column 0 and the row of its paved sides, and has its phase in `SeaMask.phase_bytes` like a shore cell. Not in still water (`ShoreRule.still_water`): that is the pool.
- **Dune and rock run up to the kerb.** The game stops every ground half a cell from any other, with sand between. A row of dune one cell wide, as the ones before the stage, round the pool and along the walk, comes out as a string of round humps with a tuft on each, and the rock beside the road as a capsule. So in `TerrainArt._counts`, right after its question about water, a paved cell counts as more of the same ground for whoever is not paved, on every layer but the scrub's: `if layer != BRUSH and kind == DataEnums.Terrain.PAVED and own != DataEnums.Terrain.PAVED: return true`. The scrub is left out because a hedge cut flat at the kerb is a green box. No other island has paving, so none changes.
- **`HotelGround`** (`scenes/levels/hotel_ground.gd`), which `sandbar_island.gd` furnishes for this variant only, on every peer, in the first pull request. It lays the pool with its light, the lobby's floor, the stage, the string with its bulbs off and the microphone, at the points of the table. `DecorView` cannot: it lays every flat look at z -9, and three of these want -24. `HotelView`, in the second pull request, adds the lit glass, the stage's lights and the people.
- **Three hang on the map.** The arch on `A` and the stop on `t`, because the words of a sign need a thing on a cell. The loudspeaker on its place `altavoz`, (22, 20), which `IslandLayout` puts among the decor by itself: a `DecorLook` of that name, upright, `offset` (-7, 6), `foot` `shadow_12x7` at (-2, 4). `HotelGround` does not lay it again.
- **The arrow post** at the place `flecha`, (18, 40): `RumboKeeper` reads that cell from the layout's `poi_cells` when it names one. On (18, 42), where it would stand by itself, and on (18, 41) the thatched umbrella covers part of its board.
- **Nothing on the paving**: no growth, no dressing, no prints in the sand.

## Easy to undo by mistake

- **The kerb is what tells the walk from the rock.** Without the white line they are two greys.
- **The paving stays quieter than people.** A darker joint or one more fossil a slab, and sixty slabs in a row are a grid.
- **The stones belong to the water cell.** On the paved cell the walk would get narrower wherever it touches the sea, and jump.
- **The pool's glints end on the rim.** A wider circle lights the walk, and then the guard's lantern is not the only light on it.
- **The bulbs' light goes out in steps and stays where it is.** The one with a clear round edge, that moves, is the guard's.
- **The empty socket, the bare stones, the palm that is gone and the star on one nail are meant.** One in each group, never two.
- **The stage's light is wider than the stage.** Any smaller, and the guard's clear edge falls on whoever dances.
- **The star hangs over bare rock.** The booth has nothing on its roof, and the post is a pixel clear of it, or it is a star that stands on a booth.
- **The arch says it with a picture and a number.** No words on it: they are read in a window.

## What of the spec it answers

`art-pass`, "The hotel's pictures": the paved ground and its edges; the pool with its rim and its lit water; the arch; the stage with its string of bulbs and its microphone; the loudspeaker; the stop that is there already; told from what stands beside it by day, at dusk and at night; nothing that is a real hotel's. It changes nothing of the simulation, and it is the same with exactly 1 player.

Built in a scratch copy with the map of `map.md`, it shows in the game what the boards show, but for these:

- The boards' ground is a photograph taken before dune and rock ran up to the kerb: here and there it has a strip of sand beside the paving that the game does not.
- At the two ends of the stones along the bay the sand's round corner may leave a few pixels of water between it and the first stone.
- The three cells of water that the paving shuts in behind the arch, (60, 43), (60, 44) and (61, 44), are still water by the game's rule, so the kerb there has neither stones nor foam.
- The light of the bulbs, and those of the lamps in [hotel-casas.md](hotel-casas.md), fall on the ground a step pinker than on the boards.

## Decided here

- **The pool is lit all night**, show or no show: it is what one finds the way by in the dark, and whoever swims in it is seen from far.
- **The stage has a string and no lamps**, and at dusk it is still off.
- **A second palm on the arch, gone.** The sign promises twenty-six and there are five in the ground; the arch begins the joke at the door.
- **The palms** stand where nothing one reads, takes or watches is under their crowns, each with the look the game picks from its cell: (14, 15) north of the pool, (9, 30) above the lifeguard, (31, 14) and (51, 17) behind the main building and the first two bungalows with their crowns over the roofs, and (66, 43) on the rock behind the booth, clear of it and of the arch, on the small bed of sand the game lays under a palm that stands on rock.
- **The booth stands on paving**, not on the rock beside it, or half of its wall is in open water.
