# How it looks: the breakers, and what the other four headings use (`mas-letra-chiquita`)

![The raft on its line by day, the breakers to the right, at 2x](boards/rompientes_pantalla_linea.png)

![The three pieces of crest in their four frames, beside a rock, the raft and a fin; below, at night, inside the raft's circle and outside it](boards/rompientes_piezas.png)

Design only: nothing here is in the game yet. Painter: `docs/v2/art/painters/rompientes.py`. Spec: `openspec/changes/mas-letra-chiquita/`.

One sheet is new, `sheets/rompientes.png`, and it is finished: copy the bytes. The fog, the squall, the plane and the company need no picture: the game has them all, and the lookout's mark is four rectangles in the code ([below](#the-other-four-headings)).

| Board | What it shows |
| --- | --- |
| [rompientes_piezas](boards/rompientes_piezas.png) | Every piece of crest at 4x. Columns: rises, curls, falls, lace. Rows: point, run, tail |
| [rompientes_pantalla_linea](boards/rompientes_pantalla_linea.png) | Whole screen at 2x: on the line by day, with a rock, a coconut and a fin |
| [rompientes_pantalla_dentro](boards/rompientes_pantalla_dentro.png) | The raft in them, the row's call, and somebody speaking over the foam |
| [rompientes_pantalla_noche](boards/rompientes_pantalla_noche.png) | At night, the cutter sweeping from the other side, the raft in the dark beside the breakers |
| [rompientes_pantallas](boards/rompientes_pantallas.png) | Four screens at 1x. Above: to the left by day; in a squall. Below: the cutter on the breakers' side; the raft in them at night |
| [rompientes_momentos](boards/rompientes_momentos.png) | The same strip of sea at four moments, 1.3 s apart |
| [rompientes_salpicon](boards/rompientes_salpicon.png) | At 4x: the water thrown at the hull by day and at night, and round a swimmer. Three frames, then nothing |
| [rompientes_al_lado](boards/rompientes_al_lado.png) | At 3x, all that is white at sea: the swell, the last crossing's shore, a rock, something falling in, the wake, a fin, the breakers |
| [rompientes_neblina](boards/rompientes_neblina.png) | The fog at 2x: alone, with a rock heard and half seen; with somebody at the bow, by day and at night |

The screens are layers of the running game (`captures/rompientes_*.png`) with the breakers painted between them by the rule below. The rule was also run in the game itself, in a copy of the project: it gives the same picture.

## The drawings

All of `rompientes.png` (192 x 144) is drawn for breakers **on the right**. On the left everything is mirrored, places too: draw with `Vector2(side, 1)` as the scale, `side` being 1 to the right and -1 to the left.

| Drawing | Cell (x, y, w, h) | Anchor | Frames | z |
| --- | --- | --- | --- | --- |
| Point, the end of a crest by the raft | (frame * 48, 0, 48, 32) | Column 0 is the side toward the raft; row 23 stands on the crest's place down the sea | rises 0.50 s, curls 0.35, falls 0.45, lace 0.90 | -37 |
| Run, the middle of a crest | (frame * 48, 32, 48, 32) | same | same | -37 |
| Tail, lower and farther out | (frame * 48, 64, 48, 32) | same | same | -37 |
| Water thrown at the hull | (frame * 24, 96, 24, 48) | Column 8 on the hull's side, row 26 on its middle height | 0.14, 0.18, 0.24 s, then nothing until the next second | -17 |
| Water round a swimmer | (72 + frame * 32, 96, 32, 16) | (15, 7) on the middle of the swimmer's own ring (`Look/SwimRing`, 4 px under the body's origin) | same | 1 |

Nothing in the sheet has an outline, and `kit.problems()` is told so: it is all water.

### How it gets into the game

Copy the sheet to `tools/art/fixes/mood/` and add this row to `tools/art/mood_fx.json`. Tried with this very row: `mood.py` takes it and the bytes stay the same. It goes in as one frame because `mood.py` only knows frames side by side in one row; the cells are the table's. `"sea/rompientes.png"` goes into the list of `tools/art/test_mood.py`, after `"sea/rock_surf.png"`.

```json
{"source": "rompientes.png", "to": "sea/rompientes.png", "frame": [192, 144], "frames": 1, "colours": ["#1f649c", "#2a5578", "#2b93bd", "#45a9cf", "#8fe0f0", "#9badb7", "#cbdbfc", "#ffffff"]}
```

**What names it** is `game/scenes/crossing/crossing.tscn`: the lines to add there, the node `Breakers` with its two children, are in `data/crossing_rompientes.txt`.

## Where each crest goes

**Where they begin.** `edge_x = deck_center().x + (side * 7 - steer.position) * 16 + CrossingRide.slip_px()`, rounded to a whole pixel. On the 640 px view that is x 432 with the raft on its line and x 336 with the raft at its limit on that side. From there to the screen's edge there are always enough columns. `top_y` is `sea_rect().position.y` (y 4 of the view).

**They stay in place, and the sea scrolls under them.** A crest does not come down the screen: it rises, breaks and is left as lace at one spot, and the next one breaks a little higher or lower. Across, they move only with `steer.position`, as every lane does.

There are 10 rows down the sea and 10 columns out from the edge. A row breaks every 3.2 s, first by the raft and then outward, 0.18 s a column. All of it comes from the crossing's clock and `TerrainArt.mix32`, so every peer sees the same with no message. Whole numbers only:

```
ROW_PX 38   ROWS 10   STEP_PX 34   COLUMNS 10   SALT 0x90A
LASTS 50, 35, 45, 90   PEEL 18   PERIOD 320            (hundredths of a second)

now = floor(elapsed_s * 100)
for each row:
    place = mix32(SALT + row)
    for each column:
        since = now + PERIOD + (row * 5 % 8) * PERIOD / 8 + place % 40 - column * PEEL
        wave = since / PERIOD;  age = since % PERIOD
        dice = mix32(place ^ wave);  own = mix32(dice ^ (column * 0x9E3779B1))
        if column > 0 and own % 100 >= (85 if column < 3 else 55): nothing here
        frame = the one of LASTS that age falls in
        past the last one: column 0 keeps the lace until its next crest; the others draw nothing
        out = (dice >> 12) % 13 + column * STEP_PX
        y   = row * ROW_PX + (dice >> 20) % 17 + column * ((dice >> 8) % 7 - 3) + (own >> 8) % 3
        piece = point if column is 0; else tail if (own >> 12) & 1 or column > 4; else run
        in the lace frame: any of the three, (own >> 14) % 3
draw from north to south (by y, then by out), each cell with its top left at (edge_x + out, top_y + y - 23)
```

With `side` -1 the cell is mirrored and its top left is at (`edge_x - out - 48`, `top_y + y - 23`).

**Where danger begins is told from the rest.** Column 0 is never empty: there is always something at the edge, in every row, within 16 px of one line. It has the piece that is tallest and turns back up the sea at its end, and every crest breaks there first. Farther out the crests are lower and there are gaps.

## The order of drawing

Checked against `crossing.tscn` and its scripts. From the back:

| z | What |
| --- | --- |
| -40, -38 | The sea, its small crests |
| -37, -36 | On the last crossing only, the coast and its lamps ([tres-luces](tres-luces.md)). `corriente` is dealt only out of island 2, so the two are never up together |
| **-37** | **The breakers** |
| -35, -32, -31 | The wake, the towed raft, what floats by |
| -30 | Rocks, debris, pieces |
| -29, -28 | The lighthouse's beam, the true and the false lights |
| -25, -24, -23 | The swell; the cutter with its light, the fisherman; the sail |
| -21 to -18 | The deck, what is fitted on it, the water of a leak, the mast, who rides along |
| -17 | Hits and bolts; **the water thrown at the hull**, after them |
| 0 | Riders, swimmers, fins and other animals |
| 1 | **The water round a swimmer** |
| 10 | The weather |
| Layers 1 and 3 | The night's dark; the HUD |

So nothing that matters is ever under them: not a rock, a piece, a fin, a swimmer, the cutter or its light. Only the water round a swimmer goes over somebody, and it has nothing where the head and the shoulders are: it comes up beside them and passes under the chin.

## At night and in a blow

- **They are seen outside the raft's circle by their lightness, and have no circle of their own.** The node's `modulate` is `Color.WHITE.lerp(Color(1.62, 1.57, 1.35), NightFall.share(clock, LightTuning.standard()))`. The night's tint falls over it as over everything, so by day it does nothing. White foam away from light comes out at (95, 103, 140) on a sea of (9, 29, 70): 3.0 to 1. Without it, 1.7 to 1. Inside the circle it is 6.3 to 1, by day 5.3 to 1.
- **Nothing is added to `NightDarkness.sea_glints()`.** Ten circles more would light the sea on that side, where the raft goes to hide from the cutter, and would make the breakers look like lamps.
- The water thrown at the hull and round a swimmer has the same `modulate`.
- **In a blow** the rain falls over them and the sky's tint is on them: 4.1 to 1 under the rain. Nothing changes. The rain slants and is one pixel wide; the crests lie flat.
- **With flashes reduced** (`HurtCues.reduce_flashes`), `modulate` is also multiplied by `SeaThrows.SOFT`, as all the other thrown water is.

## When something is in them

- **The hull.** While `side * steer.position >= 5` and the vessel is whole, that is, while the toll runs, water goes up on that side once a second, with the toll's knock: frame 0 as `elapsed_s` passes each whole second. Its place is the side of `CrossingRide.drawn_rect(crossing, index)`, at the middle of its height, moved by `CrossingRide.at` like the deck. It serves every hull: raft and boats have theirs, and on boards it is at the outermost board of that side only.
- **A swimmer** beyond `edge_x` has theirs half a second after the hull's. Whichever way they face, the eyes stay clear in all three frames. It is only a drawing: the water takes nothing from them there that it does not take elsewhere.
- From the second in which the raft comes out of them nothing more is thrown; a frame that has begun ends.

## Told apart from the other white things

![The swell, the shore, a rock, something falling in, the wake, a fin; to the right, the breakers](boards/rompientes_al_lado.png)

| | How it is told |
| --- | --- |
| The swell | One wall from north to south, the whole height of the sea, and it crosses. The breakers lie from east to west, in ten rows, and stay |
| The last crossing's shore | An even line with land on it, at the top. Never on the same crossing |
| A rock's ring, a piece's ring | A dashed line under something with a black outline, coming down the sea. The breakers have no outline and nothing in them |
| The wake | Two dotted lines behind the hull |
| A fin | Dark, upright, outlined, alone |
| Something that falls in | One splash with a ring round it, once |
| The rain | Thin, slanted, everywhere |

## The other four headings

Each was read for something the game cannot show. There is no sheet to paint.

| Heading | What it uses |
| --- | --- |
| `neblina` | `FogOverlay` with its round at 5 tiles or 4, the rocks and the rows at sea. A rock that is heard and not seen has **no mark**, on purpose: one hears that something comes and from which side, not in which lane. The words say it on the row |
| `neblina`, the lookout | The mark of today (`CrossingHazards._draw_early_mark`, yellow with its dark line) with one row more, in another place: see below |
| `turbonada` | The squall of today, and `rain_cup` (`items/rain_cup.png`) in the bag |
| `avioneta` | The plane (`structures/avioneta.png`), its box under the parachute (`structures/paquete_avioneta.png`), and the American cutter afterwards |
| `visita` | The players' own fire on the far point; the dinghy on the sand with its oars laid in it and nobody aboard (`creatures/dinghy.png`, third frame, `beached`); at sea, its deck (`structures/chalupa_deck.png`) |

![The fog at sea: alone, a rock heard on the left; a lookout at the bow, by day and at night](boards/rompientes_neblina.png)

**The lookout's mark goes over the fog.** Where it is drawn today (z -30) the fog covers it whole. On this crossing it is drawn by a child node at z 11, `z_as_relative` off: `x` is its lane's, as now, and `y = eye.y - sqrt(r * r - d * d)`, where `eye` is the body the fog is drawn round, `r` the round in pixels (64 with company) and `d` the smaller of `abs(x - eye.x)` and `0.8 * r`. `y` is the top of its first row.

**There it is an arrowhead with its point**: four rows, 7, 5, 3 and 1 px wide, each 2 px high, `HudStyle.SUN` with 1 px of `HudStyle.OUTLINE` round it, so 9 x 10 px in all. Three rows are enough at the edge of the sea, where today's mark stays as it is. In the middle of the screen, a body's length from the raft, three rows and a flat foot are a yellow cup in the water, to be picked up.

**At night it has the breakers' `modulate`** (the same line, by the night's share), under the night's tint: (154, 166, 51) with its dark line, on a fog of (68, 86, 143), 2.6 to 1. Without it, 1.2 to 1. By day its dark line stands on the fog at 7.9 to 1. So its shape tells it at both hours. Reduced flashes change nothing in it: it does not flash.

**What the round's number means to the eye.** `fog.gdshader` is all grey at the round's number and clear from 0.58 of it inward. So a rock is a grey shape from about four fifths of the round and plain from three fifths. The row has called it before that.

## What the code has to give

- `CrossingBreakersLook` (`scenes/crossing/crossing_breakers_look.gd`): a `Node2D` in the group `art_view`, `z_as_relative` off, z -37, on a crossing that slides; the rule above from `elapsed_s`; `modulate` by the night's share; nothing once the crossing is finished. It is the node `Breakers` of `data/crossing_rompientes.txt`, with the sheet as its exported `texture`. Two children of its own, `z_as_relative` off: `AtTheHull`, the water at the hull (z -17), and `RoundSwimmers`, round each swimmer (z 1).
- It draws to the view's edge, and not only inside `sea_rect()`, which ends at x 512.
- In `CrossingHazards`: the lookout's marks over the fog, by the line above, with four rows and the night's `modulate`, when `Crossing.sight_tiles()` answers. The marks at the sea's edge keep their three.
- In `tools/art/mood_fx.json`: the row. In the `License.txt` of `tools/art/fixes/mood/` and of `game/assets/art/sea/`: `rompientes.png` in a block of our own work, painted by `docs/v2/art/painters/rompientes.py`.

## Easy to undo by mistake

- **They do not scroll with the sea.** Foam that comes down at the sea's pace is one more thing to dodge.
- **The lace holds at the edge until the next crest.** Empty that first column and for a second at a time nobody can say where danger begins.
- **A crest breaks outward from the raft**, 0.18 s a piece. All at once it is a row of teeth; toward the raft it looks as if it came for you.
- **Rows start by `row * 5 % 8` eighths of the period.** In order, the whole side moves like a comb.
- **34 px a piece, and not 48.** The pieces lie over each other; end to end there is a gap in the same place in every row.
- **The holes in the lace are long, flat and none like the next.** Round or even they are a chain, a net or a ladder.
- **The rising crest has no dark line under it**, or it is a plank to pick up.
- **The first piece, falling, has a blunt end by the raft.** With a tail it is a white animal.
- **Every other end of a fallen piece comes apart in flat shreds**, 9 columns of them, which the next piece covers when there is one. Cut straight, a piece with no neighbour is a block; drawn out to a point, it is the animal again.
- **The water that falls back at the hull is loose flecks**, none over 3 px, none touching another or right under one. Joined they are boxes and letters.
- **The water round a swimmer keeps its row 7 on the ring.** Four pixels higher it goes over the eyes, and that is somebody going under.
- **No outline.** A dark line round foam makes a thing of it, and everything outlined out there can be hit or picked up.
- **Drawn for the right.** For the left mirror the place and the picture both: with the picture alone the crests have their corner on the wrong side.

## What of the spec it answers

- `art-pass`, "The breakers": from 7 tiles off the line to the screen's edge, on the side of the current; rows of foam that come and go in place; plain where they begin, by day, at night and in rain; over nothing that matters; no rock, piece or fin that looks like part of them; each peer by itself.
- `crossing`, "The sea that slides": the foam begins a tile past the vessel's limit and is seen from the first second. In them, the water at the hull says that the toll runs, and stops when it stops.
- `crossing`, "The lookout's earlier warnings" and `weather-daynight`, "Fog on screen": the mark at the edge of the clear round, over the fog, by day and at night.

## Decided here

- **Ten rows breaking each at its own moment**, and not one line of surf along the edge: a line from north to south is the swell, or a beach.
- **Lightness and not lamps at night.**
- **Water at the hull once a second, with the knock**, and not all the time: it is the toll that one sees.
- **The row and what people say need nothing here.** Both have their dark box and read over the foam (`rompientes_pantalla_dentro`).
