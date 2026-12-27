# How it looks: what has a roof at the hotel (`veintiseis-palmas`, `se-te-nota`, `doblando-turno`)

![Everything beside a person, at 5x](boards/hotel_casas_cosas.png)

Design only: nothing here is in the game yet. Painter: `docs/v2/art/painters/hotel_casas.py`; it paints all of it with no arguments, always the same bytes. The ground under these buildings, the porches' floors and the lobby's tiles are in `hotel-piso.md`; the signs, the box of nails and the clothesline in `hotel-playa.md`; the rack of the caps in `hotel-turno.md`; the cook in `hotel-huesped.md`.

| Board | What it shows |
| --- | --- |
| [hotel_casas_cosas](boards/hotel_casas_cosas.png) | Every drawing at 5x. Top to bottom: the main building's front; what stands at the back of its lobby, and the rug; the four bungalows with the cord and the mirror gone, and the cord and the mirror alone; the ranchón, the buffet open and closed, the bulb off and lit, the table with 0 to 4 plates; the shed, and the booth off and lit |
| [hotel_casas_lobby](boards/hotel_casas_lobby.png) | Somebody on each of the porch's three rows, the guard below on the walk; by day also one behind the building, who opens it. Under it, at dusk and at night |
| [hotel_casas_bungalos](boards/hotel_casas_bungalos.png) | The four, left to right. Rows: with cord and mirror, and somebody at the door; both gone; dusk; night; fog |
| [hotel_casas_rancho](boards/hotel_casas_rancho.png) | Among its neighbours. By day with none to four plates, one player before the table and one under the roof; closed at dusk; at night with the bulb lit, and turned off |
| [hotel_casas_caseta](boards/hotel_casas_caseta.png) | The shed among its neighbours and the booth beside the guard: day, dusk, night |
| [hotel_casas_pantalla_dia](boards/hotel_casas_pantalla_dia.png) | A whole screen at 2x: the hotel by day, the guard passing on the walk |
| [hotel_casas_pantalla_noche](boards/hotel_casas_pantalla_noche.png) | A whole screen at 2x: the bungalows by night. He has just called somebody who ducked under the third one's roof, with the mark over them, and the prompt of the cord is up. It is the longest thing he says there |

## The drawings

Pixels of the island: cell (x, y) begins at (16x, 16y) and its middle is 8 further. "Foot" is the row it is sorted by with everybody (y-sort, z 0). Nothing here is ever flipped or moves.

| Drawing | Sheet and cell (x, y, w, h) | In the game | Top left on the island | Foot | States |
| --- | --- | --- | --- | --- | --- |
| Main building, its front: roof, two floors, tower, frieze, pillars, three lamps | `hotel_frente.png` 0, 0, 256, 150 | `structures/hotel_frente.png` | 480, 218 | 368 | 1 |
| Main building, the lobby's back wall: desk, keys, sofa, clocks, door | `hotel_fondo.png` 0, 0, 256, 38 | `structures/hotel_fondo.png` | 480, 286 | 320 | 1 |
| The rug at the door | `hotel_alfombra.png` 0, 0, 32, 14 | `decals/hotel_alfombra.png` | 600, 353 | flat, over the lobby's floor and its shade, under everybody's shadow | 1 |
| Bungalow 1, 2, 3, 4 | `hotel_bungalos.png` 0, 0, 48, 66; then x 48, 96, 144 | `structures/hotel_bungalo_1.png` to `_4.png` | 768, 254; 848, 254; 976, 398; 976, 510 | 320, 320, 464, 576: the back edge of each porch | one picture each, in reading order of the map |
| The curtain tied back with its cord | `hotel_cordon.png` 0, 0, 24, 30 | `finds/hotel_cordon.png` | its cell's middle, less (12, 38) | 7 px north of its cell's middle | there, or nothing drawn |
| The mirror | `hotel_espejo.png` 0, 0, 16, 24 | `finds/hotel_espejo.png` | its cell's middle, less (8, 32) | 7 px north of its cell's middle | there, or nothing drawn |
| Ranchón: roof and front posts | `hotel_rancho.png` 0, 0, 98, 56 | `structures/hotel_rancho.png` | 367, 233 | 286 | 1 |
| Ranchón: the two back posts | `hotel_rancho_postes.png` 0, 0, 66, 24 | `structures/hotel_rancho_postes.png` | 383, 251 | 274 | 1 |
| The buffet | `hotel_bufe.png` 0, 0, 44, 31 open; 44, 0, 44, 31 closed | `structures/hotel_bufe.png` | 418, 255 | 279 | 2 |
| The table | `hotel_mesa.png` k × 32, 0, 32, 22, with k plates | `structures/hotel_mesa.png` | 392, 263 | 279 | 5 |
| The bulb | `hotel_bombillo.png` 0, 0, 8, 8 | `structures/hotel_bombillo.png` | 416, 252 | 286, after the roof | 1; it hangs there lit or not, its light is below |
| Tool shed | `hotel_caseta.png` 0, 0, 80, 50 | `structures/hotel_caseta.png` | 208, 563 | 610 | 1 |
| The guard's booth | `hotel_garita.png` 0, 0, 24, 52 | `structures/hotel_garita.png` | 1036, 700 | 744 | 1 |

**The rows that copy them.** The sheets go to `tools/art/fixes/structures/` and these rows to `tools/art/structure_sheets.json`. Tried with these very rows in a copy: `structures.py` gives back every pixel the same, and `outline_problems` of `tools/art/check.py`, with each folder's own rule, refuses none.

```json
{"out": "structures/hotel_frente.png", "frame": [256, 150], "frames": [[{"hand": "hotel_frente.png", "rect": [0, 0, 256, 150]}]]},
{"out": "structures/hotel_fondo.png", "frame": [256, 38], "frames": [[{"hand": "hotel_fondo.png", "rect": [0, 0, 256, 38]}]]},
{"out": "structures/hotel_bungalo_1.png", "frame": [48, 66], "frames": [[{"hand": "hotel_bungalos.png", "rect": [0, 0, 48, 66]}]]},
{"out": "structures/hotel_bungalo_2.png", "frame": [48, 66], "frames": [[{"hand": "hotel_bungalos.png", "rect": [48, 0, 48, 66]}]]},
{"out": "structures/hotel_bungalo_3.png", "frame": [48, 66], "frames": [[{"hand": "hotel_bungalos.png", "rect": [96, 0, 48, 66]}]]},
{"out": "structures/hotel_bungalo_4.png", "frame": [48, 66], "frames": [[{"hand": "hotel_bungalos.png", "rect": [144, 0, 48, 66]}]]},
{"out": "structures/hotel_rancho.png", "frame": [98, 56], "frames": [[{"hand": "hotel_rancho.png", "rect": [0, 0, 98, 56]}]]},
{"out": "structures/hotel_rancho_postes.png", "frame": [66, 24], "frames": [[{"hand": "hotel_rancho_postes.png", "rect": [0, 0, 66, 24]}]]},
{"out": "structures/hotel_bufe.png", "frame": [44, 31], "frames": [[{"hand": "hotel_bufe.png", "rect": [0, 0, 44, 31]}], [{"hand": "hotel_bufe.png", "rect": [44, 0, 44, 31]}]], "loose": [{"rows": [5, 9], "colours": ["#cbdbfc"]}]},
{"out": "structures/hotel_mesa.png", "frame": [32, 22], "frames": [[{"hand": "hotel_mesa.png", "rect": [0, 0, 32, 22]}], [{"hand": "hotel_mesa.png", "rect": [32, 0, 32, 22]}], [{"hand": "hotel_mesa.png", "rect": [64, 0, 32, 22]}], [{"hand": "hotel_mesa.png", "rect": [96, 0, 32, 22]}], [{"hand": "hotel_mesa.png", "rect": [128, 0, 32, 22]}]]},
{"out": "structures/hotel_bombillo.png", "frame": [8, 8], "frames": [[{"hand": "hotel_bombillo.png", "rect": [0, 0, 8, 8]}]]},
{"out": "structures/hotel_caseta.png", "frame": [80, 50], "frames": [[{"hand": "hotel_caseta.png", "rect": [0, 0, 80, 50]}]]},
{"out": "structures/hotel_garita.png", "frame": [24, 52], "frames": [[{"hand": "hotel_garita.png", "rect": [0, 0, 24, 52]}]]},
{"out": "finds/hotel_espejo.png", "frame": [16, 24], "outline": "#000000", "frames": [[{"hand": "hotel_espejo.png", "rect": [0, 0, 16, 24]}]]},
{"out": "finds/hotel_cordon.png", "frame": [24, 30], "outline": "#000000", "frames": [[{"hand": "hotel_cordon.png", "rect": [0, 0, 24, 30]}]], "loose": [{"rows": [5, 19], "colours": ["#d9a066", "#dca68d", "#ffffff", "#9badb7"]}, {"rows": [20, 23], "colours": ["#ffffff", "#dca68d", "#2fa9c4"]}]}
```

The rug goes to `tools/art/fixes/terrain/` with `{"from": "hotel_alfombra.png", "to": "decals/hotel_alfombra.png"}` in `tools/art/terrain_tiles.json`: it is flat and has no outline. The cord and the mirror go to `game/assets/art/finds/`, the new folder of the hotel for what can be taken and is bigger than an icon: outlined in black like a pick-up, which `structures/` refuses. It has its own `License.txt` (own work), and joins the lists that check its black edge ([hotel-playa.md](hotel-playa.md) has them). Only the wall, the frame and the curtain round the cord are `loose`: they lie on the same pixels of the house.

## What is what

**The main building.** Two floors of rooms over a lobby open to the walk, a tower with the hotel's round emblem and a screen of pierced blocks, a tank and an aerial on the roof. Under the rooms runs a frieze of twenty-six little palms: five have their paint and twenty-one are pale shapes. Six rails of twelve have a towel. On one there is a towel swan. One room has no door, only the frame and its hinges, and one sees the bed, made. That is all that is wrong with it.

**The lobby.** From the left: a fern, a photo of this same beach, the staff's door with its round window, the desk with its bell and its open book under twenty-six pigeonholes, three of them empty, three clocks that say the same hour, a sofa with a towel on it, a fern. The rack of the caps stands at (33, 21) under the only lamp that works. The second lamp is whole and out, the third is a wire. The pillars are 5 px wide and stand on the edges between cells, so none is ever over somebody's face. The rug lies in the middle of what the program's board leaves free of the door, with floor all round it.

**The four bungalows** are one house. White, a roof of turquoise tiles, a number on the door, a window whose curtain is tied back with a cord.

| | Door | At its right | Taken there |
| --- | --- | --- | --- |
| 1, porch (48..50, 20) | 1 | a rocking chair with a striped cushion | the cord (49, 20) |
| 2, porch (53..55, 20) | 2, with a moon on a card on the knob and flip-flops before it | a straw hat on its nail | the cord (54, 20) |
| 3, porch (61..63, 29) | none: a dark room, the bed made, a towel swan waiting on it | the mirror (63, 29) | the cord (62, 29) and the mirror |
| 4, porch (61..63, 36) | 4 | a cooler that drips into a bucket | the cord (62, 36) |

The house itself is painted with the thing already gone: the rod off its hook and half the curtain out over the sill, a pale oval and a nail where the mirror was. What can be taken is a picture laid over it. So a taken thing needs nothing drawn, and a house nobody has touched needs nothing else. The cord's picture covers all of the fallen curtain, down to the tip that hangs under the sill: the few pixels of coral and turquoise under the sill are the house's own.

**The ranchón.** Leaves on four posts, each with a turquoise band. Under it the table, with a checked oilcloth, and the buffet: five trays, rice that steams in the middle one and a card in each of the others, its lid folded down in front. Closed, the lid is one long white dome. The three grapefruit of `f` are the game's own `items/toronja.png` with its shadow and its raise, all drawn 6 px west of the middle of their cells: on the middle, the front post cuts the third one in half.

**The shed.** A white hut with a turquoise plank door and a low roof over a shelf of paint: turquoise, white, coral, all shut. Its two roofs are bare corrugated tin, and only their front edge is the hotel's turquoise. At its left, by size: broom, rake, broom, broom. The nails lie before the shelf. The workbench stands 8 px higher in the game than on the boards and hides the lower shelf, with its coil and its box; the pots over it and the nails are seen.

**The booth.** One window, his thermos on the sill, a stool with the newspaper folded on it. It stands on a cell of paved ground at the road's edge, with the road's stones showing under it, and hides the arch's right post but for its top, as if the arch leaned on it. Its roof is flat: the star that hangs from the arch, over its left corner, has to be seen hanging from there.

## What opens, and feet

Over 40 px tall, so they open round whoever stands behind (`game/scenes/art/see_through.gd`): the front, the bungalows, the ranchón's roof, the shed and the booth, each from its own foot above. The lobby's back wall, the buffet, the table and the back posts are lower and never open.

- **Behind the main building** one stands on row 16 or further north, and is seen through the rooms.
- **On the porch's front row** (22) a pillar opens round whoever stands right behind it.
- **The cook** has her feet at (440, 277): her body is behind her counter (279) and before the back posts (274), her head before the counter. The roof is open round her all day, 8 px higher than round anybody else, so that her cap is seen (`hotel-huesped.md`). Nobody else stands behind the ranchón: the chambermaid folds at (20, 15), clear of it.
- **Whoever stands under the ranchón**, on row 17, has their feet at y 280: before the table, the buffet and the back posts, under the roof, whose leaves end at y 255, where their hair begins. Nothing covers them but a front post at each end.
- **The shed is low** (its top is y 563) because an umbrella and a lounge chair stand on row 36, right behind it: its brooms end just under the chair's towel and its hut a pixel short of the umbrella's hole. Taller or further east it would have a hole in it all day.
- **A look opens only its own drawing** and one pixel round it, never its whole cell of the sheet: its `picture_rect` is the box of what is drawn. Those of the things that lie on the sand are in `hotel-playa.md`; of the two here, round the middle of their cell, the cord's is (-4, -33, 13, 19) and the mirror's (-5, -30, 11, 13). So the buildings stay whole. Nothing opens the shed. The buffet's sign at (29, 17) stands in the gap between the ranchón and the main building and touches neither, once `IslandSign` has a `picture_rect` too, the box of what is drawn in its look: `SeeThrough` takes a sign's whole 32×38 cell, and the main building's left edge would be cut from y 250 to 281 all day. The two jugs of row 15 take five pixels off the end of the ranchón's roof and, beside the second one, draw the main building's left edge a pixel further in, until they are taken. The cord and the mirror open nothing, because their house stands behind them.

## Night

Nobody sleeps here: no room and no bungalow has a light. Three small ones, all `WindowLights`, each a child of the picture it lights. "Panes" and "pool" are from that picture's origin (its foot, the middle of its width).

| | Glass | Panes | Pool at | Pool | Lit |
| --- | --- | --- | --- | --- | --- |
| The lobby's lamp | `#cbdbfc` | -68, -74, 9, 5 | -64, -40 | 2.0 tiles | as a house's window |
| The booth's window | `#3f3f74` | -6, -28, 11, 10 | 0, -16 | 1.5 tiles | the same |
| The buffet's bulb | `#cbdbfc` | -2, -31, 3, 3 | 0, -18 | 2.0 tiles | the same, until "Apagar la luz": then its `WindowLights` is hidden and the bulb stays, dull. At six the next evening it is lit again, by the hotel's state on every peer |

None of them is a `LightSpot`: nobody is seen, found, warmed or kept safe by them.

## What the code has to give

1. **One small decor scene for a building of several pictures.** `DecorLook.scene` with a script that has `stand_on(layout)`: its root sorts its children (`y_sort_enabled`), draws nothing itself (`self_modulate` clear; `DecorView` gives it the look's `texture`, which must not be empty) and calls `SeeThrough.over` on each child sprite. Positions from the middle of the cell it hangs on; `offset` is the sprite's, `centered` off. A shadow of such a scene (the arch's, the thatched umbrella's) is a `shadow.tscn` inside the scene, a child of the sprite it belongs to, and not the look's `foot`: that one is sorted among the children by its own row, and lies over a post that stands a pixel further north:

   | Hung on | Child | Position | Offset |
   | --- | --- | --- | --- |
   | `M` (30, 17) | `hotel_fondo` | 120, 40 | -128, -34 |
   | | `hotel_frente`, with the lamp's `WindowLights` | 120, 88 | -128, -150 |
   | | `hotel_alfombra`, `z_index` -9: over the decals (-10), under the shadows (-1) | 0, 0 | 112, 73 |
   | `q` (23, 17) | `hotel_rancho_postes` | 40, -6 | -33, -23 |
   | | `hotel_bufe` | 64, -1 | -22, -24 |
   | | `hotel_mesa` | 32, -1 | -16, -16 |
   | | `hotel_rancho` | 40, 6 | -49, -53 |
   | | `hotel_bombillo`, last, with its `WindowLights` | 44, 6 | -4, -34 |
   | `s` (15, 38) | `hotel_caseta` | 2, -6 | -42, -47 |

2. **The booth** is a plain look of `G` (65, 46) with `offset` (0, 8), whose scene is a sprite with a `WindowLights`.
3. **The bungalows** are one scene with `village_house.gd` and the four pictures as its `coats`, for `shelter_glyphs` "Hrm"; `SandbarIsland` already gives each block its own, in this order. No new code.
4. **`hut_shade`** true for the variant in `shelter_art.tres`: the lobby, the porches, the ranchón and the shed are in shade by the game's own decal. It is darkest at the back of a roof and gone at its front edge. The boards paint it flat: in the game a bungalow's porch, one cell deep, is almost as light as the walk, and before the buffet there is no shade to be seen.
5. **A look that hangs on a wall is sorted 7 px north of its cell**, with its picture 7 px lower than that (offsets -12, -31 and -8, -25), or it is drawn over whoever takes it.
6. **The buffet's own states**: open while it serves, closed otherwise; plates 0 to 4 as they are left and cleared; the bulb's light hidden or not.
7. **The cord and the mirror have no shadow of the game's and no raise**, as every pick-up with a picture of its own: what they need is in the picture.
8. **The grapefruit's look has no picture, only an `offset`, (-6, 0)**: with no picture the pick-up keeps its icon, its shadow and its raise, and the offset moves the three together (its `Look` node). Its cell, its press and its prompt stay where they are.

## Where the prompts stand

The counter's (a plate, ice, coffee, the light) and the table's go under the point, their top 8 px under it: over it they cover the cook's face and what is being served. The rack's too, 8 px under, or it covers the low cap. The cord's and the mirror's are where the game puts any other: over the cell, and under the feet of whoever stands on it.

## What each change builds

`veintiseis-palmas` builds all of this page. Until `se-te-nota` the buffet is always closed (cell 1), its table has no plate and nobody stands behind it; the open buffet and the plates come with the cook. Until `doblando-turno` nothing hangs under the lobby's lamp (the rack is of that change), and nobody turns the buffet's bulb off.

## Easy to undo by mistake

- **The house is painted without its cord**, not with it. The other way round, a taken cord would have to be painted out, over a curtain.
- **Lamps are one flat colour of glass.** `WindowLights` lights only the pixels that are exactly its glass: shading on a globe stays grey when it is lit.
- **The front is two pictures.** In one, whoever is in the lobby is before the pillars or behind the desk.
- **The back posts are a picture of their own.** With the roof, one of them runs down the cook's face.
- **The ranchón's roof is low, and not by neglect.** Its ridge (y 235) is under the hems of the clothesline and its leaves end over the hair of whoever is under it. Lower, it hides their faces and the cook's; higher, it hides the sheets and the swan between them.
- **The buffet's and the table's foot is 279**, not their lowest pixel: whoever stands on row 17 (280) is before them, and so are the grapefruit.
- **The frieze has exactly twenty-six palms, and the wall twenty-six pigeonholes.** Somebody will count them.
- **The clocks agree.** Three hours for three cities is any hotel; one hour three times is this one.
- **No three bands on a towel that make a flag**, and no player's colour on more than one.
- **The cord goes round the curtain**, two coral turns at half its height, and only its tassel hangs: a cream collar and coral strands of three lengths, 3 px wide and with no line of their own. Wider and black-edged it is a glove or some chillies; hung straight from the rod over a round tassel, a guitar.
- **White walls, dark edges.** The edge is `#222034`, never black: black is for people and for what can be taken.
- **The shed's roofs are bare tin.** In turquoise, the back of the lounge chair behind it, that is turquoise too, grows out of the roof.
- **It is not the resort of island 5** (`hotel_shell`): no crack, no stain, no board over a window. What is missing here is paint, a door and a bulb.

## What of the spec it answers

`art-pass`, "The hotel's pictures": the main building with its porch, which opens; the bungalow; the ranchón; the shed; the booth; the curtain cord and its empty place. And of `se-te-nota` and `doblando-turno`: the buffet with its table in every state, and the light that can be turned off.

## Decided here

- **Twenty-six of everything**: palms on the frieze, keys behind the desk. Five palms with paint, as there are five in the ground.
- **A cord there is a tidy curtain; a cord gone is a rod off its hook**, so an empty window is told from a full one across the porch, at night too.
- **The mirror leaves a pale oval**, because the wall behind it kept its colour.
- **The four bungalows differ by one thing at the right of the window**, which is also how a party says which one: the rocking chair, the hat, the mirror, the bucket.
- **The third has no door and no lamp**, and is the tidiest of the four.
- **The working lamp is the one over the rack**, so the caps can be found at night.
- **The bulb hangs between the table and the buffet**, clear of the cook and her ladle, and lights both.
- **The buffet's lid is painted down in front when open**, so that nothing stands between the player and the cook.
- **The booth has no door**: he has never needed to shut it.
