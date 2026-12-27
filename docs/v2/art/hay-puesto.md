# ¿Hay puesto?: the three who want a lift, the bride and the party box

![Each of the three and the bride: standing, walking, crouched and in their own gestures; then beside those they could be taken for, by day, at night and in fog](boards/pasajeros_quien.png)

Rows 1 to 4: a player, then the man with the pig, the man who knows, the groom and the bride. From the front, the side and behind, two steps, seated aboard, and their own gestures; the groom's last two are the game's `row`. Rows 5 to 7: the four, then the groom of the wedding on the beach, Ramón, Garrido, Tito, El amarillo, and the third and the first player.

![At the arrow: sitting and up, on both sides of the post, across from El amarillo and beyond him, at night and in fog](boards/pasajeros_flecha.png)

Rows 1 and 2, 5 and 7: across from El amarillo. Rows 3, 4 and 6: beyond him.

![Aboard: on the bare raft, at the oar, with everybody, on the three boats, and in the water](boards/pasajeros_a_bordo.png)
![The next beach: a good trip alone, a fair one with four, at night, and with somebody missing](boards/pasajeros_playa.png)
![The party box, large, and beside other food on four grounds](boards/pasajeros_cajita.png)
![By day: the man with the pig sits on a reef island, and the man who knows is up on a coast cay](boards/pasajeros_pantalla_dia.png)
![At night, from the raft: the man with the pig is up, and the groom sits](boards/pasajeros_pantalla_noche.png)
![Words and prompts at once](boards/pasajeros_pantalla_palabras.png)
![At sea: the groom rows with a player alone; at night the man who knows calls a rock to four](boards/pasajeros_pantalla_mar.png)

A man who dresses for the field and is proud as a father at a school gate; a grey man in a captain's cap two sizes up who has never been past the breakwater; and a groom some hours after the photos: tie undone, a flower that has had a day, one shoe and one sock. The pig has a page of its own: `hay-puesto-puerco.md`.

Painter: `python3 -I docs/v2/art/painters/pasajeros.py`, before `animales.py`, which draws the pig beside his owner. It prints whatever breaks the art rules and then returns 1.

## The drawings

| What | Sheet and cell (x, y, w, h) | Becomes | Copied by | Anchor | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Straw hat and short beard; captain's cap with his two ears, grey temples, brows and beard; wedding hair standing up, with rice in it | `sheets/people/hair_del_puerco.png`, `hair_que_sabe.png`, `hair_novio_fugao.png`, 320×128 each, cells of 32×32 | `game/assets/art/characters/parts/`, each with its `.tres` | `companions.json`, "parts" | feet on row 30 | the body's own | layer 2 | the body's |
| Undershirt, field trousers and grey boots; blue jacket with buttons, short white trousers and brown shoes; rented suit | `sheets/people/outfit_del_puerco.png`, `outfit_que_sabe.png`, `outfit_traje_fugao.png`, the same | the same | `companions.json`, "clothes" | the same | the body's own | layer 1 | the body's |
| The rope, over his shoulder and down | `sheets/people/item_soga_puerco.png`, the same | the same | `companions.json`, "parts" | the same | the body's own | layer 3; ashore the standing pig hides its end | the body's |
| Their looks | `data/pasajero_puerco.tres`, `pasajero_sabe.tres`, `pasajero_novio.tres` | `game/scenes/npc/looks/`, the same names | by hand | | | | |
| The bride | `data/balsera_novia.tres`: the game's file with one line more, her gesture | the same file there | by hand | | | | |
| The four gestures, below | no sheet: `docs/v2/art/painters/gestures_pasajeros.txt` | pasted at the end of `tools/art/gestures.txt` | `gestures.py` | the body's | 9 in all | the arms over what they wear | below |
| The party box, in the hand and on the sand | `sheets/cajita.png`: 0, 0, 16, 16 | `game/assets/art/items/cajita.png` | `item_icons.json`, below | as every pickup | 1 | as every pickup | never flip |

**The recipe** is `docs/v2/art/painters/people_pasajeros.json`. Its four "parts" and three "clothes" go into `tools/art/companions.json`, and the new ids into the [closed lists](README.md): `hair_del_puerco`, `hair_que_sabe`, `hair_novio_fugao`, `item_soga_puerco` (`COMPANION_PARTS`), `outfit_del_puerco`, `outfit_que_sabe`, `outfit_traje_fugao` (`CLOTHES`), and all seven in `SHIPPED`. Tried joined to the game's own: no id twice, the same bytes.

**The gestures**, tried with the game's: `gestures.py` takes them, 47 animations and 135 frames, and no other one moves. Each plays round and round at the pace the file gives it.

| Gesture | Whose | Frames | What it is |
| --- | --- | --- | --- |
| `arrima_down` | the man with the pig | 2, 1 s each | sits cross-legged with an arm over the pig, and pats him |
| `catedra_side` | the man who knows | 2, 1 s each | sits with his legs out, leaning back on one hand, and then lifts a finger |
| `disimula_up` | the groom | 2, 1.7 s each | sits with his back to everybody and looks over one shoulder and the other |
| `rie_down` | the bride | 3, 0.17 s each | laughs with her mouth open, dark with two teeth in it, and both eyes shut, her head thrown back and then down over the hand on her side |

**The box's row** for `tools/art/item_icons.json`, with the sheet in `tools/art/fixes/items/`. Tried: the same bytes, and no other icon has its outline.

```json
{"id": "cajita", "hand": "cajita.png"}
```

The row goes in together with `game/resources/items/cajita.tres`, whose `icon` names the sheet, and the two counts of `tools/art/test_items.py` go up by 1.

**Credits.** The box, the heads and the rope are our own work: say so in the `License.txt` of `tools/art/fixes/items/`, `game/assets/art/items/` and `characters/parts/`. The three clothes are cut from the game's `outfit_tee_shorts`, `outfit_uniform` and `outfit_traje`, so in the last one they go in MetroCity's block.

## At the arrow

El amarillo is on one side of the post, 27 px from it (`el-amarillo.md`). The passenger takes the first of these places that is free, in cells from the post's. "Across" is the side El amarillo is not on, "beyond" is his own, and a row up is away from the viewer.

| | Place | Drawn at, from the post's point | On 80 real islands, with the pig |
| --- | --- | --- | --- |
| 1 | across, two cells out, on the post's row | 32 px out, 0 | 25 |
| 2 | across, two out, a row up | 32 px out, 16 up | 6 |
| 3 | beyond, three out, a row up | 56 px out, 16 up | 38, every coast cay among them |
| 4 | beyond, three out, on the post's row | 56 px out, 0 | 1 |
| 5 | beyond, three out, a row down | 56 px out, 16 down | 4 |
| 6 | across, two out, a row down | 32 px out, 16 down | 2 |

- **Free** is the change's own rule: dry, no thing on it, not the raft's site, and the press left to each one. The man with the pig needs the cell further out free too. On 3 of the 80 none has it, and then he takes the first place without it; on 1 there is none at all, and then the nearest free cell, never in the column under the post, where he would hide the paper.
- **The 8 px of "beyond"** (three cells are 48) are the sprite's, its shadow's and the pig's, as El amarillo's 11 are; the cell he is talked to from does not move.
- **Where El amarillo has no side**, either side is "across".
- **All of it is mirrored** at the left of the post: the figures in this section are drawn for whoever sits at the right of what he sits by.

| | The arrow points elsewhere | It points his way |
| --- | --- | --- |
| The man with the pig | `arrima_down`, the pig lying under his arm | `idle_down`, the pig up beside him |
| The man who knows | `catedra_side`, facing away from the post | `idle_down` |
| The groom | `disimula_up` | `idle_down`, and `look_down` once every 6 to 10 s |

- **Getting up and sitting down**: 0.12 s of `crouch_down` between the two.
- **The pig**: sitting, he is drawn first and his owner over him; standing, he goes over his owner. The px are on his page.
- **Shadows**: the game's `shadow_12x7` under each one, and the pig's own.

**At night the lantern's cleared circle grows while somebody waits**, and only the circle: its pool of light stays as `el-amarillo.md` has it. Its radius is 60 px and not 44, and its middle is on the way to whoever waits: 12 px from the post towards him and 10 up for "across", 36 px and 12 up for "beyond". Anywhere else, half way between the two. As he leaves, it is El amarillo's again. It is drawing only, as the lantern is.

## Words and prompts

- **His words and his own prompt end 28 px over his point**, sitting or standing, at the arrow and on the next beach, and so do the bride's. The tallest hat ends 26 px over it, and her veil 27 while she laughs. With both up, the words go over the prompt and never under it, for there is his face.
- **The post's own prompt goes under it** where El amarillo stands: its top 18 px under the post's point. Over it are the board and two faces. It covers the lantern while it is up.
- **At sea** they go under the vessel, as a companion's do, on the side of his seat; while the groom rows, on the side he rows.

## Aboard

From the deck's centre, the point he is drawn from; everything at z −18, as companions are.

| | On the raft | On a boat | Pose |
| --- | --- | --- | --- |
| No companion | (−24, 3), the first seat | the same | `crouch_down` |
| One | (24, 3), the second | the same | `crouch_down` |
| Two or three | (−33, −12), the north-west corner | (0, −20), the bow | `crouch_down` |
| The groom at the oar | (±33, −12) | (±13, −18) | `row_side`, mirrored in the west |

- **Not the third and fourth seats**: with four riders on their feet those two are behind them, and he would be a hat with no face.
- **With the pig aboard the riders start elsewhere**, as his page has it, and the fourth of them stands before that corner until he takes a step.
- **The groom rows on his feet**, behind the player who rows: he goes to that corner along the north edge with `run_side`, 160 px a second, begins, and is back in his seat 2 s after the last stroke. If the side changes he runs across, and that is the joke. When he rows and when he does not is the change's.
- **The pig** lies in the middle, as his page says. **Felo's thing** is at (18, −12), behind everybody: the groom at the east oar covers a strip of its edge.
- **Order**: he is added before `Companions`, whose heads go over him; the pig after them; the riders over everybody.
- **In the water**: `swim_down` as a companion, after the last of them: the first swimmer 44 px east of the centre, 14 px between one and the next. The pig swims 25 px ahead of his owner.

## The next beach

- He stands on the next cell to whoever he pays, on the same row if one is free, in `idle_down`; the pig up on his far side, or the bride one cell further out. At the player's west side all of it is mirrored.
- What he owes lies in front of the player's feet, at (−10, 17), (5, 19) and (20, 17) from their point, in the order of the change's table.
- **The bride laughs** (`rie_down`) for 1.5 s when she answers him, and again every 4 to 7 s. After a poor trip she does not stop.
- **With somebody missing** he sits: the man with the pig in `arrima_down`, the other two in the game's `sit_down`. No finger, no looking over the shoulder, and the bride stands still.

## Easy to undo by mistake

- **The captain's cap rests on his ears**, and they stick out under it. With the ears gone it is Ramón's cap or Garrido's.
- **He is grey on every side**: the temples, the brows, a short beard along the jaw, the nape. With a clean round face he is a boy in his father's cap. He has no moustache: a cap and a moustache on one round face belong to somebody else's game.
- **His hands are behind his back.** From the front both cuffs are closed, and from behind there is one pair of hands, clasped, and no other skin on the jacket, in the steps too. From the side the far arm swings with the step: nothing in the change makes him walk.
- **His jacket is open and his trousers are white and short.** Buttoned up he is a captain, and he is not.
- **His finger goes up beside his face, not in front of it**, and there is one. With the whole hand he waves.
- **The groom is the man of the wedding on the beach**: the same body, skin and four tones of cloth. What changed is his hair, the blue tie of the wedding hanging undone, the flower and one white foot. From the front there are 61 px between the two, and that is meant. **His shirt starts two rows under his eyes, between his lapels, and the tie is never red**: white right under his chin with red at both ends is a painted mouth, most of all with his arms up. His hair stands up only on top, in loose tufts: with spikes out to the sides it is not the hair somebody was combed with for a wedding.
- **One foot white and one black.** With two white ones he wears trainers.
- **Each one sits in what he stands in**: grey boots, brown shoes, a shoe and a sock. A bare foot makes shoes come and go with the arrow.
- **The groom sits with his back to us.** From the front he is somebody resting.
- **The rope goes over the shoulder and down to the pig's side.** Round the neck it is something else.
- **The bride's eyes are two arches in the drawing of `rie`**, and its frames do not say `eyes=shut`: a flat lid meets the black of her hair in one bar, and she is asleep or cross. Her mouth is the widest thing in her face, dark brown with two teeth: in white from side to side it is a mask.
- **The arm in `arrima` ends in the air without the pig.** It is never played without him.
- **The box is open and its lid stands behind.** Shut it is a parcel. The slice of cake is what is seen first, pink on top, its cherry over the edge of the lid. The croquette is straight, golden and blunt at both ends, and leans on the lid with no dark line round it: round and brown in the middle of the white, it is a stone. The macaroni salad is one strip before both. The grease has come through the front, in a stain with no pattern.
- **Nothing written on the box**, no ribbon and no price.

## What the code has to give

- **`NpcLookData.gestures`**, if no change before this one has added it (`el-amarillo.md`). The looks here ask for more than their own: `crouch`, `sit`, `look`, `run` and `row` are the game's.
- **An animated sprite in `NpcBody`** with an offset and a flip of its own, as El amarillo needs; and the pig as a child of the man's look, drawn before him or after him.
- **The list of places** above, in `PasajeroKeeper`, before "the nearest".
- **A height of its own** (28 px) for his prompt and for his words, and the post's prompt under it on islands where El amarillo stands.
- **His words over his prompt wherever he is on the screen.** `CallWindows.place` sends them under a prompt whose middle is higher than y 120 (`TOP_BAND_Y`).
- **The lantern's circle** asks whether somebody waits, and where.
- **`crossing_pasajero_look.gd`**: the seat by the number of companions and by the vessel, `run_side` and `row_side` for the groom, `swim_down`; before `Companions`, with the pig after it.
- **The bride's gesture** with a clock, off when somebody is missing.
- **A gesture is painted for every look in the game**: these are 9 more cells on each one's sheet.

## What of the spec it answers

`art-pass`, "The passengers and the pig": three heads and three outfits nobody else has, and the four poses of each. In pixels that change from the front, the nearest to the man with the pig is 282 away, to the man who knows 321; to the groom, after the groom he is, 160 (the rule asks 60). "Solo, by the arrow": the places above, tried on the maps of 80 real islands, 16 of each kind. "Solo at the paddle": the first picture of `pasajeros_a_bordo.png` and the screens of the pig's page.

## Decided here

- **He keeps clear of El amarillo and the arrow, even if a nearer cell is free.** In the nearest one he covers the board, the tin or a face.
- **Each one sits in his own way.** At the game's size that is what tells who it is from the raft: a hat with a pig, a pair of legs, a back.
- **The groom rows from a corner and on his feet.** From his seat the oar crosses two people.
- **The lantern lights one more.** Without it, at night, whoever waits is a shape in the dark, and the passenger is what the arrow is for.
- **The bride has no new drawing but her laugh.** She is the one of the wedding.
