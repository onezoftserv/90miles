# ¿Dónde caímos?: the golf course

![The picture with 9 people](boards/caimos_golf_9.png)
![With 4](boards/caimos_golf_4.png)
![With 1](boards/caimos_golf_1.png)

The pale box is where the caption lies with the two longest lines any ending writes (picture px x 46 to 274, from y 116). With this place's own lines it starts at y 128. Everybody's soles are at y 89 or above.

![The whole screen](boards/caimos_golf_pantalla.png)
![The pieces, by day and in the picture's light](boards/caimos_golf_piezas.png)

Painter: `python3 -I docs/v2/art/painters/caimos_golf.py` (with `caimos.py`, which puts the four places' pictures together, `caimos_a.py`, shared with the marina, and the recipe `people_caimos_a.json`). It stops if a colour or an edge breaks the rules. The game draws the same picture from the files below, pixel for pixel but for the foam, which moves.

## The drawings

One sheet, `sheets/landfall_golf.png` (336×291), which becomes `game/assets/art/endings/landfall_golf.png`. The data, `data/landfall_golf.tres`, goes beside it as it is, and names it. Its credit, as our own work, goes in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/endings/`. "Stands on" is the bottom centre of the cell, in picture px. Everything has one frame.

| What | Cell (x, y, w, h) | Stands on | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The lawn, alone: one green, plain and tufted in 40 px bands, and its cut edge over the sand | 0, 0, 336, 147 | 160, 147 (8 px wider than the view on each side) | `flat`, laid first | either |
| The bunker and its rake | 124, 147, 100, 46 | 103, 48 | `flat`, second | never flip: its far lip is in shade |
| The green, in its ring: the cup, the pin's shadow, a ball that stopped short | 0, 147, 124, 56 | 260, 70 | `flat`, third | never flip: the shadow is in it |
| The footprints over the grass and the green: a bare foot of light sand a stride, the feet in turn, fainter once past the green | 104, 203, 144, 88 | 233, 139 | `flat`, fourth | never flip: they lead from the beach to the party |
| The cart's far half: roof, windshield, seat back, clubs | 224, 147, 52, 30 | 54, 72 | y-sort: behind its man | right; never flip |
| The cart's near half: side, wheels, steering wheel, his legs, his arm out with the cap in the hand | 276, 147, 52, 48 | 54, 90 | y-sort: in front of its man | right; never flip |
| A sprinkler and its water, used twice | 0, 203, 76, 34 | 22, 42 and 238, 112 | y-sort | both ways the same |
| The flag, a plain red triangle | 76, 203, 28, 42 | 260, 47 (the pole is the middle column, its foot in the cup) | y-sort | right |
| The man of the cart, `el_del_carrito` | parts below | 46, 73, pose `idle_side` | y-sort, between the two halves of the cart | right |

The shadows are the game's own, as flat props after the footprints: `shadow_64x12` on (58, 92) under the cart and `shadow_8x4` on (23, 43) and (239, 113) under the sprinklers.

**The ground** is sand in ten rows, then a row of sand and shallows, then a row of shallows. Only the last 30 px show. **The tint** is the four places' `Color(0.86, 0.8, 0.92)`. **Two lights** (`lights`): the cart's headlamp (76, 73) and one at the foot of the flag (260, 45). They are the two lamps this place shows from the sea (`tres-luces.md`): there even the hole has a light.

**The party:** first row centred on (152, 70), 20 px apart, 5 to a row, the next row 16 px south with no shift to the side, `idle_down`. Rows of 5 and 4 fall between each other by themselves.

**The footprints** are two halves of one walk, a foot every 7 px. On the beach they are the game's own dark marks: `trail`, from (300, 169) to (299, 148), where the sand ends. From there on they are the painted piece: over the turf's edge, up the lawn, across the green by the flag and to the feet of a lone player, the last one at (162, 70). Four or nine people stand over the end of them.

**His look** is `data/el_del_carrito.tres`, for `game/scenes/npc/looks/`. His parts are `hair_golfista` (his bare head: three hairs, a few more combed over, the line his cap leaves between the tan and the white, and a grey moustache) and `outfit_polo` (a pink polo, trousers in blue checks), in `sheets/people/`, each with its `.tres`, for `game/assets/art/characters/parts/`. The recipe's entries go into `tools/art/companions.json` ("parts" and "clothes"), and the new ids into the [closed lists](README.md): `hair_golfista` (`COMPANION_PARTS`), `outfit_polo` (`CLOTHES`), and both in `SHIPPED`. In the `License.txt` there the head is our own work, and `outfit_polo`, cut from the game's `outfit_tee_shorts`, goes in MetroCity's block. Both keep the pose and outline rules the game's tests ask of every part. His nearest neighbours in the game are Alfredo and `motor_callado`, 174 px different in the closest of the three views (the rule asks 60).

**The row that copies the sheet**, for `tools/art/structure_sheets.json`, with the sheet as `tools/art/fixes/structures/estampa_landfall_golf.png`. Tried: it gives back the same bytes.

```json
{"out": "endings/landfall_golf.png", "frame": [336, 291], "frames": [[{"hand": "estampa_landfall_golf.png"}]],
 "loose": [{"rows": [0, 146], "colours": ["#6abe30", "#37946e", "#99e550", "#4b692f", "#524b24"]},
           {"rows": [147, 202], "colours": ["#37946e", "#4b692f", "#99e550", "#fae8c4", "#eec39a", "#cbdbfc",
                                            "#9badb7", "#847e87"]},
           {"rows": [203, 290], "colours": ["#ffffff", "#cbdbfc", "#8fe0f0", "#fae8c4", "#efcf9c"]}]}
```

The loose colours are the edges with no dark line on purpose: the course is ground, a footprint lies on it, and water never has one.

## Easy to undo by mistake

- **One line of code is needed: `flat.z_index = -1` in `EndingPicture.build`.** A person's shadow has `z_index` -1, so without it any flat piece covers it, and on a lawn that fills the picture everybody floats. The boards are drawn with that line. It also gives their shadows to the people on the pier and on the cutter's deck.
- **The cart is two props with the man between them** (72, 73, 90). In one piece he is either on the roof or under the seat.
- **His thighs, his shoe, his arm and the cap are part of the cart's near half**, because no pose sits or points. If his trousers, his shirt or his skin change in the recipe, change them in `cart_front()` and `pointing()` too.
- **He is a man at first sight: the moustache and the trousers do it.** His sleeve starts low enough to leave the moustache in sight. The checks are 2 px wide and in two blues: in a tone of his skin, or 1 px wide, they are bare legs in a net.
- **The cap is in his hand and never on his head.** The brim is the point of an arrow at the party and at the green, and the white of his head is the laugh.
- **The cart is on the left** because a figure of a picture cannot be flipped and `idle_side` looks right.
- **The lawn is quiet and the green is not.** The bands are one green with small tufts in it, never two flat greens: two flat ones are louder than the people. The green has the lightest tone of the ground and the only ring, since the first line is about it.
- **The tufts are small v's in even rows.** Slanted strokes read as rain, level ones as water.
- **The footprints cross the green, right by the flag.** It is the joke with no words: the only untidy thing in the place is how they came in. Do not lead them around it.
- **On the grass they are light, and they are not `trail`.** Feet that come off a beach leave sand. The game's marks are dark red-brown, made for sand: on so much green they are drops of blood. `trail` ends where the sand ends, and if one half moves the other goes with it (`BEACH_WALK`, `LAWN_WALK`).
- **The ball lies clear of the footprints**, level with the cup: among them it is one more mark.
- **The cup and the pin's shadow are painted on the green.** If the green moves, the flag moves with it, by the same px (`GREEN_AT`).
- **Nothing that matters is under y 116**, only lawn, beach and the first footprints, which pass to the right of the words.
- **No cow, no birds, no other people.** So much grass and nobody to eat it.

## What of the spec it answers

`art-pass`, "The places' pictures": the lawn in stripes of two shades, the bunker, the flag in its hole, two sprinklers at work, the cart with its man; the light before sunrise; the sand they walked up from, with the sea behind it; no vessel, no chair, no lead spot, no word, no brand. Seen with 1, 4 and 9 people: all whole and clear of the cart, the props and the caption. `EndingArtData.problems()` is empty.

## Decided here

- **The lawn is a region of its own**, with nothing painted on it, so that `otros-cuatro-sitios` can lay it again. The footprints are a piece apart for the same reason: the lawn and the green stay clean.
- **The sprinklers are one good still.** `EndingPropData` has no frames, and a picture is built once.
- **They are on from the first page**, and so is the man. The second scene says "De pronto se prenden solos los aspersores", but the spec asks for the sprinklers at work in the picture, and a picture does not change under its pages. If it bothers when read aloud, "De pronto" is the word to drop.
- **He points through all the pages of both scenes**, for the same reason. In the second he is showing them all that grass.
- **Nobody here has a bubble.** What he says is on the landing card, like everything in the four places.
- **The upper half of the windshield is folded away**, as they do fold: his arm goes out over the lower one.
- **The four places' tint works here.** Darker ones turn the greens to mud and gain nothing.
- **The cart is 52×48**, not 44×40: a head in this game is a third of a person, and he has to fit under the roof.
