# La lata: the tin, its sign and the tin on the arrow

![The sign with the closed tin, with the open one, and with the tin at its left; on sand, on shingle, at night, in fog](boards/lata_cerca.png)
![On the beach of each kind of island: coast, reef, rocks; lighthouse, mangrove, rocks at night](boards/lata_islas.png)
![The small tin on the arrow, at rest and swung, both ways; then with the man in yellow beside it](boards/lata_flecha.png)
![By day, the island where it waits](boards/lata_pantalla_dia.png)
![At night, once it is open](boards/lata_pantalla_noche.png)
![The island before, whose arrow says where it waits](boards/lata_pantalla_flecha.png)

Painter: `python3 -I docs/v2/art/painters/lata.py`. It takes the post, the paper, the man and the night from `amarillo.py`. It prints whatever breaks the art rules and then returns 1.

## The drawings

| What | Sheet and cell (x, y, w, h) | Becomes | Anchor | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- |
| The tin, open and empty | `sheets/lata.png`: 0, 0, 16, 16 | `game/assets/art/structures/lata.png`, look `open` of `lata_frames.tres` | bottom centre, 6 px under the cell's middle: `PropLook.draw(self, ART, look, 6.0)` | 1 | y-sort with the people; no shadow, the sand round it does that | front; never flip: the light comes from the left |
| The tin, closed | 16, 0, 16, 16 | the same, look `closed` | the same | 1 | the same | the same |
| The small tin, hanging | 32, 0, 16, 16 | the same, look `hung` | see "On the arrow" | 1st of 2, 0.7 s | drawn by the post, after the board and the paper | never flip |
| The small tin, swung | 48, 0, 16, 16 | the same, look `swung` | the same | 2nd of 2, 0.7 s | the same | the same |
| The sign, the tin at its right | `sheets/sign_lata.png`: 0, 0, 24, 34 | `game/assets/art/structures/sign_lata.png`, key `&"lata"` in `sign_looks` of `structure_art.tres` | bottom centre on the cell's middle, as `StructureLook` stands every sign | 1 | y-sort, over the sign's round shadow and under the tin | front; never flip |
| The sign, the tin at its left | 24, 0, 24, 34 | the same, key `&"lata_izquierda"` | the same | 1 | the same | the same |

**The rows that copy them**, for `tools/art/structure_sheets.json`, with the two sheets in `tools/art/fixes/structures/`. Tried: they give back the same pixels. The tin needs its `loose`, or the tool draws a dark line round the heap of sand; with the same row and colours it goes into `LOOSE` of `test_art_tracked.gd`.

```json
{"out": "structures/lata.png", "frame": [16, 16],
 "frames": [[{"hand": "lata.png", "rect": [0, 0, 16, 16]}], [{"hand": "lata.png", "rect": [16, 0, 16, 16]}],
            [{"hand": "lata.png", "rect": [32, 0, 16, 16]}], [{"hand": "lata.png", "rect": [48, 0, 16, 16]}]],
 "loose": [{"rows": [11, 15], "colours": ["#fae8c4", "#efcf9c", "#e6bf88", "#d9a066"]}]},
{"out": "structures/sign_lata.png", "frame": [24, 34],
 "frames": [[{"hand": "sign_lata.png", "rect": [0, 0, 24, 34]}], [{"hand": "sign_lata.png", "rect": [24, 0, 24, 34]}]]}
```

**What names them.** `data/lata_frames.tres` is finished, to copy beside the tin. The sign's two cells and their keys are in `data/sign_lata.txt`, to paste into `structure_art.tres`.

**Credits.** It is our own work, to name in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/structures/`.

**The sign and the tin** go on two cells side by side. The sign may take either side; its look is the one whose arrow comes down to the tin. The cardboard goes 3 px into the tin's cell and the tin is drawn after it: add the tin to the session after the sign.

**On the arrow.** It hangs from the tail of the board, never from the tip. The wire's top is at (26, 15) in the post's cell when the board points left, and at (3, 15) when it points right. In code, inside `RumboPost._draw`:

| The board points | Call | The tin's cell in the post's cell |
| --- | --- | --- |
| left | `PropLook.draw(self, TIN, look, ART_FOOT_PX, Vector2(12, -1))` | 19, 15 |
| right | `PropLook.draw(self, TIN, look, ART_FOOT_PX, Vector2(-11, -1))` | -4, 15 |

It goes 2 px past the post's own cell on either side. One clock of 0.7 s serves both: the tin swings every step, and the paper lifts one step of three. El amarillo may be on its side: he is drawn 11 px out of his cell (`el-amarillo.md`), so two clear px are left between his clipboard and the tin, and his lantern stands lower than both.

**The prompts of the sign and of the tin hang 36 px over their points.** At the 12 px of `InteractPrompt.RISE_PX` either of them covers the cardboard and half of the plate, for whoever stands there to read them. The plate's post ends 34 px over the point.

## Easy to undo by mistake

- **The red ring with its bar is what says "no" with no word**, and it is why the arrow under it is funny. It has nothing inside: at this size a tin behind the bar is a stain.
- **No blue on the plate.** With the red and the white it would be a flag.
- **The plate is wide, level and clean, on a post of wood that shows over it, between the boards and under them.** Narrow, or on a stub, the sign is a parking meter.
- **The cardboard is a torn flap**: square corners, one nail over the post, its far end two px lower, the corrugated edge along the tear. With round corners it is a mitten.
- **The arrow ends in the corner beside the tin.** That is why there are two signs and not one flipped: the light stays at the left.
- **One px of line round everything, and none inside it.**
- **The lid is an oval with a ring in it.** With a straight top the tin is a box, and with a bulging one a jar.
- **The open tin is the same oval, dark**, with light on the back of its rim. Something waiting is never seen before the press.
- **The closed one is the same whether or not somebody was there first.** The spec wants nothing to say so.
- **The cracker on the front is what says "tin".** With no word and no brand, a plain blue one is paint. Its dots are uneven: four in a square leave a cross, and a cross on a tin is a first-aid box.
- **The heap of sand has no outline, is higher at the right and is broken below.** Even and with a line it is a pedestal, or a bread roll. Those are the only open edges of the sheets.
- **The small one hangs by one wire from the middle of a lid wider than its body.** A handle from side to side makes a bucket.
- **It stands clear of the paper by one px.** Closer, the two dark outlines join and it is one thing with the paper.
- **Only its body swings; the lid and the wire stay.** Moving all of it one px looks like a mistake, not like wind.

## What the code has to give

- **Two looks of one sign**, chosen by the side the tin took.
- **A height of its own for a prompt**, where `InteractPrompt` has one for all: `el-amarillo` adds it.
- **The clock of the arrow** asks for a redraw every 0.7 s while there is a paper or a tin on it.

## What of the spec it answers

`endings-progression`, "The tin": the sign with an old tin beside it, the tin empty and open, the tin closed. `journey`, "The arrow post": a small tin that hangs from the board's end, both ways the board points. Task 2.2: the drawings looked at on the beach of each kind of island.

## Decided here

- **A sign of its own.** No look the game has says two things at once, and here the two voices are the joke.
- **It is 24×34.** The game's boards are 22 to 36 px wide, and it is under 40 px high, so it needs no `SeeThrough`.
- **The sign does not change when it has a note.** From the swap on, the sign has the note; the words change and the drawing does not.
- **Open means empty.** The tin is also empty after somebody takes the thing back, so there are two looks and not three.
- **The tin never glints.** The sign is what is seen from afar, and a glint would promise something in an empty tin.
