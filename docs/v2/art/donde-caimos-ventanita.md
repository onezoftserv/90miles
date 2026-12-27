# ¿Dónde caímos?: the coffee window

![The picture with 9 people](boards/caimos_ventanita_9.png)
![With 4](boards/caimos_ventanita_4.png)
![With 1](boards/caimos_ventanita_1.png)

The pale box is where the caption lies with the longest words any ending writes: picture px x 46 to 274, from y 116. With this place's own lines it starts at y 128. Everybody's soles are at y 93 or above.

![The whole screen, with the game's card and the place's first page](boards/caimos_ventanita_pantalla.png)
![The sheet](boards/caimos_ventanita_hoja.png)
![The pieces beside a person, by day and in the picture's light](boards/caimos_ventanita_cerca.png)

Painter: `python3 -I docs/v2/art/painters/caimos_ventanita.py` (with `caimos.py`, which puts the picture together as the game does, `caimos_a.py` for the card and its words, and `people_caimos_b.json`, the heads three of the stills are cut from). It stops if a colour or an edge breaks the rules. The bare ground, `data/landfall_ventanita_ground.png`, is a capture of the game.

## The drawings

One sheet, `sheets/landfall_ventanita.png` (320×244), which becomes `game/assets/art/endings/landfall_ventanita.png`. The data, `data/landfall_ventanita.tres`, goes beside it as it is, and names it. Its credit goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`: our own work but for the lady's head and the two who argue with the finger and with the open hands, painted over the game's `body_woman` and `body_man`, MetroCity (JIK-A-4, CC0). The one who laughs is all ours. So `art/endings/landfall_ventanita.png` also goes in the row "Player character parts" of `game/assets/CREDITS.md`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The shopfront: mint wall, awning, the lit window with its pastry case, machine and five cups, a door, a closed shutter | 0, 0, 320, 60 | 160, 60 | `flat`, laid first | never flip: the light comes from the left |
| The street: sidewalk of slabs, kerb, asphalt, the sand that reaches it | 0, 60, 320, 106 | 160, 166 | `flat`, second | front |
| The window's light on the slabs | 0, 204, 146, 40 | 99, 100 | `flat`, third: only over this street, in this place | never flip: its joints are the slabs' |
| The puddle and the wet prints that lead to it | 128, 166, 46, 38 | 208, 108 | `flat`, fourth: over the slabs, under everybody | front |
| The lady of the window, arms on the counter | 0, 166, 32, 26 | 86, 47 | y-sort. Nothing stands in front of her | front |
| The one with his index finger up | 32, 166, 32, 32 | 62, 81 | y-sort | right, at the other two; never flip |
| The one with both hands open | 64, 166, 32, 32 | 95, 83 | y-sort | left, at the finger; never flip |
| The one with his back turned, laughing, his thumb at the other two | 96, 166, 32, 32 | 128, 85 | y-sort | right; never flip: the thumb would point at nobody |
| Their table: a crate with four empty cups | 226, 166, 20, 18 | 111, 95 | y-sort | front |
| Yesterday's papers, tied with string, and the cat asleep on them | 248, 166, 20, 16 | 271, 67 | y-sort | front |
| A newspaper box: one photo, the sun over the sea, and two grey lines | 184, 166, 16, 23 | 296, 72 | y-sort | front |
| A plant in an oil tin | 204, 166, 18, 21 | 14, 68 | y-sort | front |

Under the three men lies the game's own `shadows/shadow_12x7.png`, as a flat prop, on (62, 82), (95, 84) and (128, 86).

**The ground** is twelve rows of sand. Only the last 14 px show. **The tint** is the four places' `Color(0.86, 0.8, 0.92)`. **Lights:** four bulbs under the awning (60, 23), (108, 23), (125, 23), (142, 23) and the two wall lanterns (15, 18), (211, 22).

**The party:** first row centred on (208, 74), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. Rows of 5 and 4 fall between each other by themselves.

**Who the four are:** each prop carries a `host`: `ventanera`, `cafe_dedo` (the finger), `cafe_manos` (the open hands), `cafe_risa` (the laugh). `EndingPropData` learns the field `host: StringName`, empty by default, in `donde-caimos` 4.1, before this file goes in. It is the plain name of who a still shows, so a test can ask each place for a host, in `hosts` or in a prop. They have no look files and the game gets no parts of them: only their stills are used.

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_ventanita.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_ventanita.png", "frame": [320, 244],
 "frames": [[{"hand": "estampa_landfall_ventanita.png"}]],
 "loose": [{"rows": [0, 165], "colours": ["#fae8c4", "#efcf9c", "#8be8e0", "#a8a091", "#696a6a", "#847e87", "#cdc5b3",
            "#2fa9c4", "#37946e", "#62d5d8", "#cbdbfc", "#d9a066", "#595652", "#e6bf88"]},
           {"rows": [166, 203], "colours": ["#847e87", "#9badb7"]},
           {"rows": [204, 243], "colours": ["#e6bf88", "#d9a066", "#efcf9c"]}]}
```

The loose colours are the edges with no dark line on purpose: the shopfront and the street run out of the picture, the puddle is water and the light is light.

## Easy to undo by mistake

- **One line of code is needed: `flat.z_index = -1` in `EndingPicture.build`.** A person's shadow has `z_index` -1, so today any flat piece covers it, and on a sidewalk that fills the picture the party floats. The golf course needs the same line. With it, the game's picture and these boards are the same, pixel by pixel.
- **The four hosts are props, not `hosts`.** Leaning, arguing and laughing are not poses a look has. If one goes into `hosts` as well, there are two of them.
- **The sidewalk is dark and the light is bright.** The slabs are `#a8a091` outside and `#efcf9c` in the light, with 4 px of half light round it. With slabs a tone lighter the light turns into an orange carpet, and the hour is no longer before sunrise.
- **The light is gold, not cream.** The tint is violet and turns cream into pink.
- **The light is a piece of its own**, so the street can be laid again in front of another shop. `otros-cuatro-sitios` does.
- **The lights keep clear of the lady's headscarf** (x 70 to 102). They are drawn over everything, people too, and a fifth bulb there burns on her forehead.
- **The finger is the index, never the middle one.** It is the last one of the fist: one line with the fist's outer edge (cell columns 29 and 30, rows 6 to 10), the closed fingers and the thumb all on the side of his face. One px of fist beyond it and it is the rude gesture, on several pages and in front of everybody. It is two px wide and a tone darker than the sleeve; with one px, or in the sleeve's tone, it is lost at 2x.
- **The one with a finger up has a moustache and no mouth**, and a gap between his brim and his hand. More than that does not fit in his face.
- **The lady's neckline is cut low**, two rows of skin under her eyes and her throat down to the third. With the white of her blouse right under them, eyes and blouse are one white shape.
- **The laughing one laughs with his eye**, shut in an arch, and with a dark open mouth with two teeth in it, under a grey moustache.
- **What hair he has keeps to his skull**: a fringe of 4 px from the ear to the nape. If it stands out behind, it is a loudspeaker or a bun, and it is seen before the laugh.
- **The machine's gauge has one upright needle.** A slanted one between two dark sides is a letter N.
- **The row step is (0, 16), not the endings' (9, 14).** With 5 and then 4 people, (9, 14) puts the second row almost exactly in front of the first and hides four faces.
- **The puddle is small and the same for one and for nine.** The joke is that she knows by the puddle, never who is wet.
- **The cups on the crate are four, one a round.** «Van por el cuarto».
- **No word, no price, no brand anywhere**, the newspapers and the tins included. The photo in the newspaper box is one scene from side to side and the grey lines are whole: in blocks of colour, two by two, they are a computer brand.
- **Nothing that matters is under y 112**, only street and sand.

## What of the spec it answers

`art-pass`, "The places' pictures": the sidewalk, the shopfront with its window open and lit, the counter with small cups, the lady inside and three people arguing in front, each like nobody else in the game; the light of daybreak with the lamps still lit; the sand they walked up from; no vessel, no chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole and clear of hosts, props and caption. `EndingArtData.problems()` is empty.

## Decided here

- **The party stands on the sidewalk**, to the right, looking at us. Everything that is said happens at the window, and from the sand nobody could smell the coffee.
- **The puddle is there from the first page**, although only the second scene names it: a picture does not change under its pages.
- **Added, not in the spec:** the crate with the cups, the newspaper box, the cat on yesterday's papers, the plant in its tin, the pastry case, the closed shop next door.
