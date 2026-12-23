# How it looks: the raft for sale (`se-vende-balsa`)

![A person for size, the raft on its side, the same with the clerk's chain, the sign, the man, and the man with the sign folded](boards/venta_cosas.png)

Design only: nothing here is in the game yet. Painter: `docs/v2/art/painters/venta.py`. Spec: `openspec/changes/se-vende-balsa/`.

`python3 -I docs/v2/art/painters/venta.py` paints all of it, with what [y-la-balsa-otra-vez](y-la-balsa-otra-vez.md) needs too. A board's name after it (`sale`, `sale_places`, `sale_screens`) paints the sheets and that board alone.

| Board | What it shows |
| --- | --- |
| [venta_cosas](boards/venta_cosas.png) | Everything at 5x, beside a person |
| [venta_horas](boards/venta_horas.png) | The raft as it lies on its site, and the same raft for sale, by day, at night and in fog |
| [venta_islas](boards/venta_islas.png) | The four places on a mangrove with one player, on a rocky key with four, mirrored and with the chain, and at the lighthouse with nine people |
| [venta_pantalla_dia](boards/venta_pantalla_dia.png) | Whole screen at 2x on the reef: his longest call and the prompt, both up |
| [venta_pantalla_noche](boards/venta_pantalla_noche.png) | The same at night, with the chain and his lamp |

## The drawings

"Place" is the middle of a cell, or the line between two. What stands has the bottom row of its picture 4 px under its place, as set pieces have: 5 px from the place to the picture's lower edge (`SetPiecePeople.FOOT_PX`).

| Drawing | Sheet and cell (x, y, w, h) | Anchor | Frames | Over and under | Side |
| --- | --- | --- | --- | --- | --- |
| The raft on its side | `balsa_en_venta.png` (0, 0, 56, 64) | Its place is the middle of the line between its two cells. Top left at (-28, -59); its lowest pixel is 2 px under the place | 1 | y-sorted with people, z 0; `SeeThrough.over`, `foot_px` 0 | never flipped |
| The clerk's chain round it | `balsa_en_venta.png` (56, 0, 56, 64) | The raft's own corner | 1 | right after the raft, at its z and its sort: a child of its sprite, so what opens the raft opens it | never flipped |
| Its shadow | the game's `shadow_64x12.png` | Top left at (-31, -5) from the raft's place: 4 px of it show under the foot | 1 | on the ground, with the other shadows | never flipped |
| The sign, up | `cartel_venta.png` (0, 0, 26, 39) | Top left at (-13, -34) | 1 | y-sorted, z 0. Under 40 px, so `SeeThrough` leaves it alone | never flipped |
| Its shadow | the game's `shadow_12x7.png` | as under any post | 1 | on the ground | never flipped |
| The sign, folded over its stick | `cartel_venta.png` (26, 27, 26, 12) | That small region is the icon of `BalseroMate.walk`, drawn from its middle | 1 | over his hands | never flipped |
| The man | look `el_vendedor` ([y-la-balsa](y-la-balsa.md)) | as everybody | the game's own; `idle_down` while he sells | as everybody | as everybody |
| His lamp | `farol.png` (0, 0, 8, 12) out, (8, 0, 8, 12) lit ([el-amarillo](el-amarillo.md)) | Top left at (-4, -3) from a point 16 px from his place, on the sign's side | 1 each | y-sorted by its foot; the lit one unshaded | never flipped |

### How they get into the game

- **`balsa_en_venta`, `cartel_venta`**: copy them to `tools/art/fixes/structures/` and add these rows to `tools/art/structure_sheets.json`. Tried with these very rows: the pixels stay the same.

```json
{"out": "structures/balsa_en_venta.png", "frame": [56, 64], "frames": [[{"hand": "balsa_en_venta.png", "rect": [0, 0, 56, 64]}], [{"hand": "balsa_en_venta.png", "rect": [56, 0, 56, 64]}]]},
{"out": "structures/cartel_venta.png", "frame": [26, 39], "frames": [[{"hand": "cartel_venta.png", "rect": [0, 0, 26, 39]}], [{"hand": "cartel_venta.png", "rect": [26, 0, 26, 39]}]]}
```

- **What names them.** `data/balsa_en_venta_frames.tres` goes to `game/assets/art/structures/` as it is: `raft`, `chain` and `folded`, one frame each, for the scene of the sale and for his icon. The sign that stands is a sign look: the lines of `data/cartel_venta.txt` go into `structure_art.tres` there.
- **The man, the lamp and the chain's own sheet** come in with `y-la-balsa` and `el-amarillo`. If `el-amarillo` is not in the game yet, copy the lamp by the row on its page.
- All of it is our own work: say so in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/structures/`.

## Where the four stand

From the man's place, with the raft to the west. Mirror every number across him for a raft to the east; no picture is flipped.

| | Cells, from his (column, row) | Its place, in px | What its picture covers |
| --- | --- | --- | --- |
| Man | (0, 0) | (0, 0) | x -11 to 9, y -26 to 3 |
| Raft | (-3, 1) and (-2, 1) | (-40, 16) | x -67 to -13, y -43 to 18 |
| Sign | (2, 0) | (32, 0) | x 21 to 42, y -34 to 4 |
| Lamp | none | (16, 4) | x 13 to 19, y -3 to 8 |
| Whoever talks to him | (0, 1) | (0, 16) | his clothes; his face and his hat stay clear |
| His words | | tail at (0, -30) | from -33 upwards |
| The prompt | | top edge at (0, 30) | downwards |

**Which side.** The raft goes on the side where its two cells are free, west first. If the row under his has no room on either side, it may stand on his own row, (-3, 0) and (-2, 0): everything is still clear but its top, which goes behind his words while he speaks. If there is no room at all he stands with his sign alone and says that it is round the back.

**His words and the prompt.** One row lower than he, the raft keeps clear of both: a call of three rows, 143 px wide, covers the top of its two upper tubes and nothing else, and the prompt begins 12 px under its foot. The prompt is a working one that never moves off a body, as at the clerk's windows.

**When he is paid**, in one frame: the raft on its side and its chain go, the raft lies on its site as it is drawn there, and the sign goes from the ground into his hands. He walks off with it and his lamp goes with him.

**His lamp** is out by day and lit from the same share of dark as a house's windows (`WindowLights.LIT_FROM`). Its circle in the night is 72 px, its middle 8 px from him towards the raft and 8 px up: the man, the lock and the coins are in full light, the far ends of the raft and of the sign a step or two darker. Its pool of light has the same middle and 60 px, with the rings, the energy and the colour of the lantern of `el-amarillo`. Drawing only: nobody is found, warmed or kept safe by it.

## What the code has to give

1. **The words 30 px over his place and the prompt's top edge 30 px under it**, by the field that `y-la-balsa` gives a speaker and a target. At the sale by the raft of `y-la-balsa` his prompt stays over him; here it goes under, because it is his own point and not the raft's.
2. **The raft on its side is a node of the scene and not a `Raft`**: a `Sprite2D` with `raft`, its chain as a child with `chain`, two solid cells.
3. **`SeeThrough.over` on it**, with its origin at its place and `foot_px` 0. It opens for whoever is more than 7 px behind its foot.
4. **The folded sign as his icon** when he leaves: `folded`, for `BalseroMate.walk`.
5. **The lamp's small node** of `el-amarillo`, with this circle.
6. **The sign look `cartel_venta`**, with the words of `lines.md`.

## Easy to undo by mistake

- **It stands on its short end.** On its long side it is six tiles wide. Two tiles wide and two people high is what fits a beach, and it is how somebody would show it: what is under it is what a buyer looks at.
- **It leans to the east on two sticks, and the sticks show.** Without them it is a wall or a cupboard.
- **The turquoise door, the four tubes, the blue drum over the orange one and the orange patch are the raft's own.** They say that it is this party's raft. New colours would make it another.
- **The lower tubes have dark holes with nothing blue in them.** With the drum showing through they were two eyes.
- **No sail, no awning and no box on it, whatever is fitted.** The sign's words name one; a picture that lacked it would be the seller's lie, and nobody would know whose.
- **The weed, the barnacles and the rust are in the lower half.** It came out of the water an hour ago; he says so.
- **The sign's raft has a sail, whatever yours has.** It is a sign for a raft, as a pair of scissors is for a barber.
- **The coins are round, thick and two, with a short bar in the middle.** Smooth and yellow they are lemons; with a letter they are money of somebody's.
- **The sign hangs from a cord on a stick and has a pink edge.** Felo's is a board with a painted frame and the tin's hangs from a post. It is another hand's, and it is a price tag.
- **The paper seal lies over the door and the padlock under it, between the two poles.** Lower, the lock is lost between the tubes.
- **Man, sign and raft never overlap.** The sign is 32 px from him and not 16: his hat is as wide as a cell and a half.

## What of the spec it answers

`art-pass`, "The raft on its side":

| It says | Here |
| --- | --- |
| "propped on its side, two tiles wide" | 55 px wide and 62 high, on two sticks |
| "the same drawing whatever is fitted on it" | One cell |
| "players walk around it" | Two solid cells; `SeeThrough` for whoever is behind |
| "a board on a stick" with no letter | A little raft over waves and two coins |
| "The clerk's chain hangs round it" | The second cell: the links, the lock and the seal of `cadena.png` |
| "the man, the sign, the raft on its side and the prompt do not cover one another" | The table above, and [venta_pantalla_dia](boards/venta_pantalla_dia.png) |

`kit.problems()` is empty for both sheets, and no edge is open.

## Decided here

- **The raft stands beside him, a row nearer the screen's foot, and not behind him.** Behind him his hat and his words would cover it.
- **He has a lamp at night**, the one of the man in yellow. A sale that nobody can see from ten steps would be missed by whoever lands in the dark.
- **The folded sign is the last thing seen of him**: the sign shut over its stick, with a corner of the raft and of the coins still showing.
