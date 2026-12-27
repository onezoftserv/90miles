# El amarillo: the man at the arrow, his paper and his lantern

![Him from the front, the side and behind, walking, with the hand up, beside player three and Garrido](boards/amarillo_quien.png)

Row 1: standing, walking, then player three and Garrido. Row 2: standing, then the three frames of his gesture from the front, the side and behind. Rows 3 and 4: row 1 on rock at night and on sand in fog.

![Beside the arrow, both ways it points, by day, by night with his lantern, and in fog](boards/amarillo_flecha.png)
![The lantern out and lit, on sand and on shingle](boards/amarillo_farol.png)
![The paper: the post without it, at rest and lifted, both ways](boards/amarillo_papel.png)
![His yellow on five grounds beside player three](boards/amarillo_suelos.png)
![By day](boards/amarillo_pantalla_dia.png)
![At night, seen from the raft](boards/amarillo_pantalla_noche.png)
![In fog](boards/amarillo_pantalla_niebla.png)

Painter: `python3 -I docs/v2/art/painters/amarillo.py`. It prints whatever breaks the art rules and then returns 1.

## The drawings

| What | Sheet and cell (x, y, w, h) | Becomes | Copied by | Anchor | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- | --- |
| His cap and head | `sheets/people/hair_el_amarillo.png`, 320×128, cells of 32×32 | `game/assets/art/characters/parts/`, with its `.tres` | `companions.json`, "parts" | feet on row 30 | the body's own | layer 2 | the body's |
| His uniform | `sheets/people/outfit_amarillo.png`, the same | the same | `companions.json`, "clothes" | the same | the body's own | layer 1 | the body's |
| The clipboard | `sheets/people/item_tablilla.png`, the same | the same | `companions.json`, "parts" | his left hand, at the belly | the body's own; it rides the walk's bob | layer 3 | in the picture's right half from the front; a brown corner behind the elbow from behind |
| His look | `data/el_amarillo.tres` | `game/scenes/npc/looks/el_amarillo.tres` | by hand | | | | |
| The lifted hand, `stop` | no sheet: `docs/v2/art/painters/gestures_amarillo.txt` | pasted at the end of `tools/art/gestures.txt`; it plays once, so it goes into `ONCE` of `tools/art/test_gestures.py` | `gestures.py` | the body's | 3: arm on its way, palm up, he notes it down | the arm over everything he wears | see "Which hand" |
| The paper | `sheets/rumbo_papel.png`: 0, 0, 30, 32 at rest; 30, 0, 30, 32 lifted | `game/assets/art/structures/rumbo_papel.png` and `rumbo_papel_frames.tres` (looks `still`, `lifted`) | `structure_sheets.json`, below | the post's own | 2: `still` 1.4 s, `lifted` 0.7 s | drawn right after the post, before the tin of `la-lata` | never flip: the same over `left` and `right` |
| The lantern | `sheets/farol.png`: 0, 0, 8, 12 out; 8, 0, 8, 12 lit | `game/assets/art/structures/farol.png` and `farol_frames.tres` (looks `off`, `lit`) | `structure_sheets.json`, below | bottom centre, 14 px under the post's point and 17 px from it, on his side | 1 each | y-sort by its foot; the lit one unshaded | never flip |

**His recipe** is `docs/v2/art/painters/people_amarillo.json`. Its two "parts" and its one "clothes" go into `tools/art/companions.json`, and the new ids into the [closed lists](README.md): `hair_el_amarillo`, `item_tablilla` (`COMPANION_PARTS`), `outfit_amarillo` (`CLOTHES`), and all three in `SHIPPED`.

**The rows for the paper and the lantern**, with the sheets in `tools/art/fixes/structures/`. Tried: they give back the same pixels. The two files that name them are finished, to copy beside them: `data/rumbo_papel_frames.tres` and `data/farol_frames.tres`.

```json
{"out": "structures/rumbo_papel.png", "frame": [30, 32],
 "frames": [[{"hand": "rumbo_papel.png", "rect": [0, 0, 30, 32]}], [{"hand": "rumbo_papel.png", "rect": [30, 0, 30, 32]}]]},
{"out": "structures/farol.png", "frame": [8, 12],
 "frames": [[{"hand": "farol.png", "rect": [0, 0, 8, 12]}], [{"hand": "farol.png", "rect": [8, 0, 8, 12]}]]}
```

**Credits.** It is our own work, to name in the `License.txt` of `tools/art/fixes/structures/`, and of `structures/` and `characters/parts/` in `game/assets/art/`. Only `outfit_amarillo` is cut from MetroCity's, so in `characters/parts/` it goes in its block.

**The paper's place.** The cell is as big as the post's, so it takes the post's own call: `PropLook.draw(self, PAPER, look, ART_FOOT_PX)`. In that cell the sheet is 8×11 px at (11, 15), 10×13 with its outline (x 10 to 19, y 14 to 26).

## Where he stands

- On the cell left or right of the post, and drawn 11 px further from it, sprite and shadow together: 27 px from the post. The cell he is talked to from does not move.
- That puts him half in the cell beyond, so that one must be free dry ground too: not the sea, a rock, a hedge or the raft's site. If it is not, he takes the other side. Only when neither side has it is he drawn in the middle of his cell, with no 11 px.
- If neither cell beside the post is free he takes the nearest free one, in the middle of it. The cell below the post is the last of all: from there he hides the paper.

**The gesture's time.** Frame 0 for 0.12 s, frame 1 for 1.2 s, frame 0 for 0.12 s, frame 2 for 0.9 s, then standing. Every 6 to 10 s, and never while somebody talks to him.

**Which way he looks.** At the nearest sea, down, up or to the side away from the post, and never across the post. To the side only if the third cell out from the post is dry too: nearer the shore his palm falls on the white of the surf and is lost, and then he looks down.

**Which hand.** Always the one away from the board, so the arrow is never behind it:

| He looks | Left of the post | Right of the post |
| --- | --- | --- |
| down (`stop_down`) | as drawn | flipped |
| to the side (`stop_side`) | flipped, away from the post | as drawn, away from the post |
| up (`stop_up`) | flipped | as drawn |

Flip the whole figure for as long as he stands there, the standing frame too, or the clipboard jumps from hand to hand.

**His words hang 28 px over his point.** `InteractPrompt` puts its bottom edge 12 px over a thing's point, which is his face. His cap ends 26 px over it and the board 25, so at 28 the prompt covers neither. What he says goes in the talk panel; a bubble or a call over him would end its tail at the same 28 px, 11 px to his side. The post's own prompt goes under it, its top 18 px under the post's point.

## The lantern

It stands on the sand between the two and in front of them, clear of the board, of the paper, of his clipboard and of the tin that `la-lata` hangs from the board's tail. Where he stands neither left nor right, it is at the right of the post.

- **Out by day, lit in the dark**, from the same share of dark as a house's windows (`WindowLights.LIT_FROM`, 0.45). It has no flicker.
- **Its circle in the night** (`NightDarkness`): 44 px (2.75 tiles), its middle 14 px from the post towards him and 10 px up. In it he, his lifted hand, the paper and the board are in full light, but for a few px at the far ends that are one step darker. While a passenger waits (`hay-puesto`) it is 60 px and its middle moves towards them, as [hay-puesto.md](hay-puesto.md) has it.
- **Its pool**: a `PointLight2D` of the same middle and the same 44 px, made as `LightLook` makes a set-down lamp's: `FireGlow` rings 1, 0.7, 0.45, 0.22, energy 0.6 times the dark, colour (1, 0.82, 0.5).
- **It is drawing only.** It joins the group `night_glints` with a `glints()` of its own, as `WindowLights` does. It is not a `LightSpot`: the raid's crabs, the patrols and the lamp's fuel read those. Nobody is seen, found, warmed or kept safe by it, and nobody picks it up.

## Easy to undo by mistake

- **The 11 px away from the post.** Anybody who stands in the next cell hides 6 or 7 px of the board, and its tip is all that says left or right. At 8 px the arrow is free, but his clipboard touches the small tin when it hangs on his side.
- **Shirt and trousers are one yellow with an orange shade, and no white.** Player three has the same base yellow (#fbf236), with a white light and olive shorts. White on his shoulders, or trousers of another colour, make the two the same man at ten steps.
- **The cap is flat on top, with a short black peak.** It says inspector of the road. Rounded it is a builder's hat, and with the peak turned up a tricorne.
- **No moustache.** A cap and a moustache on one round face belong to somebody else's game.
- **Nothing on top of the cap.** Sunglasses pushed up read as a second face, and a towel under it as long hair.
- **Skin row 1.** Garrido has row 2 and a peaked cap too; and the palm has to be paler than the sleeve's shade to be read as a palm.
- **The clipboard ends at x 23 in its cell.** It may go as far as x 27. One px more and `companions.py` refuses it: the lying pose would push it out.
- **The lines on the clipboard and the paper all start at the left and have no gap.** With gaps they read as an R and a P.
- **The paper covers the red rag whole, on purpose.** A post with the rag has no small print and a post with a paper has, and that is told from further off than any line. Do not move the paper to save the rag: beside it there is only the board.
- **The heading is thick and dark and each line under it thinner and shorter.** That is the small print, with no letter.
- **Frame 2 is the joke.** Nobody stops, and he writes it down.
- **The lantern has red metal, a round globe and a tall wire.** All in gray it is a padlock, and with a low wire a bag.
- **There are two free rows between the lantern's wire and what is over it.** Higher up it hangs from his clipboard or from the tin.

## What the code has to give

- **`NpcLookData.gestures: Array[StringName]`**, empty by default: the names `walking()` keeps besides `idle_*` and `walk_*`. Today it drops everything else, and `BalseroMate.stand` then does nothing, silently. It also makes everything it keeps loop: a gesture keeps the loop it has in the player's frames, or `stop` would never end. His look file has `[&"stop"]`. The first change of v2 that is built adds the field, with a test that `stand()` really changes the animation.
- **`NpcBody` is one still picture.** For the gesture he needs an animated sprite, as `BalseroMate` has; and an offset of its own for the 11 px.
- **`PropLook` draws only the first frame of a look.** So the paper is two looks and a clock that asks for a redraw.
- **A height of its own for a prompt**, where `InteractPrompt` has one for all (`RISE_PX`).
- **A small node for the lantern**, a child of his: the two looks, the light and `glints()`.
- **A gesture is painted for every look in the game**: these are 9 more cells on each one's sheet.

## What of the spec it answers

`art-pass`, "The man in yellow and his paper": the inspector's kind of uniform, all in yellow; a head nobody else has; the clipboard; the free hand lifted as one who stops a car; the paper over either drawing of the arrow, with lines that are not letters; the arrow never covered from either side; and at night he, the post, its arm and the paper told apart from the raft. He differs from everybody in the game by 263 px or more (Tania), and from player three by 256 (the rule asks 60).

## Decided here

- **His yellow is the palette's one yellow, which player three wears too.** Tan was tried and is lost on the sand. What is his alone is yellow from cap to ankle with an orange shade and no white.
- **The lantern is his and not the post's.** Where the arrow has its paper and he is not there, there is no lantern.
- **"His figure SHALL not cover the arm" is met by the 11 px**, not by the choice of the cell.
- **The hand up is a gesture of the game**, not a picture apart: it is the same body, and it costs no new sheet.
- **He is a grown man with grey at the temples.** No text gives his age.
