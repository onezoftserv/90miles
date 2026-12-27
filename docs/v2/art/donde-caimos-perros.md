# ¿Dónde caímos?: the dog beach

![The picture with 9 people](boards/caimos_perros_9.png)
![With 4](boards/caimos_perros_4.png)
![With 1](boards/caimos_perros_1.png)

The pale box is where the caption lies with the longest words any ending writes: picture px x 46 to 274, from y 116. With this place's own lines it starts at y 128. Everybody's soles are at y 95 or above, and the lowest paw is at y 101.

![The whole screen, with the game's card and the place's first page](boards/caimos_perros_pantalla.png)
![The sheet](boards/caimos_perros_hoja.png)
![The pieces beside a person, by day and in the picture's light](boards/caimos_perros_cerca.png)

Painter: `python3 -I docs/v2/art/painters/caimos_perros.py` (with `caimos.py`, which puts the picture together as the game does, and `caimos_a.py` for the card and its words). It stops if a colour or an edge breaks the rules. The bare ground, `data/landfall_perros_ground.png`, is a capture of the game.

## The drawings

One sheet, `sheets/landfall_perros.png` (192×92), which becomes `game/assets/art/endings/landfall_perros.png`. The data, `data/landfall_perros.tres`, goes beside it as it is, and names it. Its credit, as our own work, goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The parasol, pink and cream, with its foot | 0, 0, 82, 66 | 92, 70 | y-sort: behind the dachshund and the lady | never flip: the light comes from the left |
| The sign: a paw, four toes and a pad | 84, 0, 34, 38 | 22, 58 | y-sort | front |
| The poodle | 120, 0, 29, 22 | 24, 102 | y-sort | right, at the bowls |
| The lady of the dachshund, bending | 150, 0, 32, 32 | 140, 85 | y-sort | left, at hers; never flip |
| The towel laid out, a bone on it | 84, 42, 66, 24 | 98, 88 | `flat`: under the parasol's foot, the dachshund and the bowls | seen from above |
| The fat dog, sitting, with a scarf | 152, 42, 34, 22 | 297, 85 | y-sort | left, at whoever arrives; never flip |
| Five dog bowls in a ruled line, a bone on each, water and ice | 0, 68, 89, 13 | 104, 101 | y-sort | front |
| The dachshund, the star | 91, 68, 29, 18 | 111, 84 | y-sort: in front of the towel and the parasol | right, at her; never flip |
| Four folded towels | 122, 68, 26, 24 | 54, 77 | y-sort | front |
| A little radio | 150, 76, 15, 13 | 50, 97 | y-sort | front |
| A chewed ball | 168, 76, 7, 7 | 170, 98 | y-sort | any |

**The shadows** are the game's own, as flat props: `shadow_64x12` on (96, 74) under the parasol, laid before the towel; after it, `shadow_12x7` on (150, 86) for the lady, `shadow_23x5` on (25, 104) for the poodle and `shadow_30x11` on (297, 88) for the fat dog. The dachshund has none: he stands on his towel.

**The plants** are cells of the game's `terrain/low_plants.png`, a group of four in each lower corner, beside the caption:

| Plant | Cell | Stands on |
| --- | --- | --- |
| Grass | 80, 0, 16, 16 | 13, 148 and 307, 146 |
| Dry grass | 96, 0, 16, 16 | 7, 158 and 314, 156 |
| Creeper in flower | 112, 0, 16, 16 | 25, 154 and 304, 160 |
| Creeper | 128, 0, 16, 16 | 16, 163 and 296, 152 |

**The ground** is in the `.tres`: two rows of sea and shallows, then ten of sand. **The tint** is the four places' `Color(0.86, 0.8, 0.92)`. **Lights:** four small lamps at the ends of the parasol's ribs, (60, 40), (79, 42), (103, 42), (122, 40).

**The party:** first row centred on (226, 76), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. **Their footprints** (`trail`) come from the water's edge: (290, 41), (276, 47), (262, 54), (244, 66), (232, 74), one every 7 px. With 9 people the first ones still show.

**Who the lady is:** her prop carries `host = &"duena_salchicha"`. `EndingPropData` learns the field `host: StringName`, empty by default, in `donde-caimos` 4.1, before this file goes in. It is the plain name of who a still shows, so a test can ask each place for a host, in `hosts` or in a prop. She has no look file and the game gets no part of her: only her still is used.

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_perros.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_perros.png", "frame": [192, 92], "frames": [[{"hand": "estampa_landfall_perros.png"}]],
 "loose": [{"rows": [42, 65], "colours": ["#cdc5b3", "#e6bf88", "#d77bba"]}]}
```

The loose colours are the edge of the towel laid out, which has no dark line on purpose: it lies flat on the sand.

## Easy to undo by mistake

- **No dog is as tall as a person.** A person is 28 px, the poodle and the fat dog 22, the dachshund 18. The game's own dog is 20.
- **The lady is a prop, not one of `hosts`**: bending is not a pose a look has. If she goes into `hosts` as well, there are two of her.
- **Her hat stops short of the dachshund's nose.** One step closer and the two outlines become one blot.
- **The fat dog looks at the party, the other two do not.** He is the only one who noticed that somebody arrived.
- **The dogs are clean**: a collar, a scarf, a bow. No rib, no patch, no flea. They look better kept than anybody who arrives.
- **The two cubes of ice lie side by side in each bowl.** One at each end, they are a frog's eyes.
- **The bone on the bowls is 7 px long and thin.** Shorter and thicker, it is a letter H.
- **The red bowl and the blue one are not neighbours**: with the white bones they would make a flag.
- **The lower corners are plain sand in the rows**, with the plants as props. A single cell of dune in the rows is a pale blob.
- **The sign has only the paw.** No crossed-out person, no word. The bone is where the towel would say CAMPEÓN.
- **The row step is (0, 16), not the endings' (9, 14)**, which hides four faces with 9 people.
- **Nothing that matters is under y 104**, only sand and plants.

## What of the spec it answers

`art-pass`, "The places' pictures": sand and the water's edge, a parasol with a row of bowls and folded towels, a sign with a paw, three dogs of three kinds, one of them a dachshund, a lady bending over hers, like nobody else in the game; the light before sunrise; the sand they walked up from, with their footprints; no vessel, no chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole and clear of the lady, the dogs, the props and the caption. `EndingArtData.problems()` is empty.

## Decided here

- **No chair, although the lines name one.** `lines.md`, first scene, 2: «Y salen agua con hielo, una silla y una toalla que dice CAMPEÓN». The spec forbids an empty chair and a word that is read. The two say it, the picture does not show it, and nobody will miss them.
- **The three dogs are new drawings.** The game has no dachshund and no poodle, and its stray is thin. The fat one is that stray's kind and colours, fed.
- **The dachshund is 27 px long without his line.** With 22 the back is too short for the joke.
- **Lamps on a parasol.** The four places keep a lamp lit at this hour, and a beach has no other place to hang one.
- **Added, not in the spec:** the radio («musiquita suave»), the ball, and a slice of lime in the middle bowl.
- **The picture needs no line of code but the field**: everybody stands on the game's own sand, so the shadows show.
