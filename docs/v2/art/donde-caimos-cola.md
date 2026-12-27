# ¿Dónde caímos?: the line outside the store

![The picture with 9 people](boards/caimos_cola_9.png)
![With 4](boards/caimos_cola_4.png)
![With 1](boards/caimos_cola_1.png)

The pale box is where the caption lies with the longest words any ending writes: picture px x 46 to 274, from y 116. With this place's own lines it starts at y 128. Everybody stands or lies at y 101 or above and the lowest thing, the telephone, ends at y 103.

![The whole screen, with the game's card and the place's first page](boards/caimos_cola_pantalla.png)
![The sheet](boards/caimos_cola_hoja.png)
![The pieces beside a person, by day and in the picture's light](boards/caimos_cola_cerca.png)

Painter: `python3 -I docs/v2/art/painters/caimos_cola.py` (with `caimos.py`, which puts the picture together as the game does, `caimos_a.py` for the card and its words, `sitios_a.py`, shared with the hotel pool, `caimos_ventanita.py`, whose street this is, and the recipe `people_sitios_a.json`). It stops if a colour or an edge breaks the rules. The bare ground, `data/landfall_cola_ground.png`, is the coffee window's: the same rows. The eight places side by side are on [the pool's page](donde-caimos-piscina.md).

## The drawings

One sheet, `sheets/landfall_cola.png` (320×140), which becomes `game/assets/art/endings/landfall_cola.png`. The data, `data/landfall_cola.tres`, goes beside it as it is, and names it. Its credit, as our own work, goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The store: dark panels, a neon line, the shutter down, a lit window of three panes with one telephone in it | 0, 0, 320, 60 | 160, 60 | `flat`, laid first | never flip: the telephone is over the dominoes |
| The street, **from the coffee window's sheet**, `endings/landfall_ventanita.png` | 0, 60, 320, 106 | 160, 166 | `flat`, second | front |
| The window's light on the slabs | 0, 60, 242, 34 | 199, 94 | `flat`, third: only over this street, in this place | never flip: its joints are the slabs' |
| The mat with its rubber slippers | 266, 94, 26, 13 | 50, 96 | `flat`, last | toes to the street |
| The tent behind, orange, with no lights; the picture cuts it | 64, 94, 64, 46 | 3, 81 | y-sort: behind the green one | never flip: the light comes from the left |
| The tent, green, with seven bulbs along its edge | 0, 94, 64, 46 | 52, 85 | y-sort | never flip |
| A plant in its good pot | 292, 94, 20, 27 | 87, 80 | y-sort | front |
| The thermos and its cup | 192, 115, 20, 16 | 86, 104 | y-sort | front |
| The one with the wool cap, on his crate, a tile in the air | 128, 94, 32, 32 | 106, 100 | y-sort | right, at the table; never flip |
| Their table: a cardboard box with the game on its lid | 192, 94, 28, 19 | 132, 101 | y-sort | front |
| The lady in the purple blanket, on her crate, her tiles to herself | 160, 94, 32, 32 | 162, 101 | y-sort | left; never flip |
| The man in the sleeping bag | 220, 94, 46, 18 | 199, 102 | y-sort | his head toward whoever arrives; never flip |
| His telephone, lit | 220, 115, 7, 11 | 224, 105 | y-sort | front |
| The lady with the list, `la_de_la_lista` | parts below | 190, 74, pose `idle_down` | y-sort | front |

**The shadows** are the game's own, as flat props between the light and the mat: `shadow_64x12` on (56, 87) under the tent, `shadow_12x7` on (89, 82) under the plant, `shadow_23x5` on (110, 101) and (164, 102) under the two who play, `shadow_30x11` on (134, 104) under the table, and `shadow_23x5` twice, on (188, 104) and (211, 104), side by side under the sleeping bag.

**The ground** is twelve rows of sand. Only the last 14 px show. **The tint** is `Color(0.86, 0.8, 0.92)`, as in every place to land. **Seven lights** (`lights`), one in each bulb of the tent: (25, 74), (29, 62), (37, 53), (51, 47), (65, 53), (73, 62), (77, 74). They are the seven lamps this place shows from the sea.

**The party:** first row centred on (266, 80), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. They are at the end of the line, behind the man in the bag. There is no `trail`: they came over the asphalt.

**Who the three are:** each prop carries its `host`: `&"cola_gorro"`, `&"cola_manta"`, `&"cola_saco"` (the field `EndingPropData.host` of `donde-caimos` 4.1). They have no look files and the game gets no parts of them: nobody sits or lies in a look.

**Her look** is `data/la_de_la_lista.tres`, for `game/scenes/npc/looks/`. Her parts are `hair_lista` (a bun with a pencil through it, and a sleep mask pushed up), `outfit_pijama` (dotted pink pyjamas and slippers) and `item_lista` (a clip whose paper reaches her ankles), in `sheets/people/`, each with its `.tres`, for `game/assets/art/characters/parts/`. The recipe's entries go into `tools/art/companions.json` ("parts" and "clothes"), and the new ids into the [closed lists](README.md): `hair_lista`, `item_lista` (`COMPANION_PARTS`), `outfit_pijama` (`CLOTHES`), and all three in `SHIPPED`. In the `License.txt` there the head and the clip are our own work, and `outfit_pijama`, cut from the game's `outfit_uniform`, goes in MetroCity's block. Her nearest neighbour is the marina's man with the clipboard, 243 px different in the closest of the three views (the rule asks 60).

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_cola.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_cola.png", "frame": [320, 140], "frames": [[{"hand": "estampa_landfall_cola.png"}]],
 "loose": [{"rows": [0, 59], "colours": ["#9badb7", "#847e87", "#3f3f74", "#76428a", "#d77bba", "#696a6a", "#cbdbfc"]},
           {"rows": [60, 93], "colours": ["#847e87", "#a8a091", "#cdc5b3", "#fae8c4"]},
           {"rows": [94, 139], "colours": ["#c08a5a"]}]}
```

The loose colours are the edges with no dark line on purpose: the store runs out of the picture both ways, the light is light, and the mat lies flat.

## Its lights on the coast

![The pool and the line, lit and chosen, by day and by night](boards/luces_a_grupos.png)

`sheets/costa_luces_a.png`, **second row** (y 24 to 47). [The pool's page](donde-caimos-piscina.md) says how the rows of the four new places go in, with the row of `mood_fx.json`, and has the board of the eight, the whole screens and the going out.

| | |
| --- | --- |
| Its lamps (top left px of each, 2×2, columns and rows of its cell) | Seven small ones, every 4 px, in an arch: (11, 8), (15, 5), (19, 3), (23, 2), (27, 3), (31, 5), (35, 8) |
| What sets them apart | The only arch, and the closest together. The marina's six are large and in one level row |
| What stands there | The tent under them, green, and behind it the store, a flat dark box |
| `coast_pools` in `landfall_cola.tres` (column, radius), when `tres-luces` has made the field | (17, 26), (31, 26) |

## What the code has to give

- `flat.z_index = -1` in `EndingPicture.build`, from `donde-caimos` 4.1: the sidewalk fills the picture, and without that line it covers everybody's shadow.
- `EndingPropData.host`, from the same task, before this file goes in.
- `EndingArtData.coast_pools`, from `tres-luces`, with the two circles above written into this `.tres`.
- The coffee window's sheet in the game (`donde-caimos`): the street is a cell of it. If that cell moves, this file moves with it.

## Easy to undo by mistake

- **A window of 216 px and one telephone.** It has rays, a red cushion and a light of its own; the other two panes are empty, and that is the joke. A shelf with more things in it and it is any store.
- **The rays stay in the first pane**, in two tones that are nearly one. Over all three they are three white blocks.
- **No sign, no name and no price anywhere.** The neon is a line. The telephone has a plain screen with two colours and no mark.
- **The wall is dark and its foot is pale stone.** The dark is what tells this place from the coffee window, which has the same street; the pale foot is behind the heads, so that dark hair is told from the wall.
- **The light on the slabs is one tone, and cold.** The coffee window's is gold.
- **They are having a good time.** Slippers on a mat, bulbs on the tent, the plant from the kitchen, coffee, a game half played. Nothing is dirty, torn or lost, or it is another picture and a sad one.
- **The man in the bag is awake and smiles.** Moustache, eyes open, no red on his cheeks: he is the one who says «Yo». The bag is quilted, blue, with its zip down the middle. In orange with those seams it is a croissant; with his eyes shut he is somebody else's bad news.
- **His telephone lies lit by his head, and it is the window's a size smaller**: as tall and narrow, with the same dark edge and the same turquoise screen with its pink corner. «Sirve. Pero es del año pasao». Slanted it is a bit of glass, and on its side a small picture.
- **The list reaches her ankles**, and her mask is up on her forehead: she has slept here.
- **The slippers are seen from above with their straps in a V.** Seen from the side, or closed, they are jars.
- **She holds her tiles where he cannot see them and we can.** The one with a tile in the air thinks he is winning.
- **Her blanket is purple with pink lines, and her chin is as light as her cheeks**, with white hair over the glasses, a small smile in a darker tone of her skin and an earring. No red lips. In red and white checks it is a headscarf, with a dark jaw she is a man with a beard, and with the hair all round her face it is the fur of a hood.
- **The bulbs sit on the tent's own line.** On a cord of their own round it there are two dark rings.
- **The orange tent has no bulbs.** Seven are counted from the sea.
- **The two crates are sat on and there is no chair at all.**

## What of the spec it answers

`art-pass`, "The places' pictures": the coffee window's sidewalk, a store with its shutter down and its window lit, a tent, a man in a sleeping bag, two people sitting on boxes and one with a sheet of paper on a clip, each like nobody else in the game; the light of daybreak with the lamps still lit; the sand they walked up from; no vessel, no empty chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole, and not one px of theirs over or under the hosts, the props or the caption.

`crossing`, "Three lights on the coast": seven lamps, close together, like no other place by day or by night.

## Decided here

- **The picture shows the end of the line and not its beginning.** The store and the tents run out of it on the left: that is the block and a half. The last one is the man in the bag, and whoever arrives stands behind him.
- **They play dominoes, with the thermos beside them.** Sharing coffee as well would need a third hand.
- **The store sells one telephone, in the window.** The first scene names it and nothing else says what they are waiting for.
- **The shopfront is new.** Only the street is the coffee window's.
- **The list is there from the first page**, although only the second scene names one: a picture does not change under its pages, and somebody always keeps one.
- **The store's shutter is behind the tents.** Nobody gets in, and nobody minds.
- **Added, not in the spec:** the second tent, the plant, the mat with its slippers, the thermos, his telephone and the neon line.
