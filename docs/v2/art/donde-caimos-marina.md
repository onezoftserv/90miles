# ¿Dónde caímos?: the marina

![The picture with 9 people](boards/caimos_marina_9.png)
![With 4](boards/caimos_marina_4.png)
![With 1](boards/caimos_marina_1.png)

The pale box is where the caption lies with the two longest lines any ending writes (picture px x 46 to 274, from y 116). With this place's own lines it starts at y 128. Everybody's soles are at y 101 or above.

![The whole screen](boards/caimos_marina_pantalla.png)
![The pieces, by day and in the picture's light](boards/caimos_marina_piezas.png)
![The yachts, beside somebody in the water](boards/caimos_marina_yates.png)

Painter: `python3 -I docs/v2/art/painters/caimos_marina.py` (with `caimos.py`, which puts the four places' pictures together, `caimos_a.py`, shared with the golf course, and the recipe `people_caimos_a.json`). It stops if a colour or an edge breaks the rules. The game draws the same picture from the files below, pixel for pixel but for the sea, which moves.

## The drawings

One sheet, `sheets/landfall_marina.png` (336×270), which becomes `game/assets/art/endings/landfall_marina.png`. The data, `data/landfall_marina.tres`, goes beside it as it is, and names it. Its credit, as our own work, goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The dock: planks, the light the lamps lay on them, the piles, the lamps again in the water, the way down to the sand | 0, 0, 336, 98 | 160, 162 (8 px wider than the view on each side; boards from y 64 to 105) | `flat`: over the water and the sand, under the footprints and everybody | never flip: the way down and the pools of light are in it |
| The cruiser with the pink stripe | 0, 98, 112, 86 | 274, 70 and 114, 28 | y-sort: behind the lamps and everybody; the near row over the far one | bow to the right |
| The green two-master | 112, 98, 112, 86 | 54, 70 and 224, 28 | the same | bow to the right |
| The white sloop with the orange stripe | 224, 98, 112, 86 | 4, 28 | the same | bow to the right |
| The big one with the upper deck | 0, 184, 112, 86 | 163, 70 and 322, 28 | the same | bow to the right |
| A lamp post, lit, used six times | 112, 184, 13, 48 | x 8, 58, 108, 212, 262, 312; y 72 | y-sort: behind everybody | either |
| The price board: a ruler, a bare foot with its five toes, four coins | 125, 184, 42, 50 | 33, 84 | y-sort | never flip |
| The wire of bulbs between two posts, short | 167, 184, 51, 43 | x 33, 83, 237, 287; y 71 | y-sort: over the yachts, behind the lamps | either |
| The same, long, over the party | 218, 184, 105, 43 | 160, 71 | the same | either |
| The man of the clipboard, `el_de_la_carpeta` | parts below | 82, 90, pose `idle_down` | y-sort | us, which is the beach |

In a yacht's cell the water line is row 76. The rows under it are the ripple. Under the price board's two feet lies the game's own `shadow_8x4`, as a flat prop, on (20, 85) and (48, 85).

**The ground** is four rows of deep water, five of shallows and three of sand, the first of them only on the right. **The tint** is the four places' `Color(0.86, 0.8, 0.92)`. **Thirty lights**: the six lamps, and four bulbs a short wire and eight on the long one. They go over the bulbs of the drawing.

**The party:** first row centred on (160, 82), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. Nine people fit between the third lamp and the fourth.

**The footprints** (`trail`) come along the sand, up the way in and over the boards, and end at (166, 85), at the feet of a lone player. Four or nine people stand over the end of them.

**His look** is `data/el_de_la_carpeta.tres`, for `game/scenes/npc/looks/`: silver hair with a parting like a ruler, his sunglasses pushed up on it before sunrise, blazer, white trousers, white deck shoes. His parts are `hair_planchao`, `outfit_blazer` and `item_carpeta` in `sheets/people/`, each with its `.tres`, for `game/assets/art/characters/parts/`. The recipe's entries go into `tools/art/companions.json` ("parts" and "clothes"), and the new ids into the [closed lists](README.md): `hair_planchao`, `item_carpeta` (`COMPANION_PARTS`), `outfit_blazer` (`CLOTHES`), and all three in `SHIPPED`. In the `License.txt` there the head and the clipboard are our own work, and `outfit_blazer`, cut from the game's `outfit_uniform`, goes in MetroCity's block. Tried in a copy of the game: its tests of the parts and of the looks pass. His nearest neighbour in the game is Alfredo, 142 px different (the rule asks 60).

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_marina.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_marina.png", "frame": [336, 270], "frames": [[{"hand": "estampa_landfall_marina.png"}]],
 "loose": [{"rows": [0, 97], "colours": ["#1f649c", "#2670a8", "#fbf236", "#8fe0f0", "#efcf9c", "#eec39a", "#d9a066",
                                         "#e4b488", "#c08a5a", "#8f563b", "#663931"]},
           {"rows": [98, 269], "colours": ["#8fe0f0", "#45a9cf", "#9badb7", "#847e87", "#fbf236"]}]}
```

The loose colours are the edges with no dark line on purpose: the water under the dock and what shines in it, the dock's two ends (which run out of the picture), the ripple, the thin steel rails and the bulbs.

## Easy to undo by mistake

- **One line of code is needed: `flat.z_index = -1` in `EndingPicture.build`.** A person's shadow has `z_index` -1, so without it any flat piece covers it and everybody floats over the dock. The boards are drawn with that line. The golf course needs it too.
- **The gap between the third lamp and the fourth** is for the party. A post there would grow out of somebody's head.
- **The wires' cells are tall and nearly empty** so that their foot is at y 71: in front of the yachts (70) and behind the lamps (72). Cropped to the wire, they sort behind the yachts and vanish.
- **The light the lamps lay is gold on the boards, with the gaps between them seen through it.** The tint is violet: a cream one turns pink and reads as a bath mat. The pools are 36 px wide on lamps 50 apart, so that no two touch.
- **The pools of light are painted on the dock.** If a lamp moves, move it in the painter (`LAMPS`) and not only in the `.tres`.
- **The far row is the near row's four yachts again**, 42 px further north, so that seven show for the price of four. No yacht stands near its own copy: keep that order.
- **Every window is dark and every sail is rolled.** They are asleep; do not light a cabin.
- **The board is a ruler, a bare foot and four coins.** With a boat in place of the foot there is no joke. The foot has five toes and the hollow of its arch, or it is nobody's. The board has no number and no dollar sign, because a dollar sign is a letter.
- **The sunglasses are one dark piece with no shine inside a lens.** A light in each lens gives him a second pair of eyes.
- **The way down to the sand is right of the caption**, so that the footprints from the beach are seen under any text.

## What of the spec it answers

`art-pass`, "The places' pictures": a dock of planks with its lamps lit, the yachts the game has, moored, a man with a clipboard and a price board; the light of daybreak with the lamps still lit; the sand they walked up from; no vessel of theirs, no chair, no lead spot, no word, no brand, no flag. Seen with 1, 4 and 9 people: all whole and clear of the man, the props and the caption. "Solo on the dock": with one player exactly two people stand there. `EndingArtData.problems()` is empty.

## Decided here

- **He stands beside the price board, not under it.** Under it, its posts and its face would cover him or he would cover the foot.
- **The yachts are drawn again, whole**, with the hulls of `tools/art/boats.py` and the shapes of `yachts.py`: `structures/yates.png` has them leaning, broken and grown over with weed. Three are the ones the player dives to later in another life (pink stripe, green two-master, orange stripe). The one with the upper deck is new.
- **They float still.** A picture does not animate.
- **He looks at us**, not at the party: the beach is where we are, as his line says, and this way the clipboard and the blazer are seen.
- **Nobody here has a bubble.** What he says is on the landing card, like everything in the four places.
- **The four places' tint works here**, with the lamps lit. A darker one makes the lamps prettier and the people worse.
