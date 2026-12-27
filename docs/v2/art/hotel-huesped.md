# The hotel by day: what a guest wears, and who is there

![Every drawing beside a person: a player dressed for the part, the icons, Doreen's face, Gary with and without his towel; the lifeguard; the cook; and some of them at dusk, at night and in fog](boards/hotel_huesped_cosas.png)

Row 1: a player with the wristband, the towel and a plank under it, from the front, the side and behind; the wristband, the towel and the bread with something; the row's picture, open and shut; Gary's towel; Doreen for the talk; Gary as he is, and with his towel. Row 2: Yordan looking west, ahead and east, blowing, climbing down, walking off and coming back. Row 3: Migdalia with her ladle, dishing out, pouring, serving, knowing, and with the bag. Row 4, at dusk: Doreen, a page turned, smiling for her picture, a player asleep. Row 5, at night. Row 6, in fog. Row 7: the wristband in the game's own gestures.

![The wristband and the towel on every outfit of the game, from the front, the side and behind](boards/hotel_huesped_puesto.png)
![Every cell of the sheet: the towel alone, with a plank, with a tube and with anything else under it; the boy; and the wristband alone](boards/hotel_huesped_poses.png)
![The pool by day, both frames of its four guests, with three players among them: one swims, one talks to the lady of the complaints, one stands beside the undershirt](boards/hotel_huesped_piscina.png)
![Doreen by day; smiling at whoever takes her picture; at night with somebody who has come to talk, pointing at a star; and with that one asleep on the next chair](boards/hotel_huesped_doreen.png)
![A player dressed for the part walks past the lifeguard, with the row "De huésped" in the meters' window](boards/hotel_huesped_pantalla_playa.png)
![The third plate: Migdalia knows](boards/hotel_huesped_pantalla_bufe.png)

A plank walks past the lifeguard under a towel and everybody sees it but him. A Cuban floats, because his cousin works. A lady has read the same paperback since yesterday, and is as happy as anybody can be on a lounge chair.

Design only: nothing here is in the game yet. Painter: `python3 -I docs/v2/art/painters/hotel_huesped.py`, all of it with no arguments or one board by its name, always the same bytes; it prints whatever breaks the art rules. The chairs, the lifeguard's chair and the towels on them are in [hotel-playa.md](hotel-playa.md); the counter and the table in [hotel-casas.md](hotel-casas.md); the pool in [hotel-piso.md](hotel-piso.md).

## The drawings

| What | Sheet and cell (x, y, w, h) | Becomes | Copied by | Anchor | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- | --- |
| The wristband on the wrist | `sheets/people/item_pulsera.png` and `item_pulsera_boy.png`, 320×128, cells of 32×32 | `game/assets/art/characters/parts/`, each with its `.tres` | by hand: this painter is their recipe | feet on row 30 | the body's own | the last of all, over the towel | the body's |
| The towel on the shoulder: nothing under it, something long, something round, anything else | `sheets/people/item_toalla.png`, `item_toalla_madera.png`, `item_toalla_goma.png`, `item_toalla_bulto.png`, and the four again with `_boy` | the same | by hand | the same | the body's own; it rides the walk's bob | over the hair, under the wristband | the body's |
| Three icons | `sheets/pulsera.png`, `toalla.png`, `pan_con_algo.png`: 0, 0, 16, 16 | `game/assets/art/items/`, the same names | `item_icons.json`, below | as every pickup | 1 | as every pickup | never flip |
| The row's picture | `sheets/status_huesped.png`, 14×7: open 0, shut 7, cells of 7×7 | `game/assets/art/ui/status_huesped.png` and `status_huesped_cerrado.png` | `ui_kit.json`, below | the middle of the row's 9×10 box | 1 | in the window | never flip |
| Yordan on his chair | `sheets/hotel_yordan.png`, 336×52, cells of 48×52 | `game/assets/art/characters/hotel/hotel_yordan.png` | `structure_sheets.json`, below | the chair's place: column 24, row 47 | below | right over the chair, same row | only the whistle: `flip_h` to point west |
| Yordan on the sand | `sheets/people/hair_yordan.png`, `outfit_yordan.png`, 320×128; `data/yordan.tres` | `characters/parts/` with their `.tres`; `game/scenes/npc/looks/` | `companions.json`, "parts" and "clothes" | feet on row 30 | the body's own | layers 2 and 1 | the body's |
| Migdalia | `sheets/hotel_migdalia.png`, 432×80, cells of 48×40: her body at y 0; her head, her arms and what is in her hands at y 40 | `characters/hotel/hotel_migdalia.png` | the same | her feet, (440, 277): column 24, row 34 | below | y 0 behind the counter, y 40 before it | never flip |
| Doreen | `sheets/hotel_doreen.png`, 240×48, cells of 48×48: by day 0 and 48, by night 96 and 144, for her picture 192 | `characters/hotel/hotel_doreen.png` | the same | the chair's place: column 17, row 42 | below | right over the towel of (13,30) | never flip |
| Doreen's face | `sheets/hotel_doreen_retrato.png`, 32×32 | `game/assets/art/portraits/doreen.png` | `portraits.json`, below | as the captain's | 1 | in the talk's window | never flip |
| The four of the pool | `sheets/hotel_huespedes.png`, 96×224, cells of 48×56: the cousin's Cuban y 0, the one with the braids 56, the complaints 112, the undershirt 168 | `characters/hotel/hotel_huespedes.png` | the same | column 24, row 32 of the cell | 2, 1.2 s each | by row, as people | never flip |
| Gary's towel, folded | `sheets/hotel_toalla_gary.png`, 16×12 | `game/assets/art/finds/hotel_toalla_gary.png` | the same | its foot: column 8, row 11 | 1 | by row | never flip |
| Gary with his towel | `sheets/people/hair_turista_toalla.png`, 320×128; `data/turista_toalla.tres` | `characters/parts/`, `npc/looks/` | `companions.json`, "parts" | feet on row 30 | the body's own | layer 2, for `hair_turista` | the body's |

**The recipe** is `docs/v2/art/painters/people_hotel_huesped.json`: two "parts" and one "clothes" for `tools/art/companions.json`, and the new ids for the lists of `tools/art/test_companions.py` and `game/tests/unit/test_look_parts.gd`.

**The rows** of the other files. The hands of each sheet go beside those of their folder in `tools/art/fixes/`, with their own name but for one: `hotel_doreen_retrato.png` goes in as `tools/art/fixes/portraits/doreen.png`.

```json
{"id": "pulsera", "hand": "pulsera.png"}, {"id": "toalla", "hand": "toalla.png"},
{"id": "pan_con_algo", "hand": "pan_con_algo.png"}

{"id": "doreen", "hand": "doreen.png", "size": [32, 32], "outline": "#000000"}

{"out": "characters/hotel/hotel_yordan.png", "frame": [336, 52], "outline": "#000000", "frames": [[{"hand": "hotel_yordan.png"}]]},
{"out": "characters/hotel/hotel_migdalia.png", "frame": [432, 80], "outline": "#000000", "frames": [[{"hand": "hotel_migdalia.png"}]]},
{"out": "characters/hotel/hotel_doreen.png", "frame": [240, 48], "outline": "#000000", "frames": [[{"hand": "hotel_doreen.png"}]]},
{"out": "finds/hotel_toalla_gary.png", "frame": [16, 12], "outline": "#000000", "frames": [[{"hand": "hotel_toalla_gary.png"}]]},
{"out": "characters/hotel/hotel_huespedes.png", "frame": [96, 224], "outline": "#000000", "frames": [[{"hand": "hotel_huespedes.png"}]],
 "loose": [{"rows": [40, 41], "colours": ["#ffffff", "#cbdbfc"]},
  {"rows": [94, 98], "colours": ["#ffffff", "#663931", "#45283c"]},
  {"rows": [154, 154], "colours": ["#ffffff", "#cbdbfc"]},
  {"rows": [185, 189], "colours": ["#ffffff", "#cbdbfc"]}]}

{"name": "status_huesped", "kind": "icon", "size": [7, 7], "layers": [
 {"colour": "#222034", "rows": ["..###..", ".#...#.", "#.#.#.#", "#.###.#", "#.....#", "#.....#", ".#####."]},
 {"colour": "#8be8e0", "rows": ["", "..###..", "", "", "", "", ""]},
 {"colour": "#4fc7d1", "rows": ["", "", ".#.....", ".#.....", "", "", ""]},
 {"colour": "#2fa9c4", "rows": ["", "", ".....#.", ".....#.", "....##.", "....#..", ""]},
 {"colour": "#2b93bd", "rows": ["", "", "", "", "", ".....#.", ""]},
 {"colour": "#ffffff", "rows": ["", "", "", "", ".###...", ".#.#...", ""]},
 {"colour": "#d95763", "rows": ["", "", "", "", "", "..#....", ""]}]}
```

`status_huesped_cerrado` is the same with `#cbdbfc`, `#9badb7`, `#847e87`, `#847e87`, `#ffffff` and `#847e87` in the places of the six colours after the first. The ripples and what is seen under the water have no outline, and the pool's `loose` list says so. All eleven pictures were tried with these rows in a scratch copy: the game's tools give each back pixel for pixel, and `outline_problems` of `tools/art/check.py`, with the rule of an actors' folder, refuses none.

**Where they go.** `game/assets/art/characters/hotel/` is the folder of the hotel's people painted whole, and `game/assets/art/finds/` the one of what can be taken and is bigger than an icon ([hotel-playa.md](hotel-playa.md)): both black-edged, which `check.py` refuses in `structures/`. Each has its `License.txt`: all of it is our own work, on the game's bodies, and the parts', the items', the portraits' and the window's say so too. The lists that check the black edge of `finds/` are in [hotel-playa.md](hotel-playa.md).

**Shadows are the game's.** `shadow_12x7` lies under Yordan on the sand, as under every body, and under Gary's towel with its middle 1 px over its foot. Whoever sits on a chair, stands behind the counter or is in the pool or on its rim has none: the chair's (`shadow_23x5` under the lifeguard's) and the counter's are theirs.

## The wristband

**The rule.** The band is 2×2 px where the sleeve ends and the hand begins: the last two pixels of the sleeve in the light turquoise (`#8be8e0`) and the first two of the hand in the hotel's own (`#2fa9c4`). One of the two is told on any shirt and any skin. It is always on the same wrist: at our left from the front, the near one from the side, at our right from behind.

- **It is one sheet for every outfit**, because the game draws them all over the same arms: long sleeves, short ones and none have their edge in the same place. `WRISTS` has the place in each of the six frames of the walk from each side; the crouch, the swim and the lying cells come from them by `poses.py`, as every part's do, and the boy's by `shrink_walk`.
- **It never lies on the black line** nor outside the arm.
- **Where it does not show**, the arm covers it: the first crouched cell from each side, and the last step from behind.
- **In a gesture**, whose arms are drawn anew, it goes where the skin of that arm begins: the first two pixels of skin that touch the sleeve, and the two of the sleeve they touch (`band_in`). Tried on every gesture of the game: it finds the wrist in every frame that draws the arms from the front, in every one from the side but three of the four of `row_side`, where the oar covers it, and in some from behind, where the body does.

| Pixels of it that show, by column | walk 0 to 5 | crouch 6, 7 | swim 8, 9 |
| --- | --- | --- | --- |
| Row 0, front | 4 3 3 4 4 4 | 0 1 | 3 4 |
| Row 1, side | 4 4 4 4 4 4 | 0 2 | 4 4 |
| Row 2, behind | 4 4 2 4 2 0 | 0 1 | 4 4 |
| Row 3, lying (columns 0 to 2) | 4 4 4 | | |

## The towel

White, with the hotel's two turquoise stripes over its hem, on the other shoulder from the wristband. It covers half the chest from the front, half the back from behind, and from the side the shoulder and what hangs behind it: the other half is always the player's own shirt, so who it is and what they are up to are told at once.

**One sees what is under it.** The plank stands on end, from the ground to 3 px over the head: 5 px wide inside its edge, sawn square, with its end grain at the top, a dark vein and a knot. It is the grey of wood that has been at sea (`#a8a091`, `#cdc5b3`), which is nobody's skin, or one sees somebody with an arm up. Three pixels of it show under the hem. The towel rides the walk's bob over it and the plank stays level. Everybody sees it, and nobody at the hotel says a word, because under a towel nobody looks. It is the joke of the whole piece, and it is also the news a teammate needs: that shoulder is taken.

| Under it | Part | What shows |
| --- | --- | --- |
| nothing of 2 or more | `item_toalla` | the towel hangs flat |
| `driftwood`, `hardwood`, `shovel_oar`, `tabla_surf`, `tabla_vela` | `item_toalla_madera` | the plank over the head and under the hem |
| `inner_tube`, `tire` | `item_toalla_goma` | the black round of it behind the ear and under the hem |
| any other thing of 2 or more | `item_toalla_bulto` | the towel stands out, square, with nothing to be seen |

With several such things in the bag it is the first one's. Fallen or dead, the towel is flat in every part. In a gesture it goes with the chest, as whatever is carried does, and the arms are drawn over it.

## The row in the meters' window

Last under the statuses, a `StatusRow` like the others: the window grows by 10 px.

| | Picture | Word | Bar |
| --- | --- | --- | --- |
| passing | the band, turquoise with its coral seal | "De huésped", cream | `#4fc7d1`, it empties until six |
| outside its hours | the band, grey | "Abre a las 6", `#9badb7` | empty |
| something shows | the open eye there is (`eye_open_plate`, 11×7: the word moves 2 px) | what shows, in the alert's red | the alert's red |

## Yordan

Twenty, dark, black curls that the sun has touched, a turquoise visor with a white peak, the hotel's shorts, a white shirt and a white whistle on a coral cord. Nobody else at the hotel is up high or has a peak that long, and Evelio has grey, a lantern and no whistle. His eyes are two rows higher than the body's, right under the visor, so that there is room for a mouth: his head's part paints them. **He has no zinc on his nose.** Seven pixels under a visor hold two eyes or a white nose: with both, one sees a mask.

| Cell | When |
| --- | --- |
| west, 0 | 4 s, then ahead |
| ahead, 48 | 1 s between one side and the other, and while he talks |
| east, 96 | 4 s, then ahead |
| the whistle, 144 and 192 | 0.12 s each, three times, and the last one held while his words are up. The arm points east; with `flip_h` it points west, and then his place is column 23: at whoever he is calling |
| climbing down, 240 and 288 | 0.4 s each at six in the evening |

From the last rung he stands on the sand at (168, 526) in his own look (`idle_down`, 0.5 s) and walks off at 32 px a second: a cell east to (184, 526) with `walk_side`, and north up column 11 with `walk_up` to (184, 392), in (11,24), some 5 s in all. West of his chair there is only water; the roof of the thatched umbrella of (10,28) opens round him as he goes by. Over the last cell he fades out, and from there on he is not drawn. At six in the morning he is on his chair again, with no walk and no climb. When he is on his chair the chair is its cell 0, and with nobody on it cell 1. The palm of (9, 30) and the thatched umbrella of (10, 35) stand clear of him: one sees all of him, from far off.

## Migdalia

A cook's cap of cloth with the hotel's band, grey at the temples, gold in her ears, an apron over the hotel's shirt, and the brows of somebody who has raised four and has seen a fifth come in. Only from the front: she never leaves her counter. Her head is on the row that goes before the counter, because the rice steams, and nothing white goes across a face. Her arms are too, whole from the shoulder: a turquoise sleeve, its white edge, forearm and hand, with no black line between them. A hand alone on a counter full of food is one more thing to eat.

| Column | What | When |
| --- | --- | --- |
| 0, 1 | the ladle up; and lower, with her eyes shut | 3 s and 0.2 s, from six to six |
| 2, 3, 4 | the ladle in the rice; over the plate; the plate held out | 1 s each, the 3 s of the hold; let go, back to 0 |
| 5, 6 | both hands on the counter, an eyebrow up; the same, blinking | 2.4 s and 0.2 s, from the third plate's words, or from a plate that somebody clears, until the bag |
| 7, 8 | the bag for the road, and the bag a pixel higher | 0.5 s each while its words are up |

**For the ice and the coffee** ([hotel-turno.md](hotel-turno.md)) she stays in column 5, both hands on the counter, for as long as it takes: the tray or the cup is seen from the moment it is in the player's hands. **The counter's prompts** go under the point of (27,17), their top 8 px under it: over it they would cover her face.

**The ranchón's roof opens round her all day**, as it does round anybody behind it, but 8 px higher (`CAP`): at everybody's height one sees a face and no cook's cap. Its foot has to stay more than 7 px south of her feet, as it is (286 and 277).

## Doreen

Sixty, from Canada, and happy. For the talk the sun has got her in one band from cheek to cheek, over the nose, a step pinker than the rest of her; round her eyes she is as pale as the day she came: she took her glasses off to look at the sea. She smiles with her mouth shut, and has no red on her nose or her cheeks: with it she is a clown. By day the hat is wider than anybody's shoulders, the paperback is open and her toes are out. From nine at night to six she has no hat: white curls, a blanket of wool squares she knitted herself, and her eyes on the stars.

| Cell | When |
| --- | --- |
| reading, 0 | 8 s, from six in the morning to nine at night |
| a page turned, 48 | 0.4 s |
| looking up, 96 | 6 s, from nine at night to six |
| she points at a star, 144: an arm straight up from under the blanket, a pink cuff, one finger | 2.5 s |
| waiting for her picture, 192: her face to us, smiling, the book open face down on her lap with her hand on it | from the moment she asks for it until it is taken or six strikes, in place of the first two |

- **Nobody holds a camera**, neither she nor the player: the click and her line tell it.
- **She is an `NpcBody` with no look file.** Its Sprite stays empty and its Shadow hidden; `HotelView` draws her sheet by the clock at the same point, and the talk uses her portrait.
- **She and the chair.** The chair is number 2 of its sheet with its broad striped towel, which is never taken. Its corner is 2, 14 of her cell. She goes over both on the same row, with no shadow of her own.
- **A player on the next chair**, one whose towel is gone, lies as [hotel-playa.md](hotel-playa.md) says: their third lying cell, their point 5 px east and 11 north of the chair's, and over it one picture with two of the hotel's towels, one rolled under the head and one spread on the chest. They close the cuts at the neck, and nobody takes whoever sleeps for dead.
- **Gary's towel** waits folded on the sand, its foot at (250, 490), from the first sight of her until she gives it away, once a run. It is the hotel's towel with a little red man sewn on it, standing, in black sunglasses and blue trunks. He is a whole figure, small and to one side: a round red head in the middle of a white cloth is a devil's face. The towel is round at its folds, and its two bands run down one end of it, clear of him: across him they are the ribbon on a box. In the bag it is a towel like any other. What stands before it opens round what is drawn of it and not round its cell (`picture_rect` from its drawn pixels), as round every look of a find.

## Gary, afterwards

`turista_toalla`: his hat, and under it the towel, hanging over his face, wide over his shoulders and down to his belt, where one corner is lower than the other, with the red man on his chest. One sees where his nose is. Cut straight, it is a lampshade. His sunglasses are what he paid with, so the red man wears them for him. From behind, two white ends show beside his neck. He wears it from the moment he has it to the end of the run.

## The four of the pool

From eight in the morning to six. Two frames each, 1.2 s a frame by the clock, each 0.3 s later than the one before, or they breathe like a choir. They have everybody's size: a head 14 px wide, 18 with the braids, and from its top to the seat some 21 px. A player who stands or swims beside them is as big as they are.

| Who | Their point | What moves |
| --- | --- | --- |
| The Cuban whose cousin pays, on the hotel's air mattress (35 px), his head on its pillow and his toes to the west: dark glasses, a moustache, purple trunks, and on his belly a turquoise plate as wide as the belly: a mound of rice with a slice of plantain on top and black beans all round. One hand holds it there | (232, 338), in the water | the mattress goes down 1 px and up |
| The one with the braids, sitting in a swimming ring 26 px wide: her braids are tied back with a coral band and fall over one shoulder, a pink swimsuit on two straps under her bare neck, a hand on each side of the ring, her eyes shut. Her legs hang over the ring; the water draws a white line across them where they go in, and the feet under it are darker | (276, 334), in the water | she and the ring go down 1 px and up, and her feet take turns |
| The third book of complaints: red bun, dark-rimmed glasses, green swimsuit; the two full books beside her | (216, 296), the middle of (13,18): she sits facing us, her feet in the water | she writes with her eyes on the page, and looks up to one side for the next one |
| The undershirt he took off today and still has on: burnt round it, and on his grey head a handkerchief with a thin blue check and a knot hanging at each side | (296, 376), the middle of (18,23): he sits with his back to us | the water before him |

They stand clear of the ladder and of the steps. A player who swims past a floating one goes before or behind by row, as beside anybody.

## Words

How many px over their point the tail of what they say ends: one clear px over their highest frame.

| Yordan on his chair | Yordan on the sand | Migdalia | Doreen by day | Doreen by night | The cousin's Cuban | The one with the braids | The complaints | The undershirt |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 47 | 31 | 31 | 39 | 32 | 19 | 20 | 22 | 23 |

The two of the rim, when they have the mark of an errand over them, speak over it: the mark at 26, their words at 35 ([hotel-turno.md](hotel-turno.md)).

## What the code has to give

- **A worn thing drawn on the body.** Today a hat or a glove put on is not drawn. `LookComposer` lays over a finished look one part for the towel and then one for the wristband, by the figure of the body, and does it again when what is worn or what is under the towel changes, on every peer. What is worn goes into the look's own key (`PlayerLookData`), or whoever has the same clothes gets the picture of the first one. The cap of [hotel-turno.md](hotel-turno.md) changes the head itself, under both.
- **The wrist as a place of its own** to wear something in, and which of the four towels: a word in the item's data (`under_towel`: "madera", "goma", or empty) is enough.
- **The towel in the gestures** goes to `GesturePainter` laid over whatever is carried, as one picture: it is what goes with the chest.
- **The band in the gestures**, by the rule above, in `GesturePainter`; without it the band is not drawn while a gesture lasts, which is the second best.
- **`SeeThrough` with a number for how high somebody is**: what stands before Yordan opens round his seat, 21 px over his point (`SEAT_AT`), and the ranchón's roof 8 px over everybody's height for Migdalia. The row that is compared is still that of their feet. Neither they nor anybody else on this page opens: they are people, though a cell or he with his chair is over 40 px tall.
- **Migdalia as two sprites** with one frame number: her body on the row of her feet, 277, and her head and arms on the counter's own, 279, with their picture 2 px higher from there. On that row the buffet comes first by the order in the tree: `HotelView` is laid after the island's things.
- **Everything of this page by the clock**, with nothing sent: who is there and in which frame are the same on every peer. Only Doreen's last cell follows something else: the errand of the picture, which every peer knows already.

## Easy to undo by mistake

- **The plank shows, and is a plank**: wide, square and grey, over the head and under the hem. Hidden whole under the towel, nobody laughs and a teammate does not know the shoulder is taken; as thin as an arm and as brown, it is an arm.
- **The four of the pool are as big as everybody.** A face with room for a joke in it is a giant's beside whoever swims past.
- **The towel and the band are on opposite sides.** On the same one, the towel covers the band in half of the cells.
- **The band has two tones.** In one, it is lost on the blue shirt or on the pale hand.
- **Yordan's whistle is round, in two pale greys, with its hole on top**, and its cord runs from under it over his sleeve to his neck, clear of his lips. A white stick with coral near its end is a cigarette.
- **Yordan is not in red.** A lifeguard in red is another country's, and red is what is found first on that beach: the boats' numbers.
- **Faces.** Between white eyes and any other white (a cap, a cord, a plate, teeth) there is at least one whole row of skin. A smile on dark skin is two pixels of its own darker tone, with no white, no red and no colour on the cheeks. Braids hang as braids do. Looked at again after every change, beside the people of the game.
- **What is under the water keeps its skin**, in its two darker tones, and has no black line. With one, the lady of the ring is standing up.
- **The burnt one's knots hang, and his hair shows under the cloth.** Standing up, they are ears; with red dots and no hair it is a toadstool.
- **The plate is wider than what is on it, and the same from either end.** Without its rim, the rice is a cap somebody left on him; with the beans at one end and a fork or the plantain at the other, it is a bird.
- **Between her mouth and the pink there are a chin, a neck and a collarbone.** If they touch, she is putting her tongue out.
- **The bag has the hotel's two bands round it.** Two turquoise marks side by side under its handles are the eyes of a ghost.
- **Behind the bag's handles one sees the cook's shirt**, drawn on the row of her head. The dark of the counter there, right under her chin, is a mouth wide open.
- **The bread shows a dark edge and nothing green.** With a leaf it is a hamburger, and one can tell.
- **Doreen's book has lines and not letters**, and so have the books of complaints.
- **Nobody here wears one player's colour from head to foot.** The green swimsuit, the blue trunks and Gary's red shirt are each half of somebody.

## What of the spec it answers

| It asks | Where |
| --- | --- |
| "the wristband on the wrist and the towel over the shoulder on every body, look and outfit, from the front, the back and the side" | [hotel_huesped_puesto](boards/hotel_huesped_puesto.png), and every pose in [hotel_huesped_poses](boards/hotel_huesped_poses.png) |
| "the one big thing under the towel, seen above and below it"; "the towel is seen in all of them and the wristband from the front and one side" | the same two |
| "the lifeguard's chair with him on it, his whistle at his lips" | Row 2 |
| "Migdalia from the front" | Row 3 and [the buffet](boards/hotel_huesped_pantalla_bufe.png) |
| "Doreen on her lounge chair, by day under her hat and by night without it, with her portrait"; "Gary's towel folded, and Gary with it over his face" | Rows 1, 4 and 5, and [her board](boards/hotel_huesped_doreen.png) |
| "two guests who float, one on an air mattress and one in a swimming ring, and two who sit on the rim" | [The pool](boards/hotel_huesped_piscina.png) |
| "the icons of the wristband, the towel and the bread with something" | Row 1 |
| "What stands before the lifeguard on his chair, or before the cook, opens round their faces" | [The beach](boards/hotel_huesped_pantalla_playa.png) and [the buffet](boards/hotel_huesped_pantalla_bufe.png) |
| "Everything is told apart at 640×360 by day, at dusk and at night" | Rows 4 to 6 and the two screens |

## Decided here

- **The hat is 28 px wide**, and shoulders are 14: at the width of her shoulders it is a cap.
- **The two of the rim face opposite ways**, because (13,18) is on the north rim and (18,23) on the south one, and their feet are in the water. One is known by her face and the other by his back.
- **She floats in a ring and not on her back.** On her back one sees a figure with its arms and legs out; in a ring one sees a lady who has nothing to do until six.
- **Heads.** The new ones differ from every head of the game and of v2, from the front, by 99 px or more of the 18 rows of the head: the complaints' nearest is `hair_marisol` at 99, Yordan's `hair_toallero` at 148, the braids' `hair_tito` at 195, Migdalia's `hair_evelio_descubierto` at 240. The one on the mattress is only seen from the side and the burnt one from behind.
