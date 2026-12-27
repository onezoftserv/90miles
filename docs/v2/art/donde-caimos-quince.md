# ¿Dónde caímos?: somebody's fifteenth birthday

![The picture with 9 people](boards/caimos_quince_9.png)
![With 4](boards/caimos_quince_4.png)
![With 1](boards/caimos_quince_1.png)

The pale box is where the caption lies with the longest words any ending writes: picture px x 46 to 274, from y 116. With this place's own lines it starts at y 128. Everybody's soles are at y 101 or above, and the dance floor ends at y 103.

![The whole screen, with the game's card and the place's first page](boards/caimos_quince_pantalla.png)
![The sheet](boards/caimos_quince_hoja.png)
![The pieces beside a person, by day and in the picture's light](boards/caimos_quince_cerca.png)

Painter: `python3 -I docs/v2/art/painters/caimos_quince.py` (with `caimos.py`, which puts the picture together as the game does, `caimos_golf.py` for the lawn and the feet, and `caimos_a.py` for the card and its words). It stops if a colour or an edge breaks the rules. The bare ground, `data/landfall_quince_ground.png`, is a capture of the game.

## The drawings

One sheet, `sheets/landfall_quince.png` (336×218), which becomes `game/assets/art/endings/landfall_quince.png`. The data, `data/landfall_quince.tres`, goes beside it as it is, and names it. Its credit, as our own work, goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`. It also takes the lawn of the golf course from `landfall_golf.png` (`donde-caimos`) and the game's `structures/boda_radio.png`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The golf course's lawn, with nothing on it | `landfall_golf.png` 0, 0, 336, 147 | 160, 147 | `flat`, laid first | either |
| The canal: its far wall, dark still water with the lanterns in it, this side's coping. 8 px wider than the view on each side | 0, 0, 336, 40 | 160, 40 | `flat`, second | never flip: each lantern's light is under it |
| The dance floor, laid on the grass for one night | 146, 80, 124, 62 | 268, 104 (its right end is out of the view) | `flat`, third | never flip |
| The footprints over the grass and the floor: a bare foot of light sand a stride, the feet in turn | 112, 142, 150, 76 | 235, 142 | `flat`, fourth | never flip: they lead from the beach to the party |
| A wire between two poles with three paper lanterns, pink, cream and orange; used twice | 146, 40, 128, 40 | 64, 38 and 256, 38 | y-sort: behind everything | either |
| The table: the cake of four floors with a girl on top, the plates, and the foil of whoever takes some home | 84, 40, 62, 52 | 160, 52 | y-sort: behind the party | front; never flip |
| The arch of roses, its cloth tied back | 0, 40, 84, 68 | 44, 87 | y-sort: behind the girl and her father | front |
| The girl in her dress, one hand out to each side | 274, 40, 62, 48 | 44, 102 | y-sort: in front of the arch and of her father | front; never flip |
| Her father in a guayabera, with a tear and a smile at once, who takes her hand from as near as the dress lets him | 274, 90, 36, 31 | 75, 90 | y-sort: in front of the arch, behind the dress | left; never flip |
| The couple at the distance the aunt allows | 86, 92, 43, 29 | 240, 66 | y-sort | either |
| The couple that knows how: he turns her under his arm | 0, 108, 44, 30 | 290, 70 | y-sort | either |
| The one with no partner, who dances it whole with his eyes shut | 80, 122, 28, 30 | 252, 102 | y-sort | left; never flip |
| The aunt who counts them on her fingers | 46, 122, 32, 32 | 222, 100 | y-sort | front, her hand to the party; never flip |
| The radio on its crate, the wedding's | `structures/boda_radio.png`, whole | 306, 100 | y-sort | front |

**The shadows** are the game's own, as flat props after the footprints: `shadow_64x12` on (46, 105) under the dress and on (162, 55) under the table; `shadow_12x7` on (80, 92) for the father, (221, 102) for the aunt, (253, 104) for the one alone, (229, 68) and (249, 68), (278, 72) and (304, 72) for the four who dance.

**The ground** is in the `.tres`: ten rows of sand, one of sand and shallows, one of shallows. Only the last 30 px show. **The tint** is `Color(0.86, 0.8, 0.92)`, as in every place to land. **Six lights** (`lights`), one in each lantern: (22, 8), (64, 10), (106, 8), and (214, 8), (256, 10), (298, 8). They are the six lamps this place shows from the sea, three and three with the table in the gap.

**The party:** first row centred on (152, 80), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`.

**The footprints** are two halves of one walk, as on the golf course and for the same reason: the game's dark marks are for sand, and on grass they are drops of blood. On the beach `trail`, from (302, 170) to (301, 148); from there the painted piece, over the turf's edge, up the lawn, **across the dance floor between the couples**, and to the feet of a lone player, the last one at (162, 80).

**Who the three are:** the girl, her father and the aunt carry their `host`: `&"quinceanera"`, `&"padre_quince"`, `&"tia_quince"` (the field `EndingPropData.host` of `donde-caimos` 4.1). They have no look file and no part of theirs goes into the game: she fills 62 px of dress, he reaches over it and the aunt counts, and no pose does any of the three. The couples and the one alone have no `host`: nobody asks for them.

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_quince.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_quince.png", "frame": [336, 218], "frames": [[{"hand": "estampa_landfall_quince.png"}]],
 "loose": [{"rows": [0, 39], "colours": ["#2a5578", "#306082", "#3f3f74", "#595652", "#696a6a", "#847e87",
                                         "#a8a091", "#cdc5b3", "#ffffff"]},
           {"rows": [40, 217], "colours": ["#663931", "#8f563b", "#d9a066", "#e4b488", "#eec39a", "#efcf9c", "#fae8c4"]}]}
```

The loose colours are the edges with no dark line on purpose: the canal and the dance floor are ground, and a footprint lies on it.

## Its lights on the coast

![The movie and the birthday, lit and chosen, by day and by night; then with the first four at 4x and at real size](boards/luces_b_grupos.png)

`sheets/costa_luces_b.png` (240×48) has two rows of the cells of `costa_luces.png` ([tres-luces.md](tres-luces.md), "One place more"); [the movie's page](donde-caimos-pelicula.md) says how they go in and has the whole screens. **The birthday is its second row** (y 24 to 47).

| | |
| --- | --- |
| Its lamps (middles, columns and rows of its cell) | Six, three and three: (9, 4), (14, 5), (19, 4), and (30, 4), (35, 5), (40, 4): 5 px apart, with a gap of 11 |
| What sets them apart | Two short wires with a gap, high up, each lamp hanging and not standing. The marina's six are one even row, low, 7 px apart |
| What stands there | The poles and their wires, the cake on its table in the gap, a strip of grass |
| `coast_pools` in `landfall_quince.tres` (column, radius), when `tres-luces` has made the field | (14, 26), (35, 26) |
| The `mood_fx.json` row of `costa_luces.png` | Its frame grows by 24 px for this row, and its colours by `#cbdbfc`, `#d77bba`, `#d9a066`, `#df7126` and `#ffffff` |

## What the code has to give

- `EndingPropData.host` and `flat.z_index = -1` in `EndingPicture.build`, both from `donde-caimos` 4.1. Without the second the lawn covers the party's shadows.
- `endings/landfall_golf.png` in the game: the lawn is its first region.
- `EndingArtData.coast_pools`, from `tres-luces`, with the two circles above written into this `.tres`.

## Easy to undo by mistake

- **The dress is as wide as two people are tall.** 60 px at the hem, and she is laughing. Nobody can stand nearer than her father does, and his arm is as long as it takes. If either moves, their hands part: they meet at (59, 74).
- **She comes out of the arch, she does not fit through it.** It opens 46 px at its foot.
- **The father's tear goes with his smile**, two teeth under his moustache. With his mouth shut he is only sad; with a white row of teeth he is a mask.
- **Two couples and one alone are the count.** Two and a half here, thirteen and a half in the line: the rest are out of the view. A third couple, or a partner for him, and the aunt is wrong.
- **He dances with his eyes shut and his arms round nobody.** With his eyes open he is somebody asking for help.
- **The couple at arm's length looks at each other's nose and no closer.** That is the aunt's work.
- **The footprints cross the dance floor.** It is the joke with no words, as on the green. Do not lead them round it.
- **The dance floor is one tone with thin seams.** In squares of two woods it is louder than whoever dances on it.
- **The lanterns are wider than tall, with a cap above and below and nothing hanging.** With a tassel they are balloons with their basket.
- **Six, three and three, with the table in the gap**: the coast shows the same.
- **The arch starts under the lanterns and hides none.** Its bow is at y 20 and the lowest lantern ends at y 17.
- **The cake is whole, the girl on top too, and its cloth ends at y 51**; the highest hair of the party starts at y 54.
- **The cake is white and the cloth is pink.** The other way round it is one more dress.
- **It is not the wedding.** No white dress and no two rings: a crown, one girl in pink, her father's hand.
- **Nothing that matters is under y 105**, only lawn, beach and the first footprints, which pass to the right of the words.

## What of the spec it answers

`art-pass`, "The places' pictures": the golf course's lawn with no golf, a flowered arch, a table with its cake, paper lanterns, a canal wall behind, the girl in pink with her father, an aunt counting and two couples; the light of daybreak with the lamps still lit; the sand they walked up from, with the sea behind it; no vessel, no empty chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole and clear of the family, the couples, the props and the caption. `EndingArtData.problems()` is empty.

## Decided here

- **The arch is new and not the wedding's.** `boda_arco.png` has a string of little lamps of its own, and here six lights are counted from the sea; it is also 8 px taller, and would stand over the lanterns.
- **A dance floor on the grass**, which the change does not name. It says where the party is danced, and it keeps four people and their shadows off the lawn's tufts.
- **The one with no partner is painted.** The art spec names two couples; the first scene is about the half that is missing, and with him in sight the line needs no reading twice.
- **On the table there is a pile of plates and two dishes under foil**: «y manda a traer un plato, y después otro, y después uno pa' llevar».
- **The radio is the wedding's**, on its crate. A waltz that keeps starting over needs something to start it.
- **It needs `donde-caimos` first**, for the lawn (a region of `landfall_golf.png`) and `flat.z_index = -1`: without that line of code everybody floats over the grass.
- **The aunt's hair is orange and the lanterns repeat it.** She dyed it for today.
