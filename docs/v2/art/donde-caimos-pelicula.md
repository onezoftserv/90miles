# ¿Dónde caímos?: the movie shoot

![The picture with 9 people](boards/caimos_pelicula_9.png)
![With 4](boards/caimos_pelicula_4.png)
![With 1](boards/caimos_pelicula_1.png)

The pale box is where the caption lies with the longest words any ending writes: picture px x 46 to 274, from y 116. With this place's own lines it starts at y 128. Everybody's soles are at y 95 or above, the man's with the bucket at y 109, the raft's blocks at y 108 and the camera's legs at y 111.

![The whole screen, with the game's card and the place's first page](boards/caimos_pelicula_pantalla.png)
![The sheet](boards/caimos_pelicula_hoja.png)
![The pieces beside a person, and the rack where it hangs, by day and in the picture's light](boards/caimos_pelicula_cerca.png)

Painter: `python3 -I docs/v2/art/painters/caimos_pelicula.py` (with `caimos.py`, which puts the picture together as the game does, and `caimos_a.py` for the card and its words). It stops if a colour or an edge breaks the rules. The bare ground, `data/landfall_pelicula_ground.png`, is a capture of the game.

## The drawings

One sheet, `sheets/landfall_pelicula.png` (336×208), which becomes `game/assets/art/endings/landfall_pelicula.png`. The data, `data/landfall_pelicula.tres`, goes beside it as it is, and names it. Its credit, as our own work, goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The bushes behind the beach, 8 px wider than the view on each side | 0, 0, 336, 32 | 160, 32 | `flat`, laid first | either |
| The light on the sand: a cone from each lamp and the bright floor where they meet, in a darker ring | 118, 32, 196, 92 | 230, 120 | `flat`, second | never flip: each cone starts under its lamp |
| The rack: three shirts with the same rip, from the breast to the hem, and the bushes seen through it | 252, 126, 54, 44 | 32, 46 | y-sort | front |
| A film light, used twice | 40, 144, 38, 64 | 152, 71 and 301, 74 | y-sort: behind the director, the camera, the raft and the man | the first right as it is, the second flipped |
| The raft that was never in the water, on its two blocks | 0, 32, 106, 110 | 231, 109 | y-sort: in front of the lights, behind the man's water | front; never flip |
| The camera on its wooden legs | 0, 144, 38, 42 | 160, 113 | y-sort: in front of the first light and beside the raft | right, at the raft |
| The director, her megaphone at whoever arrives and the script up | 118, 126, 40, 31 | 127, 90 | y-sort | left; never flip |
| The woman of the wardrobe, arms crossed | 158, 126, 32, 30 | 76, 48 | y-sort | front |
| The man who wets the raft, the water in the air and where it breaks | 190, 126, 62, 46 | 282, 110 (his soles are 20 px to the right of that) | y-sort: in front of the raft | left; never flip |

**The shadows** are the game's own, as flat props after the light: `shadow_86x14` on (234, 113) under the raft, `shadow_23x5` on (161, 114) under the camera, and `shadow_12x7` on (129, 92) for the director, (76, 50) for the wardrobe and (302, 112) for the man.

**The ground** is in the `.tres`: ten rows of sand, one of sand and shallows, one of shallows. **The tint** is `Color(0.86, 0.8, 0.92)`, as in every place to land. **Two lights** (`lights`), in the middle of each glass: (157, 26) and (296, 29). They are the two lamps this place shows from the sea.

**The party:** first row centred on (54, 76), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. **Their footprints** (`trail`) come up from the water at the left of the caption: (20, 172), (24, 150), (22, 130), (28, 112), (40, 96), (56, 82), one every 7 px.

**Who the three are:** each prop carries its `host`: `&"directora"`, `&"vestuario"`, `&"el_del_cubo"` (the field `EndingPropData.host` of `donde-caimos` 4.1). They have no look file and no part of theirs goes into the game: one yells with her arm up, one crosses her arms and one throws a bucket, and no pose does any of the three.

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_pelicula.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_pelicula.png", "frame": [336, 208], "frames": [[{"hand": "estampa_landfall_pelicula.png"}]],
 "loose": [{"rows": [0, 31], "colours": ["#37946e", "#4b692f", "#e6bf88"]},
           {"rows": [32, 125], "colours": ["#e6bf88", "#efcf9c", "#fae8c4"]},
           {"rows": [126, 207], "colours": ["#5fcde4", "#8fe0f0", "#cbdbfc", "#ffffff"]},
           {"rows": [138, 148], "colours": ["#cdc5b3", "#ffedde"]}]}
```

The loose colours are the edges with no dark line on purpose: the bushes' shade, the light on the sand, the water he throws, and the lip of the rip that hangs in shade.

## Its lights on the coast

![The movie and the birthday, lit and chosen, by day and by night; then with the first four at 4x and at real size](boards/luces_b_grupos.png)
![Two whole screens](boards/luces_b_pantallas.png)
![Going out: lit, ember, afterglow, dark; and the chosen one](boards/luces_b_apagarse.png)

`sheets/costa_luces_b.png` (240×48) has two rows of the cells of `costa_luces.png` ([tres-luces.md](tres-luces.md), "One place more"): what stands there, lit, chosen, ember, afterglow, each 48×24 with column 24 on the lane. **The movie is its first row** (y 0 to 23), the birthday the second. `costa_luces_ocho.png` has all eight rows in the order of `Landfall.IDS`: it is the file to copy ([the pool's page](donde-caimos-piscina.md) says how). Painter: `python3 -I docs/v2/art/painters/luces_b.py`.

| | |
| --- | --- |
| Its lamps (middles, columns and rows of its cell) | Two, side by side: (11, 4) and (21, 5), 10 px apart |
| What sets them apart | They are white (`#ffffff`) and 7 px across, when everybody else's are warm and 5 or less. The other place with only two, the golf course, has them small, low and 22 px apart |
| What stands there | The camera on its legs, to their right, on a strip of sand |
| `coast_pools` in `landfall_pelicula.tres` (column, radius), when `tres-luces` has made the field | (11, 34), (21, 34): wider than any other place's |
| The `mood_fx.json` row of `costa_luces.png` | Its frame grows by 24 px for this row, and its colours by `#847e87` and `#ffffff` |

## What the code has to give

- `EndingPropData.host`, from `donde-caimos` 4.1, before this file goes in.
- `EndingArtData.coast_pools`, from `tres-luces`, with the two circles above written into this `.tres`.
- Nothing else: the party stands on the game's own sand, so the shadows show even without `flat.z_index = -1`.

## Easy to undo by mistake

- **Everything on the raft is equal and new, and that is the joke.** Six planks that are the same plank with the same knot, four tubes blown up alike, two drums of one blue, a cord white as a shoelace tied in the bow of a shoe at even distances. If one of them gets a stain or a bent end, it is just a raft.
- **It keeps the plan of the players' raft** (`structures/raft.png`): tubes at the corners, planks between two poles, drums under it. That is how it is told for one.
- **The patch is painted, and the paint has run.** The two drips under it are the proof: without them it is a patch.
- **The bed, the fridge and the shower are the ones of the second scene** («tiene colchón, refrigerador y baño»). The shower's rose over the curtain is what makes it a bathroom.
- **It stands on two blocks**, so nobody thinks that it is about to sail or that somebody came in it.
- **The three shirts have the same rip in the same place, and it is a hole.** A rip like that takes her three weeks. It is clear in the sheet, opens the hem in a short tail and a long one, and has its line on the upper left lip only. Closed all round, or filled with a colour, it is a mark printed on three sports shirts. The rack's wheels end at y 44 and the wardrobe woman's shoes at y 47; the highest hair of nine people starts at y 50.
- **The director's megaphone points at the party, never at the raft.** It is them she wants to stop. Its bands are orange: with red ones, the white and her blue cap would make a flag.
- **The wardrobe's white hair is up in a bun with a pencil through it.** Cut short and round it is a bathing cap.
- **The second light is the first one flipped, 3 px lower.** If one moves, its cone (`glow`) and its `lights` point go with it (`LAMPS_AT` in the painter does the three).
- **The light on the sand has hard edges and three tones.** No soft edge and nothing half clear.
- **Nobody has a clapperboard and nothing says who made the camera.** «¡Corten!» is on the card.
- **On the coast the two lamps are not on one level.** Side by side at one height they are a pair of eyes, or a car. For the same reason one reel of the camera is bigger than the other.

## What of the spec it answers

`art-pass`, "The places' pictures": the sand higher up, a raft that has never been in the water, two lights on stands, a camera, the director in a cap, a man with a bucket and the wardrobe woman by her rack of shirts, torn all alike; the light of daybreak with the lamps still lit; the sand they walked up from, with their footprints and the sea they left; no vessel but the prop, no empty chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole and clear of the three, the props and the caption. `EndingArtData.problems()` is empty.

## Decided here

- **The party stands at the left and the raft at the right**, so that whoever arrives and the raft that never left look at each other across the camera.
- **The wardrobe woman stands by her rack.** She speaks in the first scene, and the three shirts are her line said with a drawing.
- **The two lights are up on stands of 60 px**, two people tall, so that their cones have room over the raft, which is 108 px tall from its blocks to the gilded knob.
- **He throws the water from the side**, so that the arc is seen whole and falls on the drums, which are the part that would be wet.
- **The first page stays for all of them**: she yells, he throws and the wardrobe shakes her head through both scenes, since a picture does not change under its pages.
- **From the sea it is the camera that stands beside the lamps, not the raft.** At that size a white sail with a patch is a billboard.
- **The two lamps are 10 px apart from the sea, not 6**: at 6 two lamps of this size are one.
