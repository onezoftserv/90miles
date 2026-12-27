# How it looks: the coast and its three lights (`tres-luces`)

Design only: nothing here is in the game yet. Painter: `docs/v2/art/painters/luces.py`. Spec: `openspec/changes/tres-luces/`.

The sheets are finished: copy the bytes. The painter also writes the nodes that hold them. All positions are pixels of the 640x360 view; on a crossing the camera does not move, so world and screen share one ruler (the deck's middle is at 320, 180 and the sea's top edge at y 4).

## The boards

![By night, 2x](boards/luces_pantalla_noche.png)

| Board | What it shows |
| --- | --- |
| [luces_grupos](boards/luces_grupos.png) | Golf course, marina, coffee window, dog beach: at 6x by day and by night, then at real size |
| [luces_pantalla_dia](boards/luces_pantalla_dia.png) | Whole screen at 2x by day, the hints on the row, the mark ahead |
| [luces_pantalla_noche](boards/luces_pantalla_noche.png) | Whole screen at 2x by night, the mark under the left light |
| [luces_pantallas](boards/luces_pantallas.png) | Six screens at 1x. Left: day, mark left; norte, mark right, large letters; a second raft's one light. Right: night, mark ahead; the other two going out; the reef's rocks in front of the coast |
| [luces_tira](boards/luces_tira.png) | The whole strip at 2x by day, by night and in a norte |
| [luces_apagarse](boards/luces_apagarse.png) | At 5x, a row a place: lit, ember, afterglow, dark; the last column is the chosen one |

The words in the screens are the game's own font, as the HUD would write them. No drawing has letters.

## Which lamp is which

What a player sees from the sea is what they find ashore: the lamps are the ones of the place's own picture, as many, as far apart and as high.

| Place | Its lamps (middles, columns of its cell) | Ashore (`donde-caimos-*.md`) | What stands there |
| --- | --- | --- | --- |
| Golf course | Two, 22 px apart: 14 and 36, row 8 | The left one is the headlamp of the man's cart; the right one is at the foot of the flag. There even the hole has a light | The cart, the flag, the lawn in stripes |
| Marina | Six, 7 px apart: 6 to 41, row 8 | The six lamp posts of the dock. The picture leaves the party a wider gap in the middle; from the sea they are one even row | The dock on its piles, five masts |
| Coffee window | One, 11 px wide: 19 to 29, rows 5 to 7 | The hatch where the lady serves, with its counter under it | The awning, scalloped and striped |
| Dog beach | Four small ones, two and two: 11, 16, 24, 29, rows 5 and 6 | The four that hang from the edge of the parasol | The parasol, the poodle, the sand. In the picture the sea is behind them, so from the sea left and right change places |

## The drawings

`lane_x = deck_center().x + (lane - steer.position) * 16 + CrossingRide.slip_px()`, rounded to a whole pixel, for lanes -4, 0 and 4. With the raft on its line that is 256, 320 and 384.

| Drawing | Sheet and cell (x, y, w, h) | Anchor | Frames | z | Flip |
| --- | --- | --- | --- | --- | --- |
| The coast | `costa.png` (0, 0, 640, 24) | Its top left pixel at (`lane_x(0) - 320`, 43). The land meets the sea on row 12, y 55. Draw it again 640 px to each side: it repeats with no seam | 1 | -37 | never |
| Golf course, what stands there | `costa_luces.png` (0, 0, 48, 24) | Every cell of this sheet: column 24 on `lane_x`, so the top left pixel is at (`lane_x - 24`, 43) | 1 | -37, after the coast | never |
| Marina, what stands there | (0, 24, 48, 24) | same | 1 | same | never |
| Coffee window, what stands there | (0, 48, 48, 24) | same | 1 | same | never |
| Dog beach, what stands there | (0, 72, 48, 24) | same | 1 | same | never |
| Lamps lit | (48, row, 48, 24), rows 0, 24, 48, 72 in the same order of places | same | 1, steady | -36, unshaded | never |
| Lamps of the chosen one, longer light on the water | (96, row, 48, 24) | same | 1, steady | -36, unshaded | never |
| Ember | (144, row, 48, 24) | same | 0.12 s | -36, unshaded | never |
| Afterglow | (192, row, 48, 24) | same | 0.12 s | -36, unshaded | never |
| The mark | `costa_marca.png` (0, 0, 11, 7) | Its middle column (5) on `lane_x`: top left at (`lane_x - 5`, 63) | 1 | `CrossingHud`, layer 3 | same both ways |

Going out is lit 0.12 s, ember 0.12 s, afterglow 0.12 s, then only what stands there.

### How they get into the game

Copy the three sheets to `tools/art/fixes/mood/` and add these rows to `tools/art/mood_fx.json`; `mood.py` writes them to `game/assets/art/sea/`. Tried with these very rows: it takes all three, and the bytes stay the same. `"sea/costa.png"`, `"sea/costa_luces.png"` and `"sea/costa_marca.png"` go into the list of `tools/art/test_mood.py`, between `sea/cardumen.png` and `sea/crests.png`. It is our own work, to name in the `License.txt` of `tools/art/fixes/mood/` and of `game/assets/art/sea/`.

```json
{"source": "costa.png", "to": "sea/costa.png", "frame": [640, 24], "frames": 1, "colours": ["#222034", "#2a5578", "#2b93bd", "#306082", "#323c39", "#3bb8cf", "#3f3f74", "#45a9cf", "#4b692f", "#4fc7d1", "#8be8e0", "#8fe0f0", "#cbdbfc"]},
{"source": "costa_luces.png", "to": "sea/costa_luces.png", "frame": [240, 96], "frames": 1, "colours": ["#000000", "#222034", "#37946e", "#4b692f", "#663931", "#76428a", "#8a6f30", "#9badb7", "#ac3232", "#c08a5a", "#e4b488", "#f6dcb4", "#ffedde"]},
{"source": "costa_marca.png", "to": "sea/costa_marca.png", "frame": [11, 7], "frames": 1, "outline": "#222034", "colours": ["#222034", "#ffedde"]}
```

`costa_luces.png` goes in as one frame of 240x96 because `mood.py` only knows frames side by side in one row; the cells are the table's.

What names the three is `scenes/crossing/crossing.tscn`: `data/crossing_costa.txt` has the lines of its two new nodes, `Coast` with the sheets and its child `Lamps`, ready to paste. The mark is drawn by the HUD, which has no scene of its own, so `CrossingHud` takes that texture from `Coast` (`mark_texture`).

### One place more

A place's row in `costa_luces.png` is its number in `Landfall.IDS`: golf course, marina, coffee window, dog beach. The next four are painted already ([the hotel pool's page](donde-caimos-piscina.md) says how their rows go in). Any other place is:

1. One row more under the last, 24 px tall, with its five cells: what stands there, lit, chosen, ember, afterglow. In the painter: its name in `PLACES`, its lamps in `LAMPS`, its circles in `POOLS` and its drawing in `_stands`. The frame of the `mood_fx.json` row grows by 24.
2. Its circles for the night in its picture's file, `coast_pools` (below).

Its lamps stay between columns 6 and 41, with no gap of 30 px or more among them, and no other place has the same number at the same spacing. A lamp takes 7 px with its line, a small one 4: a row closer than 7 px needs the small ones.

## The order of drawing

From the back: sea (-40), crests (-38; the breakers of `mas-letra-chiquita` are at -37, never on this crossing), **coast and what stands on it (-37)**, **lamps (-36)**, wake (-35), the towed raft (-32), what floats by (-31), hazards (-30), the lighthouse's beam (-29), the true and false lights (-28), swell (-25), cutter (-24), deck (-20). The weather falls over all of it (10) and the night's dark is a layer of its own (1). The mark and the words are in the HUD (3).

- `CoastView` is a `Node2D` in the group `art_view`, `z_as_relative` off, z -37. It draws the strip and then each place's first cell.
- Its lamps are a child node at z -36 with a `CanvasItemMaterial` in `LIGHT_MODE_UNSHADED`, as `scripts/light/window_lights.gd` has: the hour's tint does not touch them.
- Never put both in one node. What stands there must take the hour's tint like the land; unshaded, the cart and the lawn would shine in the dark.

### In the night's dark

`CoastView.glints()` gives these circles, one line more in `NightDarkness.sea_glints()`. Centre at (`lane_x - 24 + column`, 54); the radius is final, nothing is added to it. They are data of each place: `coast_pools` in its picture's file, a new field of `EndingArtData`, a `PackedVector2Array` of (column, radius), empty in the endings' own.

| Place | `coast_pools` (column, radius) |
| --- | --- |
| Golf course | (14, 26), (36, 26) |
| Marina | (9, 28), (24, 28), (38, 28) |
| Coffee window | (24, 28) |
| Dog beach | (14, 26), (30, 26) |

A place's circles go when its afterglow goes. With three lights there are at most 7 (8 with the places of `otros-cuatro-sitios`), of the 32 the shader takes.

`EndingArtData.lights` exists already and is something else: the points of light of the picture seen ashore. The coast does not read it.

## Where everything goes on the screen

The strip fits between the goal's row (y 32 to 42) and the progress strip (y 68), but the words do not. So while the coast is up, `CrossingHud` puts its strip and its row lower by `5 + Letra.row_px()`, 15 px or 21:

| | Small letters | Large letters |
| --- | --- | --- |
| The coast | y 43 to 66 | y 43 to 66 |
| The mark | y 63 to 69 | y 63 to 69 |
| The words, one row with their outline | y 70 to 81 (the letters stand on 79) | y 70 to 87 (the letters stand on 85) |
| The progress strip with the drift gauge | y 83 to 98 (68 without the coast) | y 89 to 104 |
| The row, one or two rows of text | from y 100 to 109 or 119 (85 without the coast) | from y 106 to 115 or 125 |

- `CrossingHud._drop_px` is there for this: `strip_rect()` and `line_rect()` add it already, for the HUD's note (`_note_drop_px`). Take the larger of the two. Both windows stay in `OUTSIDE_PANEL_GROUP`, so prompts and bubbles keep clear of them where they are.
- The words are centred on `lane_x`, in the HUD's font, `#ffedde` with the one-pixel `#222034` line that `FalseShoreView`'s own words have. No panel behind them.
- Widths, small and large: "the smell of coffee" 92 and 115, "the coffee window" 87 and 109, "mástiles sonando" 82 and 103. The light with the mark is always between x 224 and 416, so the words stay between x 166 and 474: clear of the meters and of the raft's chip (they end at 136) and of the teammates (from 526).
- Whatever the raft does, nothing of a place leaves x 136 to 503. The strip needs no clamp.
- The strip and the row are still over the raft: the player's head is at about y 150.

## What moves, and when

1. **The coast comes up.** It slides down from y -24 to y 43 in 2 s, easing out (quadratic), whole pixels, with its lamps lit. `FalseShoreView`'s lights stop being drawn 1 s in, when the new land is about to show under the goal's row.
2. **At 2 s** the mark and its words show, and the progress strip and the row step down, once. They stay there to the end of the crossing.
3. **While it is being chosen** the lamps do nothing. The mark and the words jump to the new light; they do not slide.
4. **When it is settled** the other two go out (0.36 s). In the same frame the chosen one changes to its cell with the longer light. It keeps its mark and its words.
5. **The reef's rocks** come down over the coast and not under it: 35 px a second, so each is in front of the strip for about 1.1 s, and in the first 0.35 s its foot is above the shoreline.
6. **A second raft with one light**: lane 0 alone, in its "chosen" cell, with the mark and the words. At the two side lanes nothing is drawn, nor what would stand there: just the strip.

## What the code has to give

- `CoastView` (`scenes/crossing/coast_view.gd`), with its lamps in a node of their own, its slide and its `glints()`. Its three exported textures are `strip_texture`, `places_texture` and `mark_texture`.
- In `CrossingHud`: the mark, the words under it, and the drop of the strip and the row.
- In `EndingArtData`: `coast_pools`.
- In `FalseShoreView`: `HORIZON_INSET_PX` 56 (its lights' line at y 60, its mark at y 64) and `LINE_DROP_PX` -16 (its words at y 44 to 53), and nothing drawn from 1 s into the slide. The progress strip does not move for it.
- In `tools/art/mood_fx.json`: the three rows.

## Easy to undo by mistake

- **Told apart by number and spacing.** Two far apart; six in one low row; one wide; two and two, small and high. The cart, the masts, the awning and the poodle only help, and so does their colour.
- **Lamps of one place are never 30 px apart.** The last of one place and the first of the next are 34 px apart or more in all 24 deals of these four, and 30 or more with the four of `otros-cuatro-sitios`. Farther apart, three places in a row read as one long string of lamps.
- **The lamps are the pale warm of `#ffedde` and `#f6dcb4`, never `#fbf236`**: that yellow is the false lights'. Only the movie shoot's are white.
- **Black ring round each lamp**: by day it is all that keeps a pale lamp from being lost in the pale haze.
- **The parasol's lamps are small and in two pairs**, with its foot between them. Even and large, they read as the windows of a bus.
- **Nobody stands in the coffee window.** At this size a head behind the counter turns the hatch into a mask.
- **The pale haze behind the land** is part of the strip: land is dark against light at every hour. Without it the coast disappears at night.
- **Nothing on the land is over 12 px tall**, and round the three lanes there is only low mangrove, because any place may be dealt to any lane. The tall things (flats, water tower, lifeguard hut, bridge, six equal houses) are off to the sides on purpose.
- **The flats and the water tower have no outline** and are in the far land's blue: with a line they come as near as the palms. `kit.problems()` is told so, and that the haze, the water, the lawn and the sand have no line either.
- **The strip moves with the lanes, pixel by pixel.** If it stood still, the lights would slide along the land.
- **Never flipped**: the three layers of a place (what stands, lamps, light on the water) share their columns.

## What of the spec it answers

- `crossing`, "Three lights on the coast": three groups on lanes -4, 0 and 4; steady; alike for everybody; told apart by number and spacing; where no panel covers them by day and by night; the mark with its words under the light; the other two go out; one light alone, ahead, for a later vessel.
- `design.md` D9: a low dark strip that reaches below the panels, and the first time anybody sees Florida. It is as flat as a table, and that is the joke: the first hill is a block of flats.
- `docs/ART_RULES.md`: master palette, whole alpha, one-pixel lines, no letters, no brand, nobody real.

## Decided here

- **The words go under the strip and the progress strip gives way.** Over the coast there is no room (the goal's row), and words beside the light would cover the next one.
- **Over the strip there is sea, not sky.** A sky up to the top edge was tried: the reef's rocks came down through it. No other view of the game's sea has a horizon.
- **What floats goes over the coast, and it shows.** The reef's rocks are the only thing that comes down while it is up (last screen of `luces_pantallas`). Putting the coast over the hazards was tried: rocks that come out from under Florida are worse.
- **The lamps are painted, not placed by code.** A place's data is its row of the sheet and its circles.
- **More than one circle a place**: one of 40 px round the whole group looked like a stage light, and the four places looked the same.
- **The sea goes on scrolling under the coast.** The strip has its own still water on rows 12 to 16, which hides where they meet.
