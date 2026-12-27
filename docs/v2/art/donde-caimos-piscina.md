# ¿Dónde caímos?: the hotel pool

![The picture with 9 people](boards/caimos_piscina_9.png)
![With 4](boards/caimos_piscina_4.png)
![With 1](boards/caimos_piscina_1.png)

The pale box is where the caption lies with the longest words any ending writes: picture px x 46 to 274, from y 116. With this place's own lines it starts at y 128. Everybody's soles are at y 101 or above and the water of the front row at y 102. The two plants stand lower, outside the box.

![The whole screen, with the game's card and the place's first page](boards/caimos_piscina_pantalla.png)
![The sheet](boards/caimos_piscina_hoja.png)
![The pieces beside a person, by day and in the picture's light](boards/caimos_piscina_cerca.png)
![The eight places as thumbnails: golf course, marina, coffee window, dog beach; pool, line, movie, birthday; and at real size](boards/caimos_ocho.png)

Painter: `python3 -I docs/v2/art/painters/caimos_piscina.py` (with `caimos.py`, which puts the picture together as the game does, `caimos_a.py` for the card and its words, `sitios_a.py`, shared with the line outside the store, and the recipe `people_sitios_a.json`). It stops if a colour or an edge breaks the rules. The bare ground, `data/landfall_piscina_ground.png`, is a capture of the game. `sitios_a.py` paints the board of the eight; it reads the other places' boards, so it runs after them.

## The drawings

One sheet, `sheets/landfall_piscina.png` (320×219), which becomes `game/assets/art/endings/landfall_piscina.png`. The data, `data/landfall_piscina.tres`, goes beside it as it is, and names it. Its credit goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`: our own work but for the teacher's head, painted over the game's `body_woman`, MetroCity (JIK-A-4, CC0). So `art/endings/landfall_piscina.png` also goes in the row "Player character parts" of `game/assets/CREDITS.md`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The terrace: tiles, the low white wall with the way up from the sand, the pool full to its edge, three places where it runs over | 0, 0, 320, 153 | 160, 180 | `flat`, laid first | never flip: the pool runs out of the picture on the left |
| A sunbed with its towel rolled, used seven times | 180, 153, 16, 27 | 5, 47, 69, 111, 133, 175 and 197, all on y 50 | y-sort: in front of the wall | front |
| A pillar with its lantern, used four times | 196, 153, 11, 28 | 26, 90, 154 and 218, all on y 41 | y-sort | front |
| The trolley: seven folded towels in a tower, three rolled ones on the shelf | 208, 153, 33, 46 | 282, 55 | y-sort: beside its man | never flip: the light comes from the left |
| The back row of the class, five | 0, 153, 180, 33 | 90, 82 | y-sort: behind the front row | never flip: they reach to our left |
| The front row, six | 0, 186, 180, 33 | 90, 103 | y-sort: in front of the back row | never flip |
| The teacher, one knee up | 242, 153, 34, 42 | 195, 92 | y-sort | left, at her class; never flip |
| A plant in a white pot, used twice | 278, 153, 40, 52 | 21, 166 and 299, 166 | y-sort | front |
| The man of the towels, `el_de_las_toallas` | parts below | 306, 52, pose `idle_down` | y-sort | front |

**The shadows** are the game's own, as flat props after the terrace: `shadow_12x7` on (199, 94) for the teacher, `shadow_30x11` on (283, 58) under the trolley, `shadow_23x5` on (22, 167) and (300, 167) under the plants. The shade of the sunbeds is painted on the terrace.

**The ground** is in the `.tres`: one row of sea, then eleven of sand. Only the first 27 px show. **The tint** is `Color(0.86, 0.8, 0.92)`, as in every place to land. **Four lights** (`lights`), one in each lantern: (26, 17), (90, 17), (154, 17), (218, 17). They are the four lamps this place shows from the sea.

**The party:** first row centred on (262, 82), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. **Their footprints** (`trail`) come from the water, through the gap in the wall and over the clean tiles: (240, 20), (240, 40), (246, 60), (258, 80), one every 7 px.

**Who they are:** the props carry `host`: `&"clase_atras"`, `&"clase_alante"`, `&"profe"` (the field `EndingPropData.host` of `donde-caimos` 4.1). They have no look files and the game gets no parts of them: only their stills are used.

**His look** is `data/el_de_las_toallas.tres`, for `game/scenes/npc/looks/`. His parts are `hair_toallero` (a flat top as square as his towers, and his eyes on his pad), `outfit_toallero` (white polo and white shorts with a turquoise edge) and `item_libretica` (the pad and its pencil), in `sheets/people/`, each with its `.tres`, for `game/assets/art/characters/parts/`. The recipe's entries go into `tools/art/companions.json` ("parts" and "clothes"), and the new ids into the [closed lists](README.md): `hair_toallero`, `item_libretica` (`COMPANION_PARTS`), `outfit_toallero` (`CLOTHES`), and all three in `SHIPPED`. In the `License.txt` there the head and the pad are our own work, and `outfit_toallero`, cut from the game's `outfit_tee_shorts`, goes in MetroCity's block. His nearest neighbour is Ramón, 167 px different in the closest of the three views (the rule asks 60).

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_piscina.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_piscina.png", "frame": [320, 219], "frames": [[{"hand": "estampa_landfall_piscina.png"}]],
 "loose": [{"rows": [0, 152], "colours": ["#ffffff", "#cbdbfc", "#e6bf88", "#9badb7", "#a8a091", "#fae8c4", "#cdc5b3",
            "#3bb8cf", "#8be8e0", "#62d5d8", "#847e87"]},
           {"rows": [153, 218], "colours": ["#8be8e0", "#cbdbfc", "#ffffff", "#3bb8cf", "#4fc7d1"]}]}
```

The loose colours are the edges with no dark line on purpose: the terrace runs out of the picture, and water never has a line.

## Its lights on the coast

![The pool and the line, lit and chosen, by day and by night](boards/luces_a_grupos.png)
![The eight places, by day and by night, at 5x and at real size](boards/luces_ocho.png)
![Two whole screens](boards/luces_a_pantallas.png)
![Going out: lit, ember, afterglow, dark; and the chosen one](boards/luces_a_apagarse.png)

`sheets/costa_luces_a.png` (240×48) has two rows of the cells of `costa_luces.png` ([tres-luces.md](tres-luces.md), "One place more"): what stands there, lit, chosen, ember, afterglow, each 48×24 with column 24 on the lane. **The pool is its first row** (y 0 to 23), [the line](donde-caimos-cola.md) the second. Painter: `python3 -I docs/v2/art/painters/luces_a.py`.

| | |
| --- | --- |
| Its lamps (middles, columns and rows of its cell) | Four, evenly spaced: 9, 19, 29 and 39, row 3 |
| What sets them apart | 10 px from one to the next and high up, on pillars. The marina's six are 7 px apart and low; the dog beach's four are small, two and two |
| What stands there | The terrace's wall with its pillars, the only white thing on the coast, and a thread of the pool's turquoise under it |
| `coast_pools` in `landfall_piscina.tres` (column, radius), when `tres-luces` has made the field | (10, 26), (24, 26), (38, 26) |

**How the rows of the four new places go in:** `sheets/costa_luces_ocho.png` (240×192) has them all already, in the order of `Landfall.IDS`: the first four, these two, the movie and the birthday. Copy it to `tools/art/fixes/mood/costa_luces.png`, over the one that is there. The row of `tools/art/mood_fx.json` becomes this one. Tried: it takes the sheet, and the pixels stay the same. `tres-luces` has named the file in `crossing.tscn` and credited it in the `License.txt` of `tools/art/fixes/mood/` and of `game/assets/art/sea/`: change its line there from four places to eight.

```json
{"source": "costa_luces.png", "to": "sea/costa_luces.png", "frame": [240, 192], "frames": 1, "colours": ["#000000", "#222034", "#37946e", "#3f3f74", "#4b692f", "#62d5d8", "#663931", "#6abe30", "#76428a", "#847e87", "#8a6f30", "#9badb7", "#ac3232", "#c08a5a", "#cbdbfc", "#d77bba", "#d9a066", "#df7126", "#e4b488", "#f6dcb4", "#ffedde", "#ffffff"]}
```

## What the code has to give

- `flat.z_index = -1` in `EndingPicture.build`, from `donde-caimos` 4.1: the terrace is a flat piece under everybody, and without that line it covers the party's shadows.
- `EndingPropData.host`, from the same task, before this file goes in.
- `EndingArtData.coast_pools`, from `tres-luces`, with the three circles above written into this `.tres`.

## Easy to undo by mistake

- **The sea and the pool both show, and the pool is the turquoise one.** The sea behind is two tones darker. The pool's water is `#62d5d8` with slow threads of `#8be8e0`; with the sea's own tones there is no joke.
- **The pool has no inner wall and three places where it runs over**, each with its puddle on the tiles. That is "full to the brim". The two bright threads in each say that it falls: without them it is a gap in the edge.
- **All the class reaches to our left and one does not**: the fifth of the front row. One is a joke; two are a class that does not know its steps.
- **They are strong and in better shape than anybody who arrives.** Thick arms, straight backs, laughing with their eyes shut, two teeth each or a line in a darker tone of their skin. The shade along the jaw of the two darkest is brown and not near black: there it is a beard. No wrinkle, no belly, nobody out of breath: nobody laughs at them.
- **The caps have flowers, and no two neighbours the same cap, skin and face.** The flowers are petals round a yellow middle that break the cap's outline; dots inside it are a pill.
- **The teacher turns her back on whoever arrives.** «La profe ni se vira». Knee up, arm over as theirs, and wool on her ankles.
- **The towels on the sunbeds are tight round rolls, always in the same place.** The canvas is green: in red, with the white and the turquoise, it is a flag.
- **The tower of towels is taller than its man.** Each towel has a fold line and a shade under it; without the fold line they are plates.
- **He looks at his pad and never up.** «Lo apunta sin levantar la vista».
- **No hotel is named and nothing has letters**, the pad included: a grey stroke.
- **The tiles are one tone with a thin joint.** Two tones in a chessboard are louder than eleven caps.
- **The footprints cross the clean tiles.** They are the only untidy thing in the place.
- **On the coast the wall is white and the lamps stand high.** In the dark tone of the others it is one more dock.

## What of the spec it answers

`art-pass`, "The places' pictures": a terrace of tiles, a clean pool full to its edge, sunbeds with their towels rolled, a trolley of towels with its man, two rows of ladies in flowered caps in the water with their teacher on the edge; the light of daybreak with the lamps still lit; the sand they walked up from, with the sea they left; no vessel, no empty chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole, and not one px of theirs over or under the hosts, the props or the caption.

`crossing`, "Three lights on the coast": four lamps, evenly spaced, like no other place by day or by night.

## Decided here

- **Both jokes are there from the first page**: the man of the towels at the right and the class at the left, since a picture does not change under its pages. The first scene is his and the second theirs.
- **Eleven ladies are seen and the line says twenty.** The pool runs out of the picture; the rest are there.
- **A sunbed is not an empty chair.** The spec forbids a chair that somebody is missing from. These have never had anybody in them, and each has its towel.
- **The teacher is painted in the sheet and has no look.** One knee up and one arm over is no pose of a look.
- **Added, not in the spec:** the wall with its four lanterns, which are the place's lamps, and the two combed plants.
