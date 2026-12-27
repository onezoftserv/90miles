# The eight neighbours at sea (`vecinos-de-mar`)

![The neighbours by day, beside a person of the game](boards/vecinos_dia.png)

Design only: nothing here is in the game yet. Spec: `openspec/changes/vecinos-de-mar/`. `python3 -I docs/v2/art/painters/vecinos.py` paints all of it, the sheet, its node's lines and the eleven boards.

![Both frames](boards/vecinos_tiempos.png)
![East of the raft](boards/vecinos_este.png)
![By day, at dawn, by night and in fog](boards/vecinos_horas.png)
![By night](boards/vecinos_noche.png)

## The sheet

One file, `sheets/vecinos.png`, 128x480: 10 rows of 2 cells, each cell 64x48. It becomes `game/assets/art/sea/vecinos.png`.

- **How it gets there.** Copy it to `tools/art/fixes/mood/vecinos.png`; add this row to `tools/art/mood_fx.json`, its name to `tools/art/fixes/mood/License.txt` and `game/assets/art/sea/License.txt`, and `"sea/vecinos.png"` to the list in `tools/art/test_mood.py`, between `sea/tromba.png` and `sea/wake_bow.png`. `mood.py` only knows strips of one row, so the whole sheet goes in as one frame. It has no `"outline"` key because its waterline is open on purpose.
  `{"source": "vecinos.png", "to": "sea/vecinos.png", "frame": [128, 480], "frames": 1}`
- **In the scene.** The node `Vecino` of `scenes/crossing/crossing.tscn`, which is also what names the sheet; its lines are in `data/crossing_vecino.txt`, ready to paste. It is a `Sprite2D` with `hframes = 2`, `vframes = 10`, `centered = false`, `offset = Vector2(-32, -42)`, hidden until somebody comes, and its script is `crossing_vecino_look.gd`. Whole-pixel positions.
- **Anchor, the same for all ten rows.** The left edge of column 32 (the middle of the thing) and the top edge of row 42 (the last dry row; the foam is on row 43). That point is the neighbour's place on the sea.
- **Frames.** Frame 0 at x = 0, frame 1 at x = 64, 0.6 s each, for ever: `floor(elapsed_s / 0.6) % 2`, from the crossing's clock so every peer sees the same. Put the 0.6 in data; it is not `flotsam_bob_s` (0.5).
- **Drawn over and under.** The crossing has no y-sort; it goes by `z_index`. Give the neighbours **-29**: over the sea (-40), the wakes (-35), the sights (-31) and the hazards (-30); under the swell (-25), the raft (-20), the riders (0) and the bubbles (21). The manatee is under the raft on purpose: when it bumps, it goes below the planks.
- **Moves with** `CrossingRide.slip_px(crossing)`, as the hazards do, and belongs to the group `art_view`.

| Row | What it is | Cell (x, y, w, h) | What moves on frame 1, besides the one-pixel rock | Turned to | Flip on the east side |
| --- | --- | --- | --- | --- | --- |
| `corcho` | A man asleep over his line on a sawn block of packing foam, a corner bitten off, a strip of brown tape and the place of the fridge it came round: chewed straw hat, grey moustache, bottle for a reel | 0, 0, 64, 48 | The cork goes up as he goes down | Front, line to the right | Yes |
| `paquete` | The courier in a truck's tube, the week's shows in a tied bag on his head, one hand on it; the face of `hair_del_paquete` ([un-pasito-al-fondo.md](un-pasito-al-fondo.md)): two teeth, a goatee | 0, 48, 64, 48 | The disk's green light goes out, the bag's ears lie over | Front | Yes |
| `camara` | The man waiting for the ferry: arms folded over a green shirt, dark glasses, feet up, a paper with a 4 in his hat band | 0, 96, 64, 48 | His feet stay up while the tube goes down | Front, feet to the right | **No: use row `camara_este`** |
| `inspector` | The beach inspector in a pedal boat, tie, shorts, white socks and office shoes, the other seat empty, holding out a clipboard | 0, 144, 64, 48 | His foot stays up on the pedal while the boat goes down, the blades under the red cover turn, the splash behind changes | Right | Yes |
| `manati` | The manatee, 45 px from the tail to the lip, 22 wide in the back, 38 with its paddles | 0, 192, 64, 48 | Tail and paddles beat | Down the screen | Either way |
| `nadadora` | The swimmer as a woman, from behind, in a front crawl: yellow cap, purple suit, an orange float on a cord | 0, 240, 64, 48 | The other arm comes over | Up the screen (north) | Yes |
| `nadador` | The swimmer as a man: red cap, green trunks, the same float | 0, 288, 64, 48 | The other arm comes over | Up the screen (north) | Yes |
| `hielo` | The ice seller in a fridge on its back: wool hat, scarf, a hand on the melting block, the plug floating behind | 0, 336, 64, 48 | The drips run a pixel longer, the plug bobs against him | Front, ice to the right | Yes |
| `balsa_nota` | The empty raft: planks on one tube, a post, a paper with grey lines nailed to it | 0, 384, 64, 48 | A corner of the paper lifts | Post to the right | Yes |
| `camara_este` | The man with the 4 for the east side, already turned, his number the right way round | 0, 432, 64, 48 | As `camara` | Front, feet to the left | **Never flipped** |

The neighbour `nadador` of the change has two looks, rows `nadadora` and `nadador`, by the run's dice.

## Where each thing goes on the 640x360 screen

The raft's middle is at (320, 180). Its hull (`raft_frames.tres`, `metadata/hull`) covers x 278 to 362, y 158 to 210.

![The inspector on the west side](boards/vecinos_pantalla_inspector.png)
![The swimmer on the east side](boards/vecinos_pantalla_nadadora.png)

| What | Where |
| --- | --- |
| The neighbour alongside (its anchor) | 105 px west or east of the raft's middle and 2 px below it: (215, 182) or (425, 182) |
| Water left to the hull | 32 px beside the widest of them (the fisherman's cork), more beside the rest: the two tiles of the spec |
| The picture's top | y 140 for the cell; the highest pixel drawn is the courier's bag, y 143 |
| The bubble | Its tail ends 2 px over the picture's highest pixel. The courier's, the highest of them, with three rows of words: y 106 to 138. Up to 166 px wide, clear of the riders' columns: x 113 to 278 in the west, 361 to 526 in the east |
| The riders' columns | x 281 to 358, from y 137 down: the deck (`Crossing.deck_rect`, x 288 to 351), half a body more at each side and a head more above it. A neighbour's bubble keeps off them: its plate moves aside and its tail stays over the speaker |
| Kept free | The meters end at y 59 and the raft's own number at y 83, both at x 135; every row more of meters or ills puts them 10 px lower. The course strip is at y 68 to 79, its row of warnings at y 81 to 90, or to 100 with two rows |
| The prompt | Under the rider, as `InteractPrompt._show` does at sea: its top 18 px under the rider's own point, so y 186 at the first answer and 210 at the second. One or two rows, of 10 px each, or 16 with the large letters |

How far over their point the words hang: `SpeechBubble` puts its tail's tip 12 px over the origin of a speaker that is not a player, which here would be on somebody's chest. So the speaker is not the sprite: hang a `Node2D` of its own on the anchor, at the offset below (west; in the east x becomes -x - 1). The tip is then 2 px over the hat, the bag or the cap, and covers none of them.

| `corcho` | `paquete` | `camara` | `inspector` | `nadadora`, `nadador` | `hielo` |
| --- | --- | --- | --- | --- | --- |
| (-4, -24) | (0, -29) | (-5, -26) | (-4, -24) | (0, -15) | (-7, -27) |

The manatee and the empty raft have none: a rider speaks for them, with the bubble every rider has.

![The manatee going by on the east side, a rider speaking](boards/vecinos_pantalla_manati.png)

**Already there when they speak.** The opening line comes 2.5 s into the 15, and at the sea's speed (`beat_speed_px`, 35 px/s) somebody who is alongside only at 5.5 would still be at y 77, with no room for words over them. So the picture comes earlier, and the rules' clock does not change:

| Second of the 15 | The picture of everybody but the manatee |
| --- | --- |
| -2.8 | Comes in at the top, down its column (x 215 or 425) with the sea. What comes before the 15 s goes at least 92 px ahead at the same speed, so it touches nothing |
| 2.5 | At its place, y 182. It says its line, and the points on the rail appear |
| 5.5 to 9.5 | The rules' "alongside". The picture has not moved |
| 9.5 | Goes with the sea, its bubble with it. Its last rows are off the screen at 15.8: keep drawing for one second after the 15 |

**One thing to mind in the code as it is:** `InteractPrompt._show_waiting` puts "Te falta un coco" over the rider's **head** (about y 121 to 153), where it would cover a three-row bubble. At a neighbour's point it must go under the rider, as `_show` does. Both ask `vessel_key`, which knows only `RescuePoint`: teach it `VecinoPoint`.

## With the large letters

![The longest Spanish line in large letters, a warning in the course's row, the prompt under the rider](boards/vecinos_pantalla_letras.png)

**The bubble gets wider, not taller: two rows, over the figure.** At the 160 px every bubble has, a large line takes three or four rows, 56 or 72 px with the tail, and the courier's would begin at y 86 or 70, on the course's row or on its strip. So a line that needs more than two rows at 160 px is laid at up to **280 px**. All of `lines.md` then takes one or two.

| Who | Two rows of large words, y | The tail's tip, y |
| --- | --- | --- |
| `paquete` | 102 to 138 | 141 |
| `hielo` | 104 to 140 | 143 |
| `camara` | 105 to 141 | 144 |
| `corcho`, `inspector` | 107 to 143 | 146 |
| `nadadora`, `nadador` | 116 to 152 | 155 |

The longest lines, in the game's large font:

| Line | Its two rows, px | The plate |
| --- | --- | --- |
| `paquete`, again, English: the longest of all | 265 and 218 | 277 wide: x 2 to 278 in the west, 361 to 637 in the east |
| `camara`, first, Spanish: the longest in Spanish | 203 and 257 | 269 wide: x 10 to 278, 361 to 629 |
| `balsa_nota`, first, English: the longest a rider says | 250 and 231 | 262 wide, over the rider |

**Where the plate goes, in this order,** with either size of letters:

1. Over the figure, clear of the HUD's windows and of the riders' columns: the nearest place to the middle its tail reaches.
2. Over the figure, clear of the HUD's windows alone. This happens in the west when two or more rows of meters or ills have pushed the raft's number down beside a wide bubble: the plate begins at x 138 and goes on over the raft, above its hull. At worst it covers the head of a rider who stands right at the north rail.
3. Under the figure, 14 px down, as every bubble of the game with no room above. Only two things lead here: a note about the island still on show, or a warning of two rows on a route that drifts, where the strip is 4 px taller. A warning comes before a joke, so this is accepted as it is.

**When a rider speaks,** for the manatee or the empty raft, the bubble is the one every rider has, at up to 280 px in large letters too. For the empty raft it keeps off that raft's picture (its cell, 64x48) instead of the riders' columns, so the post and the paper stay in sight. For the manatee it keeps off nothing: the manatee comes from the top of the screen and is seen above the words before it goes under them.

**The riders' own complaints wait** for the 15 s of a neighbour, as they do while a danger is called. An older bubble keeps its place and pushes the newer one up: with a rider complaining of the heat, the neighbour's words would end on the course strip.

Every line of the six who speak was laid by the game's own bubble with these numbers, in both languages, both sizes of letters and on both sides, with five rows of meters and with nine: over the figure each time, and never on a window of the HUD. The board stands on a picture of that copy of the game (`captures/sea_large_letters.png`).

## The wake

None painted: `sea/wake_stern.png` (3 frames of 32x24) serves. Draw it at z -35, its middle on the anchor's x, its top 2 px under the anchor, its frame the one the raft's wake shows. Only while they keep up with the raft (from 2.5 s to 9.5); as they drift with the sea they leave none.

| Who | Wake |
| --- | --- |
| `paquete`, `camara`, `camara_este`, `balsa_nota` | The whole one |
| `nadadora`, `nadador` | Its top middle, 16x12, as a loose board has |
| `corcho`, `inspector`, `hielo` | None: they lie across the way they go, and a wake under their middle is not theirs. Their foam line is enough, and the inspector's splash |
| `manati` | None: its foam is in the drawing |

## The empty raft's thing

![A can, a rope, a cloth, a jug](boards/vecinos_nota.png)

What lies on it is the item's own 16x16 icon, not flipped: its top left at (19, 18) of the cell, which is (-13, -24) from the anchor; one pixel lower on frame 1. On the east side (29, 18), which is (-3, -24). After "leave something and take" it shows the thing that was left; after "take it" it is empty.

## The manatee among the rest

![Beside sharks, rock, turtle and ray](boards/vecinos_manati.png)

- **Not a shark:** no fin over the water, no white belly, no point at either end; a round tail instead of a fork. It is half as wide again as the reef shark seen from the front, and three times as long.
- **Not a rock:** one smooth back that runs into the neck, a face and a tail that beats; no cracks, no moss at its foot, no ring of surf. By night, when its grey is near the rock's, the lighter lip and the white in its eyes still tell them apart.
- **Not the turtle or the ray:** about twice as long, grey, with no shell and no whip.

## Choices to keep

- The waterline does not move when they rock; the thing sinks a pixel behind it. A sprite moved up and down as a whole looks like a sticker: use the two frames and add no bob.
- What is under the water has no black line, and is in the sea's greys (`#2a5578`, `#3a6f92`, `#4a85a8`): in the sea's darker blue the manatee's tail is lost.
- The manatee's eyes are two black pixels wide with one white one, far apart, and its nostrils one grey pixel each. Bigger or darker nostrils become its eyes, and the face a pig's. No pink, and no line across the neck: the light goes on from the back to the head.
- The swimmers' elbow is the top of the arm, and the hand goes into the water ahead of the shoulder. Somebody with a hand over their head is calling for help, and these two do it for sport.
- The inspector is seen from the side. From the front a pedal boat reads as a sofa. Its machine is one cover and one pedal with his foot on it: more is a tangle at this size.
- The foam under the fisherman is a sawn block with a straight back edge, tape and beads. With an uneven outline it reads as ice, and the ice seller is somebody else.
- The man with the 4 wears a green shirt so that his bare arms read as folded. On a bare chest, right under the chin, they read as a pair of lips.
- The paper has grey lines and no letters: the joke is what it says when somebody reads it.
- The man's 4 has its own row because a mirrored 4 is not a number.
- The ice seller's plug is in the water and not in anything. It is his joke, not a mistake.
- In large letters the bubble is wide, and in any letters it leans away from the raft. At the usual 160 px it lands on the course strip, and centred over its speaker it covers the riders' heads.
- The picture is at its place when it speaks. Brought in "alongside at 5.5", it speaks from the top of the screen, and its bubble hangs over its own figure for the whole line, in small letters too.
- They cast no `shadow_12x7`: a darker blue under the waterline is in the drawing.

## What of the spec it answers

`specs/art-pass/spec.md`, "The neighbours' looks":

- The size of the game's people, the water over what is under it, two frames that rock: the sheet.
- Every figure it lists: the ten rows. No brand, name, flag or badge; the inspector's cap has a plain orange band.
- "Solo at the rail" and "Solo with the large letters": bubble, prompt and raft's numbers do not cover one another, with the places above. The builder's own captures (tasks 4.3) close both.
- "On a phone" asks for nothing drawn, and was not looked at.

`kit.problems()` is empty for the sheet with these edges open on purpose: foam (`w`, `C`, `x`, `M`) and what is under the water (`J`, `7`, `8`, `9`).

## Decided here

- **The manatee is seen from above, nose first, coming down the screen** towards whoever looks. It has the anchor of the rest: put the anchor on the beat's own point, and its nose is at the raft's middle when the touch is asked.
- **The empty raft is a new one.** `balsa_vacia.png` (96x64), the one that floats by to be searched, has no post and does not fit the cell. This one is smaller and poorer, so nobody takes one for the other.
- **Ten rows, not nine:** `camara_este`.
- **The swimmers tow an orange float**, as those who train in open water do. It says "for sport" at a glance; nobody takes them for a rider who fell in.
- **The ice seller is dressed for the cold**, and the fisherman's line is wound on a bottle.
- **They are at their place before they open their mouth**, 3 s before the rules call them alongside, and they leave the screen by themselves. Only the picture's clock is moved: the line, the points, the answer and the goodbye keep their seconds.
- **Credits.** Everything is drawn here except the bodies of the fisherman, the courier, the man with the 4, the inspector and the ice seller: the game's own `body_man`, MetroCity (JIK-A-4, CC0). Add `art/sea/vecinos.png` to the row "Player character parts" of `game/assets/CREDITS.md`.

## What the code has to give

- The sheet's place, frames and z, and the figure's point 2 px below the raft's middle ("The sheet", "Where each thing goes").
- A speaker node over the anchor for each of the six who speak, at the offsets above.
- `SpeechBubble`, two fields that change nothing where nobody sets them, set before it enters the tree (`CoopSession.show_bubble` hands them on):
  - `wide_px: float = 0.0`: with `Letra.is_large()`, a line that `fit(WRAP_PX)` lays in more than two rows is laid again with `fit(wide_px)`. 280 for a neighbour's words, a rider's for them included.
  - `keep_off: Array[Rect2] = []`, in the world's pixels, taken into the HUD as the plate is (`get_canvas_transform`, then `to_hud`). For each side `_clear_windows` tries (over, then under), it asks `_step_aside` first with the windows and these, and then with the windows alone.
- What goes in `keep_off`: for the six who speak, `crossing.deck_rect().grow_individual(7, 27, 7, 164)`, which is (281, 137, 78, 223) on the HUD; for a rider beside the empty raft, that raft's cell; for the manatee, nothing.
- `RunHud`: `meter_voices.held` also while a neighbour is on show, asked of the crossing's HUD by name as `danger_called` is.
- `vessel_key` learns `VecinoPoint`, and `_show_waiting` puts its lines under the rider, as `_show` does: 18 px under the rider's own point.
- `camara_este` in the east for the man with the 4; `flip_h` in the east for everybody else.
- The wake by the table, and only from 2.5 s to 9.5.
- The thing on the empty raft, drawn from the item's own icon.
- The picture's own clock ("Already there when they speak"): from 2.8 s before the 15 to one second after them.
