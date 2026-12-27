# Las medidas: the pictures and the rubber stamps

![The eight pictures lit and shut, the small stamps in the summary's well, the sixteen stamps, and the mark on three rows, beside a person](boards/medidas_cunos_cosas.png)
![The window at 640×360, twice as large: Operativo nacional in focus, its stamp won](boards/medidas_cunos_pantalla.png)
![One to one: in English with a stamp of three rows, one not won, and the phone in both languages](boards/medidas_cunos_pantallas.png)
![Recuerdos, on one won and on one that is not, and what was won on the summary, twice as large](boards/medidas_cunos_recuerdos.png)

For `las-medidas`, which builds the window, and for the eight changes of its medidas, which only add their column. This page stays until the last of the nine is built.

Painter: `python3 -I docs/v2/art/painters/medidas_cunos.py`. It paints the four sheets and the four boards. If a rule is broken it says which and writes nothing.

Tried in the running game on 2026-12-27: the window in both languages, on a computer and at the phone's size, the run menu's, "Lo visto" and the summary. On a computer the window's board and the game's own picture of it are the same, pixel by pixel. After that the fish of UN SOLO BULTO and three of the small stamps were drawn again, in the same cells and at the same sizes.

## The sheets

**A column is a medida, and the column is its number:** 1 is column 0, 2 is column 1, 4 is column 2, and so on to 128, column 7. The numbers are fixed for ever, so no list of ids is needed. It is not the order of the window. One frame each, never flipped, never turned, never enlarged by anything but a whole number.

| What | Sheet and cell (x, y, w, h) | Becomes | Stands on, and over |
| --- | --- | --- | --- |
| Picture of a row | `sheets/medidas.png`, 176×16: column × 22, 0, 22, 16 | `game/assets/art/ui/medidas.png` | The middle of `RowPicture`'s well, 22 wide, 1 px inside the button's left edge |
| Rubber stamp, in Spanish | `sheets/medidas_cuno.png`, 648×96: column × 72, 0, 72, 48 | `game/assets/art/ui/medidas_cuno.png` | Its top right corner on the top right corner of the stamp's part of the words. On the window's paper, with nothing over it |
| Rubber stamp, in English | the same: column × 72, 48, 72, 48 | the same | The same |
| The place of one not won | the same: 576, 0, 72, 48 (both rows have it, so the language's row serves) | the same | The same |
| Small stamp, with no word | `sheets/medidas_cuno_chico.png`, 144×16: column × 18, 0, 18, 16 | `game/assets/art/ui/medidas_cuno_chico.png` | The middle of `PrizeRow`'s well, 20×20: pixel 1, 2 of it |
| "You have its stamp" | `sheets/mark_cuno.png`, 13×12, whole | `game/assets/art/ui/mark_cuno.png` | In the row, 6 px left of the box to tick, in the middle of its height |

| Column | Number | Id | The picture | The stamp: its shape and its joke |
| --- | --- | --- | --- | --- |
| 0 | 1 | `operativo` | A loudspeaker, olive and white, shouting | A ring of two arrows, and in it a raft that did as it was told. CIRCULE / MOVE ALONG |
| 1 | 2 | `cangrejo` | A furious red crab, claws up | An open drawer of the archive with the crab still in it, his appeal in his claw. QUEJA ARCHIVADA / CASE CLOSED |
| 2 | 4 | `temporada` | A violet umbrella leaning into the rain | A T-shirt pegged to a line, dripping. SECAR AL SOL / LINE DRY |
| 3 | 8 | `equipaje` | A blue spotted bundle on a stick | One suitcase about to burst, with an oar and a fish out of it, tail up and leaning outwards. UN SOLO BULTO / ONE BAG ONLY |
| 4 | 16 | `fosforo` | A burnt match, still smoking | An oval, and in it a candle that leans over and takes its light from another. CANDELA AJENA / BORROWED FIRE |
| 5 | 32 | `balsa` | A raft with its patched sail, and a spout of water through the deck | The scalloped seal of a guarantee, on a plank whose hole is a heart, with a drop under it. COMO NUEVA / LIKE NEW |
| 6 | 64 | `expediente` | A cream folder and somebody's photo coming out of it | The card of a file: somebody who moved, and across the corner the one sharp thing, a thumb. FOTO MOVIDA / CAME OUT BLURRY |
| 7 | 128 | `encargo` | The aunt's box, as `el-encargo.md` paints it: two flaps, a string off its middle, a turn of blue nylon, small holes and a white feather out of the big one | A label with cut corners: the same box, and whoever received it signed in a scrawl, with the feather for a pen. ENTREGADO / DELIVERED |

**The small stamps** say the same with one thing each, and nothing in them is read from a word:

| Column | Id | What is on it |
| --- | --- | --- |
| 0 | `operativo` | Two arrows going round, and in the middle a boat with one full sail |
| 1 | `cangrejo` | The crab, whole, both claws up and the corners of its mouth down |
| 2 | `temporada` | The T-shirt on its line |
| 3 | `equipaje` | The suitcase, shut |
| 4 | `fosforo` | The two candles, one taking its light from the other |
| 5 | `balsa` | The seal, and the heart in it |
| 6 | `expediente` | A photo with its wide foot: somebody in the full ink, and the same body three pixels to the right in the thin one |
| 7 | `encargo` | The box, and the feather that signs |

**The rows that copy them**, for `tools/art/ui_kit.json`, with the four sheets in `tools/art/fixes/ui/`. Tried in a copy, with all that follows: `ui.py` gives back the same bytes, `test_ui.py` passes and `check.py` finds nothing.

```json
{"name": "medidas", "kind": "painted", "size": [176, 16], "source": "medidas.png"},
{"name": "medidas_cuno", "kind": "painted", "size": [648, 96], "source": "medidas_cuno.png"},
{"name": "medidas_cuno_chico", "kind": "painted", "size": [144, 16], "source": "medidas_cuno_chico.png"},
{"name": "mark_cuno", "kind": "painted", "size": [13, 12], "source": "mark_cuno.png"}
```

- **In `tools/art/test_ui.py`**, the four sizes in `test_sizes`, and `medidas_cuno_chico` and `mark_cuno` among the names that `test_outer_corners_transparent` lets by: the paper of one and the foot of the other fill their corners.
- **`resources/medidas_art.tres`** names the four sheets, or `check.py` refuses them. See "What the code has to give".
- **The credit**, in the `License.txt` of `game/assets/art/ui/` and of `tools/art/fixes/ui/`. See "Licence".

## In the game

- **The row.** `RowPicture.show_on(button, picture, clashes)`. `is_shut` makes the dark shape, so the sheet has no second row. Where a drawing is cut clear (the holes of the box, the mouth of the loudspeaker, the ground of the photo) the well shows through in both, and that is what tells the dark ones from each other. On a phone the picture keeps its 22×16 in the taller row, as every row's does.
- **The mark** comes between the name and the box: from the row's right end 5 px, the box, 6 px, the mark. It is there on a row that clashes too, whole and not at the button's 0.3. On a phone it stays at 13×12 beside the larger box: at twice that it would cover the end of «La venganza del cangrejo».
- **The stamp at the right.** The line «Cuño: CIRCULE» and its words are one part, and the stamp is the right end of it: its top is the top of «Cuño:», and the words wrap 8 px before it (266 px are left on a computer). On a computer the window is 253 px tall in Spanish and 257 in English, whichever of the eight has the focus. The stamp is one to one on both.
- **On a phone the parts stand 4 px apart and not 5** (`FingerMenus.GAP`). With 5, the longest three (Operativo nacional in Spanish; it and Temporada ciclónica in English) are one pixel too tall, and a bar comes out beside the words. With 4 the tallest ends 5 px above the foot and nothing at the right ever scrolls.
- **Not won:** the dashed place in the same spot, beside «Cuño: todavía no lo tienes.» It is one for all eight: a shape of its own would tell the joke before it is won.
- **The window opened from the run menu** is dark (`MenuLook.to_run`). There the stamp and its dashed place are hidden, and the words do the work: the violet is 2:1 on that dark, against 4.4:1 on the paper. The mark on the rows stays.
- **"Lo visto".** The row is as in the window, shut while its stamp is not won. At the right, `SightPicture` shows the picture three times as large, 68×50 with its line, on the blue of a row's well (`RowPicture.PAPER`), and the stamp stands 10 px to its right, one to one: 150 of the 286 px. Not won: the picture in black on `RowPicture.DARK`, and the dashed place. The page's four paper corners (`PhotoMount`) cover 3 px of the drawing at each corner, and nothing that tells what it is stands there.
- **The summary.** `PrizeRow` with the small stamp, both for «Te pusieron el cuño» and «Otra vez el cuño», and for whoever died before the shore. The day the list opens is a prize with today's star.
- **Nothing moves.** A stamp that came down with a thud over the picture would be a nice thing for the summary, but no change asks for it.

## What the code has to give

- **`MedidasArt`** (`scripts/ui/medidas_art.gd`, a `Resource` like `VitrinaArt`, saved as `resources/medidas_art.tres`) with the four sheets and four questions: `picture(number)`, `stamp(number, english)`, `no_stamp()` and `small_stamp(number)`. Each gives an `AtlasTexture`: the column is which bit the number is, the row of a stamp is the language, and the empty place is the last column. No medida's file names a drawing.
- **The mark and the box** are `TextureRect`s that ignore the mouse, in an `HBoxContainer` laid over the button, so that the row is still one button. `STRETCH_KEEP` and `SIZE_SHRINK_CENTER`: with `STRETCH_KEEP_CENTERED` a box 9 px tall in a row of 18 falls on half a pixel, and its tick comes out squashed.
- **The words' part is as tall as the longest of the eight**, each put in once as the window opens. Otherwise the window jumps as the focus goes down the list.
- **`PrizeRow._kept_picture`** learns `RunPrize.Kind.STAMP` and gives the small one. `KEPT_PX` is its size already.
- **`SightPicture`** gets a way of showing a medida: the picture, its paper's colour, the black over it while it is shut, and the stamp as a `TextureRect` of its own outside the `PhotoMount`. `show_sight` and `show_photo` put the paper and the tint back and hide the stamp, or the next cay is shown as a shape.
- **On a phone** the window gives the focus once its list is laid out, a frame after it opens: before that, a list that opens on its last row is not rolled down to it.
- **A test** that every file in `resources/medidas/` has a column in the three sheets.

## To paint again, or to add one

- **Again:** change it in the painter, run it, look at the four boards one to one, and copy the sheets. Two runs give the same bytes.
- **A ninth** goes in column 8 of `medidas.png` and `medidas_cuno_chico.png`, and pushes the dashed place to column 9 of `medidas_cuno.png`: find that place as the last column, not as 8. In the painter: `ORDER`, `PICTURES`, a `cuno_*` of its own in `CUNOS`, and `SMALLS`. Then the sizes in `ui_kit.json` and `test_ui.py`.
- **A new word:** `LETTERS` has only the letters these sixteen use, 9 px tall with strokes of 2. The widest row that fits a stamp with a frame is about 64 px, nine or ten letters. After any change look at the word one to one: if the ink ate a letter, change the salt in `CUNOS`.

## Easy to undo by mistake

- **The stamps are ink, not stickers.** No black line, no paper of their own, no shadow. They need the window's paper under them.
- **Straight.** Turned a few degrees, the letters break into steps at this size. What is off is the ink.
- **A nick in a letter is one pixel and never two together.** With two, MOVIDA said MCVIDA.
- **Two tones and no third.** A grey violet looked like dirt, and the pinks and blues like a second ink.
- **The plank has a different grain at each end, and broken ends.** With the same dashes on both sides of the heart it was a face, then a banknote, then a bracelet.
- **The thumb comes in from the corner, wider than the head, with the outline of a nail.** Upright under the head it was something nobody wants on a stamp. Solid, it was a skull and then a flip-flop.
- **The small photo has no thumb.** All in one ink it was a slug; in outline, a face in a hood; lying, from the right, the clasp of a wallet; and in the thin ink before somebody dark, the hood again. What says "it moved" at this size is the body twice, the second one solid and in the thin ink. The thumb is the large one's.
- **The fish leans outwards, one lobe of its tail is longer than the other, and its scales are three curved rows.** Upright and even, with dots for scales, it was a girl in a spotted dress with her arms up, and before that a pineapple. It has a back fin, and it narrows again before it goes into the suitcase.
- **The candles are two, alike, and neither is thin.** A thin one is a match, and not one match is the whole medida.
- **The box shows a feather and never what is inside.** Only the end of the trip tells that. No bow: with loops it is a present.
- **The photo and the feather keep 1 px clear round them,** and the photo has no ground behind the head: without that, the dark shapes of those two were plain blocks.
- **The bundle hangs from a stick, the suitcase is only on its stamp.** Two boxes in the list, the parcel and a suitcase, were the same dark shape. Without the stick the dark bundle was a rabbit. The jaba of the game is a rag and a rope and no stick: this is the picture of travelling light, not of the recipe.
- **The crab's eyes have the dark of the well between them and his claws.** Joined, they were teeth. On the stamp his claws are open rings: solid, one was a heart.
- **On the small stamp the crab has no drawer.** Four points of one height over a drawer were a king's crown on a ballot box, and with one claw lower, a tool box with two spanners. Whole, with its mouth turned down, it is the crab of the list at once. The drawer and the paper are the large one's.
- **The small boat has one full sail that stands on its hull.** With two sails and a clear line between them and the hull it was two eyes, a nose and a mouth, and the arrows were the face's outline. The arrow heads are 4 px and full, with 4 px clear between each and the next tail.
- **The small suitcase is only a suitcase.** With the oar and the tail it was the small crab over again.
- **The mark has a tall handle and a wide flat foot with ink under it.** With a low round handle, or a foot that opens downwards, it is the bell of a counter. And it is no tick, star or seal: the box beside it already has a tick, and yellow is the focus.
- **The words «Cuño: CIRCULE» stay beside the drawing.** Whoever cannot read worn letters has it there in the game's own.

## What of the change it answers

- `ui-shell`, "Las medidas": the row's picture, the mark, a clashing row that looks closed, the stamp with its line, and the dark window without it.
- `ui-shell`, "Medidas at the end": the stamp's drawing among what was won, and the third list of "Lo visto".
- The stamp's word in each medida's `lines.md`, in both languages, letter by letter.

## Decided here

- **Three ways of drawing a stamp were tried,** on QUEJA ARCHIVADA and CIRCULE, one to one on the paper: thin double lines (weak, and the wear ate them), a solid block with the letters cut out (the heaviest thing in the window, and the wear filled the letters), and an edge of 2 px with a small solid picture and bold letters. The third.
- **A dashed place for the one not won,** and not nothing: the window keeps its shape as the focus goes down the list, and there is something to want.
- **`oficio_sello`**, the icon of El recomendado, is a stamp with a red knob in another window. The mark is brown and half its size, on purpose.

## Licence

Own work, painted from palette colours alone, with nothing cut from a pack. The block for each `License.txt`:

```text
Work: 90 Millas challenges (las-medidas)
Author: 90 Millas
Licence: All rights reserved (see LICENSE)
Source: 90 Millas (own work)
Files: medidas.png (8 cells of 22x16), medidas_cuno.png (8 rubber stamps of 72x48 and an empty place, in Spanish and in English), medidas_cuno_chico.png (8 cells of 18x16) and mark_cuno.png (13x12), painted by docs/v2/art/painters/medidas_cunos.py from palette colours alone
```
