# The hotel's shift and its shows: the cap, the errands, Yusimí, El Gran Pepín and the conga

![Every drawing beside a player: the rack with its caps, the tray and the cup; Yusimí, El Gran Pepín, his smoke and his rope; the ring, the spilled coffee, the icons, the mark and Evelio with his coffee](boards/hotel_turno_cosas.png)

Row 1: the rack with two caps, one and none; a player with the cap on; the tray from the front with the glass full of ice, from the side half melted, from behind with water; the cup from the front and from the side. Row 2: Yusimí calls through her megaphone, and is a statue with a gull on her; Pepín asks who wants to disappear, holds up the tablecloth, and it worked; the smoke at its thickest; the rope. Row 3: a player; the ring that waits, and the ring half full under somebody who stands on it; the coffee that is spilled, in three moments; the cap's icon, the row's picture, the mark; Evelio carries his coffee by day and drinks it with the lantern in his other hand.

![The cap on the thirteen heads a player can have, from three sides; running, crouched, fallen and swimming; and beside every other cap and hat of the game and of v2](boards/hotel_turno_gorras.png)
![The tray and the cup from three sides, standing and walking; running with the tray; the coffee of whoever ran; crouched with either; and swimming with the tray](boards/hotel_turno_manos.png)
![Doreen's four rings: each while it waits, and with somebody on it; the last is in the pool](boards/hotel_turno_anillo.png)
![The mark over each place an errand goes to: the counter, a guest on the rim, a towel on its chair, a ring; at night the tap with its prompt, the clothesline and the buffet's light; and Evelio, with his coffee on its way](boards/hotel_turno_marca.png)
![The row in the meters' window: on shift, an errand at half its time, its time up, and the coffee in hand](boards/hotel_turno_fila.png)
![The three calls in both languages](boards/hotel_turno_ordenes.png)
![Every frame of Yusimí](boards/hotel_turno_yusimi.png)
![Every frame of Pepín](boards/hotel_turno_pepin.png)
![The trick by night, a frame of the smoke at a time; he calls for them; and his hat, when it was he who went](boards/hotel_turno_humo.png)
![The conga at the corner every half second, by day so that everybody is seen](boards/hotel_turno_conga_esquina.png)
![The same six moments at night, as they are played](boards/hotel_turno_conga_esquina_noche.png)
![Before he sets off, and three moments after he is back at the corner: from the show to the road and home again](boards/hotel_turno_conga_vuelta.png)
![The eight, two beats from the front, the side and behind; and under them the last six with nobody to hold on to](boards/hotel_turno_conga_gente.png)
![By the boats at night: the line dances where it is, and so do two players, one of them with four planks](boards/hotel_turno_conga_botes.png)
![Evelio with his coffee beside himself without it, by day and at night](boards/hotel_turno_buchito.png)
![The same things by day, at dusk, at night and in fog](boards/hotel_turno_horas.png)

Whole screens, and the moment each is for (the corners are the game's own captures, so their clock is the capture's):

![Ten past ten at night: the conga goes to the boats past somebody with four planks in their arms](boards/hotel_turno_pantalla_conga.png)
![Eleven in the morning: the call to be a statue is up, she is one herself, and a tray goes by behind](boards/hotel_turno_pantalla_juego.png)
![Half past ten at night: who wants to disappear? The guard has eyes for him alone](boards/hotel_turno_pantalla_mago.png)
![Ten in the morning with the cap on: the ice gets there as water, with the mark, the words, the prompt and the errand's row](boards/hotel_turno_pantalla_turno.png)

A cap is all it takes to work here. The entertainer has asked four thousand people where they are visiting from and still wants to know. The magician's cape was a tablecloth, and it has the stain; when the trick works, nobody is more surprised than he is. And at ten the whole show goes for a walk behind a man who is not dancing.

Design only: nothing here is in the game yet. Painter: `python3 -I docs/v2/art/painters/hotel_turno.py`, after `hotel_gente.py`, whose people the conga is made of. It gives the same bytes every time, prints whatever breaks the art rules or jumps in the conga, and then returns 1. The stage, its bulbs and its microphone are in [hotel-piso.md](hotel-piso.md), the lobby in [hotel-casas.md](hotel-casas.md), Evelio and everybody of the show in [hotel-gente.md](hotel-gente.md), the towel, the wristband and the guests who ask in [hotel-huesped.md](hotel-huesped.md).

## The drawings

All in `sheets/`. "Point" is the pixel of the cell that goes on the middle of the cell somebody stands on. It is the same in every cell of a sheet, so nothing jumps from one drawing to the next.

| What | Sheet and cells | Becomes | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- |
| The cap on each head | `sheets/people/hair_<head>_gorra.png`, thirteen, 320×128, cells of 32×32, feet on row 30 | `game/assets/art/characters/parts/`, each with its `.tres` | the body's own | layer 2, **in place of** `hair_<head>` | the body's |
| Its icon | `gorra_del_hotel.png`, 16×16 | `game/assets/art/items/gorra_del_hotel.png` | 1 | as every pickup | never |
| The cap in the row of the meters' window | `status_gorra.png`, 7×7 | `game/assets/art/ui/status_gorra.png` | 1 | the middle of the row's 9×10 box | never |
| The rack | `hotel_perchero.png`, 34×39, one cell; point 17, 37 | `game/assets/art/structures/hotel_perchero.png` | 1 | by row, at (33,21) | never |
| Its caps | `hotel_perchero_gorras.png`, 68×39, cells of 34×39: two caps, one; the rack's own point | `game/assets/art/finds/hotel_perchero_gorras.png` | 1 each; with none left, nothing | right over the rack, at its place | never |
| The tray | `hotel_bandeja.png`, 96×96, cells of 32×32: ice, half, water across; front, side, behind down | `finds/hotel_bandeja.png` | 1 each | over the body and its hands; **under** it from behind | with the body |
| The cup | `hotel_cafe.png`, 64×96, the same rows | `finds/hotel_cafe.png` | 2, the steam, 0.4 s | the same | with the body |
| The coffee that is spilled | `hotel_cafe_botado.png`, 72×20, cells of 24×20, point 12, 15 | `finds/hotel_cafe_botado.png` | 0.1 s, 0.1 s, and the third stays 20 s | on the ground, under everybody | never |
| The ring | `hotel_anillo.png`, 304×26, cells of 38×26, point 19, 13 | `structures/hotel_anillo.png` | 0 to 3 it waits, 0.2 s each; 4 to 7 it fills | over the ground and the water, under everybody and their shadows (z -8) | never |
| The mark | `hotel_marca.png`, 22×9, cells of 11×9, tip at 5, 7 | `structures/hotel_marca.png` | 2, 0.4 s | in the HUD's layer | never |
| Yusimí | `hotel_yusimi.png`, 224×336, cells of 56×48, point 28, 43; the rows below | `game/assets/art/characters/hotel/hotel_yusimi.png` | below | by row, before the microphone | she calls to the right; flip to call to the left |
| The bodies of her calls | `hotel_ordenes.png`, 112×28, cells of 28×28: walk, walk, statue, down | `structures/hotel_ordenes.png` | walk 2, 0.25 s; the others 1 | in the call's window | never |
| El Gran Pepín | `hotel_pepin.png`, 112×480, cells of 56×48, point 28, 43; the rows below | `characters/hotel/hotel_pepin.png` | 2 a row | by row, before the microphone | never: whoever goes is always on his left hand |
| The smoke | `hotel_humo.png`, 264×52, cells of 44×52, point 22, 46 | `structures/hotel_humo.png` | 6, 0.12 s each | over whoever goes, under Pepín and his cloth | never |
| The rope of handkerchiefs | `soga_panuelos.png`, 16×16 | `game/assets/art/items/soga_panuelos.png` | 1 | as every pickup | never |
| The conga | `hotel_conga.png`, 192×1344, cells of 32×32, point 16, 27: three rows each (front, side, behind) for the singer 0, the bongó 96, the guitar 192, the tres 288, she of the couple 384, he 480, the one with the towel 576, the burnt one 672; from 768 the last six again in the same order, their arms hanging | `characters/hotel/hotel_conga.png` | 6, 0.2 s each: a round is 1.2 s, as the son's | by row, as people | the side faces right |
| Evelio with his coffee | `hotel_evelio_cafe.png`, 576×240, cells of 48×40, point 24, 35: front, side, behind by day at 0, 40, 80, with the lantern at 120, 160, 200 | `characters/hotel/hotel_evelio_cafe.png` | columns 0 to 5 he walks with it, 6 to 11 he drinks as he walks | as `hotel_evelio.png` | the side faces right |

**Nothing here opens round whoever stands behind it.** The rack is 39 px tall, one less than a picture that has to (`SeeThrough.TALL_PX`). The cells of Yusimí, Pepín and the smoke are taller, for what they lift and for the second the smoke is up: they get no `SeeThrough`.

**The rows that copy them**, with the sheets in `tools/art/fixes/structures/`, the two icons in `tools/art/fixes/items/`. For `structure_sheets.json`:

```json
{"out": "structures/hotel_perchero.png", "frame": [34, 39], "frames": [[{"hand": "hotel_perchero.png"}]]},
{"out": "finds/hotel_perchero_gorras.png", "frame": [68, 39], "outline": "#000000", "frames": [[{"hand": "hotel_perchero_gorras.png"}]]},
{"out": "finds/hotel_bandeja.png", "frame": [96, 96], "outline": "#000000", "frames": [[{"hand": "hotel_bandeja.png"}]]},
{"out": "finds/hotel_cafe.png", "frame": [64, 96], "outline": "#000000", "frames": [[{"hand": "hotel_cafe.png"}]],
 "loose": [{"rows": [17, 82], "colours": ["#ffffff"]}]},
{"out": "finds/hotel_cafe_botado.png", "frame": [72, 20], "outline": "#000000", "frames": [[{"hand": "hotel_cafe_botado.png"}]],
 "loose": [{"rows": [4, 17], "colours": ["#663931", "#8f563b"]}]},
{"out": "structures/hotel_anillo.png", "frame": [304, 26], "frames": [[{"hand": "hotel_anillo.png"}]]},
{"out": "structures/hotel_marca.png", "frame": [22, 9], "frames": [[{"hand": "hotel_marca.png"}]]},
{"out": "characters/hotel/hotel_yusimi.png", "frame": [224, 336], "outline": "#000000", "frames": [[{"hand": "hotel_yusimi.png"}]],
 "loose": [{"rows": [320, 326], "colours": ["#ffffff"]}]},
{"out": "structures/hotel_ordenes.png", "frame": [112, 28], "frames": [[{"hand": "hotel_ordenes.png"}]]},
{"out": "characters/hotel/hotel_pepin.png", "frame": [112, 480], "outline": "#000000", "frames": [[{"hand": "hotel_pepin.png"}]]},
{"out": "structures/hotel_humo.png", "frame": [264, 52], "frames": [[{"hand": "hotel_humo.png"}]],
 "loose": [{"rows": [0, 49], "colours": ["#696a6a", "#847e87"]}]},
{"out": "characters/hotel/hotel_conga.png", "frame": [192, 1344], "outline": "#000000", "frames": [[{"hand": "hotel_conga.png"}]]},
{"out": "characters/hotel/hotel_evelio_cafe.png", "frame": [576, 240], "outline": "#000000", "frames": [[{"hand": "hotel_evelio_cafe.png"}]],
 "loose": [{"rows": [16, 224], "colours": ["#ffffff"]}]}
```

For `item_icons.json`:

```json
{"id": "gorra_del_hotel", "hand": "gorra_del_hotel.png"}, {"id": "soga_panuelos", "hand": "soga_panuelos.png"}
```

For `ui_kit.json`:

```json
{"name": "status_gorra", "kind": "icon", "size": [7, 7], "layers": [
 {"colour": "#4fc7d1", "rows": ["", "..###..", "..##...", ".####..", "", "", ""]},
 {"colour": "#62d5d8", "rows": ["", "", ".#.....", "#......", "", "", ""]},
 {"colour": "#ffffff", "rows": ["", "", "....#..", "", "", "...####", ""]},
 {"colour": "#2fa9c4", "rows": ["", "", ".....#.", ".....#.", "######.", "", ""]},
 {"colour": "#cbdbfc", "rows": ["", "", "", "", "", "", "....##."]},
 {"colour": "#9badb7", "rows": ["", "", "", "", "", "", "......#"]}]}
```

In a scratch copy the game's own tools give them back pixel for pixel, and `outline_problems` of `tools/art/check.py`, with black for `characters/` and `finds/` and the dark tones for `structures/`, refuses none. Loose are the steam, the spilled drops, the smoke's grey edge and the strokes of her clapping.

**The gestures.** `gestures_hotel_turno.txt` has four that anybody can make, from the front, the side and behind: `bandeja` (the tray), `taza` (the cup), `apura` (running with the tray) and `conga`. They go to `tools/art/gestures.txt`. The others in that file, and `people_hotel_turno.json`, are what the sheets of Yusimí, Pepín, Evelio and the conga's first two are painted from, and stay in this folder: nobody else makes them.

**The two new folders.** `structures/` refuses a black line, so whoever is painted whole goes to `characters/hotel/` ([hotel-gente.md](hotel-gente.md)) and what is carried, served or worn to `finds/` ([hotel-playa.md](hotel-playa.md)). Each has its own `License.txt` (own work), and `finds` joins the lists that check its black edge, which [hotel-playa.md](hotel-playa.md) has.

**The thirteen heads with the cap** are copied as they are, `.png` and `.tres`, and their ids join the list in `game/tests/unit/test_look_parts.gd`. In that folder's `License.txt` the cap is ours, over the hair of the MetroCity pack (CC0) in `hair_0_gorra` to `hair_7_gorra` and over our own in the other five.

Everything else is our own work on the game's bodies.

## The cap

Turquoise like everything the hotel owns, a white peak that is long from the side, two light strokes on the front where a word would be. From behind, the hair in its gap and the strap in its own shade: a white one there is a row of teeth on a dark head.

**The rule.** The cap is one drawing for every head, on rows 2 to 11 of the standing cell. Of the hair under it stays what is lower than row 8; above that row the cap takes its place. The eight heads anybody can have and the bearded one follow it as they are.

- **A head that is a hat gives way whole** (the red band, the red cap, the yarey): of it stays the dark hair at the nape and the temples, from row 12 in front and 10 on the other sides. Nobody wears a cap over a hat.
- **The afro is drawn once more** (`ESPENDRU` in the painter): it does not go under. It comes out as one soft cloud at the temples, joined to them, and behind; the forehead is clear.
- **The other poses come from the three standing ones**, by the rule every head follows (`companions.sheet_of`): the walk, the crouch, the water, the fall.

It is told from the others by its colour, its white peak and its two strokes: the game's red one has a dark peak, El amarillo's is yellow and straight up, the captain's is wide and flat, the clerk's has a band and a badge, Evelio's is a flat grey one and Cuco's is straw. The last row of [its board](boards/hotel_turno_gorras.png) has all of them on the same man.

**The rack** is white bentwood with turquoise tips, four hooks, three feet and room for four caps: there were never more than two. They hang across from each other, one high and one low. The low one goes first. The caps are a second picture over the stand: with one left it is its second cell, and with none it is not drawn.

## What the hands do

**A tray is no load.** Whoever has it walks upright, chin up, and the tray is always level: while the body goes up and down with the step, it stays where it is. It is held in both hands before the chest. From behind, the glass and its end of the tray come out at the holder's left.

| | The gesture | The thing |
| --- | --- | --- |
| Standing, walking, with the tray | `bandeja`, frame 0; 0 to 5 with the walk | `hotel_bandeja.png` in the body's own 32×32 cell |
| Running with it | `apura`, 0 to 5 with the run | the same |
| Standing, walking, with the cup | `taza`, the same | `hotel_cafe.png` |
| Running with the cup, for the half second it lasts | the game's own run | `hotel_cafe.png` still in the hands; then the spill, 10 px in front of them, and the run goes on with empty hands |
| Crouched | the game's own crouch, with no gesture | the tray 7 px lower, set on the ground before their feet, and over it the mouth and the shirt: at 4 it is a head on a platter. The cup 6: at 4 it covers the eyes |
| Swimming with the tray | the game's own swim | the tray 1 px higher than on land, afloat on the water line before the chest. From behind it is under the body, as on land |
| Swimming with the cup | the game's own swim | none: the first stroke spills it, and nothing is drawn on the water |
| Diving or fallen, with either | the game's own | none: it is lost |

**The glass** is full for the first third of its 4.5 s, half for the second and water for the last. It is on the holder's left, past the cheek: both eyes are always in sight.

**Swimming with a tray is allowed**, and that is the joke: the ice gets there dry, and whoever carries it does not.

**The cup** is held at the chest, with the chin over it. Its steam rises beside the neck.

**The coffee on the ground** has no place taken and is no thing to pick up. It goes by itself, or when they leave.

## Where to go

**The mark** points down at the place or the person, in the HUD's layer, white with the hotel's stripe, and dips 1 px. Its tip, from the point:

| The guests on the pool's rim | Evelio, with his coffee on its way | The buffet's counter, (27,17), for the ice, the coffee and the light | A towel on its chair | The ring | The tap, from the middle of (23,15) | The clothesline, from the middle of (26,14) |
| --- | --- | --- | --- | --- | --- | --- |
| 26 px over | 33 over | 36 over | 33 over | 14 over | 12 to the west, 34 over | 5 to the east, 37 over |

Whoever has it over them has their words over it, 9 px higher than its tip: 35 for the guests on the rim, 42 for Evelio. When what it marks is out of the picture, it is a teammate's arrow (the two pieces the game has), in the mark's white, by those same rules.

**A towel hung on the line** for Evelio is `hotel_toalla_tendida.png`, on the two free pegs: [hotel-playa.md](hotel-playa.md) has it and its place.

**The ring** is where to stand for the picture: eight dashes laid flat, 32×20, and in them two soles, one a step before the other.

| | Frames |
| --- | --- |
| Nobody on it | 0, 1, 2, 3: it breathes, 0.2 s each |
| Somebody still on it, and Doreen is looking (2 s) | 4, 5, 6, 7: two dashes more in turquoise every half second |
| The last one, in the pool, during its hold of 1 s | the same four, 0.25 s each |

- **It lies on the ground**: a `Sprite2D` of that player's own peer in the world's canvas at z -8 (over `DecorView`'s -9 and the pool's -24, under every shadow at -1), with an unshaded material. It is only there from eight to six, so the night never falls on it.
- **It is no light.** Dashes, a dark edge, nothing inside but the soles. The guard's light is a full circle with a clear edge; a ring that filled its floor could be taken for it.
- **Doreen poses for all of it.** From when she asks until the picture is taken or six strikes she holds cell 192 of her sheet: she smiles, with her book on her lap ([hotel-huesped.md](hotel-huesped.md)). No camera is drawn in anybody's hand.

**The row in the meters' window** is the wristband's own ([hotel-huesped.md](hotel-huesped.md)), the last under the statuses, and with the cap on it is the cap's:

| | Picture | Word | Bar |
| --- | --- | --- | --- |
| On shift | the cap | "De turno", cream | none |
| An errand | the cap | its name, cream | `#4fc7d1`, it empties in 40 s |
| Its time is up | `eye_open_plate` in the cap's place, and the word 2 px further | its name, in the alert's red | empty |
| The coffee in hand | the cap | "El café", cream | none |

## Yusimí

Twenty-five, and she has had two coffees. Brown skin, her hair brushed back and gathered high in a puff of curls with a coral band, gold hoops, the hotel's shirt tied at the waist, white shorts. Her eyes are one row higher than the body's, with a full row of skin under them, and her smile is 2 px of a darker tone of her own skin. The megaphone is bigger than her head, white with a grey mouthpiece, and she never puts it down.

She stands on the stage before the microphone, which she does not need: point 399, 365, from her announcement, ten seconds before the hour, until her last line has been read.

| Row | What | Frames | When |
| --- | --- | --- | --- |
| 0 | `espera` | 2; the second, a blink, 0.15 s every 3 s | between two lines |
| 1 | `pregona` | 2, 0.25 s | while a line of hers is up: announcing, somebody is out, somebody wins, somebody leaves |
| 2 | `pregunta` | 2, 0.5 s | "¿Y tú de dónde nos visitas?": the megaphone at her ear, to hear the answer |
| 3 | `camina` | 4, 0.15 s | the call to walk, and she does it |
| 4 | `estatua` | 2: a statue; a statue with a gull on her head | the call to be one. The gull comes for the last second, once a game |
| 5 | `abajo` | 2, 0.5 s | the call to get down |
| 6 | `aplaude` | 2, 0.15 s | for 2 s after somebody is out or wins |

**Her calls** stand at the foot of the view, over the item bar and under everybody's feet: a window 34 px tall with its middle at 320, 286, its foot 3 px over the row where the game gives its notices (`foot_y` of `run_hud.gd`, 306), and as much higher as that row when it has two lines. Up by the goal row it is over the cook's face, or over hers. In it, 6 px from its left, one of the three bodies, and 12 px after it the word in **the large letters, in both sizes of letters**. The window is as wide as its word: from 83 px (`Walk!`) to 117 (`¡A caminar!`). The body is cream on the dark of the window, in the hotel's shirt: it is nobody, so it is everybody. The one that is a statue has a stand under it; the one that gets down has an arrow over it.

## El Gran Pepín

Seventy, thin, pale, no hair at all under the top hat. His eyes are two rows higher than the body's, with their lids over them and a full row of skin under them; then a white handlebar moustache in two halves, its tips past his cheeks and turned up, and a mouth of 2 px. The hotel's shirt with a coral bow tie, black trousers. The cape is a tablecloth, coral and cream checks of 3 px, and on it the stain of a stew that no wash took out: a ring the gold of old broth, 6 px wide, with a pale edge where somebody scrubbed.

He stands where she does, 399, 365. The trio plays from the sand ([hotel-gente.md](hotel-gente.md), "On the magician's night").

| Row | What | Frames | When |
| --- | --- | --- | --- |
| 0 | `espera` | 2; the second, a blink | while nobody speaks |
| 1 | `discurso` | 2, 0.4 s | his lines |
| 2 | `invita` | 2, 0.5 s | the 10 s in which he asks |
| 3 | `tapa` | 2, 0.12 s | the cloth held up at his left, in front of whoever goes |
| 4 | `pase` | 0, 0.12 s; 1, 0.12 s | it is whisked away |
| 5 | `asombro` | 2: 0.5 s, 1.5 s | it worked: his hands to his face, and his hat jumps. The cloth lies in a heap where they stood, with its stain up |
| 6 | `busca` | 2, 0.6 s | he has picked it up, and looks for them behind it |
| 7 | `clama` | 2, 0.4 s | once their picture is back: he calls toward the boats |
| 8 | `venia` | 2: 0.3 s, 1 s | the bow after it, and at midnight |
| 9 | `sombrero` | 2 | nobody went up, and he did |

**The trick**, from the press. Whoever goes is drawn at once on the stage, 16 px to his left (415, 365), turned to us, on the screens of the others; their own is black.

| s | Pepín | The smoke, point 415, 365 | Whoever goes |
| --- | --- | --- | --- |
| 0.00 | `tapa` 0 | 0 | behind the cloth |
| 0.12 | `tapa` 1 | 1 | behind the cloth |
| 0.24 | `pase` 0 | 2, the thickest | gone |
| 0.36 | `pase` 1 | 3 | |
| 0.48 | `asombro` 0, the cloth on the boards | 4 | |
| 0.60 | `asombro` 0 | 5 | |
| 0.98 | `asombro` 1 | none | |
| 2.48 | `busca`, the cloth in his hand again, until their picture is back | | |

**The smoke** is one cloud with a grey edge, never white all over and never bigger than a person and a half. A handkerchief comes down out of it in its last three frames, swinging: lilac with white dots and a white hem. **With reduced flashes** it is frame 2 alone, for 0.72 s, and then nothing.

**If nobody goes up**, the smoke is at his own point, over him. From its fourth frame there is only his hat on the boards, with a corner of the same handkerchief that looks out from under it now and then (frame 1, 0.3 s every 2 s). He is back after 20 s, in the smoke again, with `venia`.

**The rope** is the coil every rope of the game is, made of the four handkerchiefs: coral, white with dots, yellow and lilac, pinched where they are tied.

## The conga

Evelio leads it with his lantern, as he walks every night (`hotel_evelio.png`, or `hotel_evelio_cafe.png` if he had his coffee that day): he is not dancing. Behind him go eight, two by two, in this order: the singer with a maraca up and the bongó with a cowbell; the guitar and the tres with theirs on their backs; the couple; the one with the towel and the burnt one. The first two lead with a hand in the air, from the side the far one, up before the face with sand between, and have the other at the hip. The other six have both hands on whoever goes before, and only while there is somebody.

**Hands on somebody, or arms hanging.** Numbers 2 to 7 have their hands on whoever goes before from the second he sets off (0) until one of the two, they or the number before them, turns off the paving for home. Number *i* does when `led`, that goes on counting while he stands at the corner, is 576 + 22 + 15 *i* + the x of their own place - 312. Till then the two are never more than 25 px apart. On every other step, down from their places before he sets off and home after it, the cell is the one **576 px lower** in the sheet: the same frame, hips and hop, with the arms hanging. Alone with both hands in the air one gives oneself up, and with both before one walks in one's sleep. The first two have the same rows all the way.

**Frame** = floor(5 s) + 3 for the second of each pair, - 1 for the burnt one, mod 6: the two of a pair always swing to opposite sides, and he is one frame behind everybody.

**The guitar and the tres** hang from a strap that goes from the left shoulder to the right hip, with their strings outwards and the neck up over that shoulder, beside the hair. From behind it is the whole instrument, with its hole, its bridge and its waist; from the side its edge; from the front the neck, the pegs and the strap.

**Where each is**, from his road alone. `led` is how many px he has walked since the corner by the pool: 0 there, 288 by the boats, 576 when he is back. He walks 35.2 px a second and stands 8 s by the boats.

- Number *i* (0 to 7) is `led - 22 - 15 i` px after the corner, on his own road. The last one is 127 px behind him, inside the 8 tiles. Less than 0 is before the corner, on the paving in front of the stage: that is where they all are as he sets off.
- They go 5 px to the right of the middle of the road and 5 px to the left of it, one yes and one no.
- **The corner is a bend.** From 12 px before it to 12 px after it, "to the right" turns from north to west little by little, `s² (3 - 2s)`. Nobody goes farther than 2 px from one frame of the game to the next, and the painter counts it.
- **At the end of the road** each turns round in the last 8 px and the first 8 of the way back. While the line passes him and itself, it keeps 7 px to its right, and the two sides close to 2 px.
- **He stands, and the line dances where it is**: the same frames, in the same places.
- **Back at the corner** he turns to the stage, and they go on past him by the same rule, east along the paving, each to the column of their own place and up to it. The last is home 7.5 s after he stops. Before he sets off they come down the same way: each leaves as many seconds before as their way takes, 2.9 the farthest.
- **If he leaves the line on the way**, to walk somebody out, the end of the road is where he left it: the same rule with that number, and never less than 16, in place of 288.
- **At a landing** at that hour they are on the road already, as he is.
- **At midnight** the singer says good night, and they are gone.

The front row is for whoever walks toward us, the back one for the way up, the side one for the paving, flipped on the way out. `conga_at`, `everybody_at`, `holds_on` and `guard_at` in the painter are the rule in code.

**By night only the lantern is seen from far**, and the first two in its light. The rest are shapes in the dark that move together, and that is how a conga is told at a glance: [the second board of the corner](boards/hotel_turno_conga_esquina_noche.png).

**A player who is in it** dances where they are and how they are going: with empty hands, `conga` with the frames of their own walk, or 0.2 s each if they stand. With anything in their hands, they carry it as they always do, planks too, and dip 1 px on the beat, every 0.6 s (`BodyBounce`). Nobody puts them in the line and nobody moves them.

## Evelio with his coffee

The hotel's cup at his chest, in the hand that has no lantern, and a small steam. **He has two arms**: the one with the cup is out of the walk, and by night the other one has the lantern and does not swing. Two rounds of his walk (12 steps of 0.16 s) carrying it, then one with it at his mouth and **his eyes shut**, and again, until six the next morning. He knows the paving by heart. The steam goes with him the whole night: the cup is never empty, nobody has asked why. When he drinks, the cup is tipped and what is in it is not seen.

**With the cup he never uses `hotel_evelio.png`.** While he stands, at the booth, by the boats and at the corner: column 0 for 1.2 s, column 6 for 0.8 s, and at the show the same two of the side row. In front of the conga he walks as on any night, with his cup. He says that there is no hurry without stopping. His wave to Yordan is column 6 held 1 s: he lifts the cup.

`hotel_evelio_luz.png` has his lit glass also here: its columns 0 to 5, for both halves of this sheet. **By the boats, at (19,42), his front cells are flipped**, as those of `hotel_evelio.png` are there ([hotel-gente.md](hotel-gente.md)): the lantern over the sand, the cup at the water's side.

## Words and prompts

How many px over their point the tail of what they say ends, hats, gull and lifted hands counted:

| Yusimí | Pepín | The singer in the conga | Evelio with his coffee |
| --- | --- | --- | --- |
| 35 | 37 | 33; on the road, beside the line | 28 |

**On the road between the corner and the boats, both ways, the singer's words go to the west of the line** and not over her: whoever comes behind her is over her on the screen, and there they cover the guitar and the tres. The window has its tail at its right end, with the tip 24 px west of the middle of the road (x 288 on the island) and 17 px over her point, level with her face. Evelio's go there too while he has the line behind him, over hers if both are up.

With a mark over them, 9 px over its tip ("Where to go").

A prompt for the stage goes under the player, its top 8 px under their point: over them there is the stage. The counter's (the ice, the coffee, the light) goes under the point of (27,17) and the rack's under the point of (33,21), both with their top 8 px under it: over them there are the cook's face and the caps. The prompt to hand something over goes under whoever asked, its top 15 px under their point (clear of feet that hang from the rim into the water), for their words are over them; for Evelio it is the same 15. With a mark up at a place, the prompt there is over its point with its foot 9 px over the mark's tip, as a person's words: 43 px at the tap, 46 at the line, 42 at a towel on its chair, 23 at the last ring. While the key is held it goes under the thing, as every hold of the game.

**Shadows** are the game's own: `shadow_12x7` (`DropShadow.LARGE`) under everybody, also under each of the conga, and `shadow_23x5` (`LYING`) under the rack, both with their middle 1.5 px under the point. None for the tray, the cup, the megaphone, the smoke, the ring or the spill.

## Easy to undo by mistake

- **The peak is white and long.** Short or turquoise, from the side it is a bathing cap.
- **The two strokes are not letters**, and nobody writes the hotel's name on them.
- **The tray never goes up and down.** Moving with the step it is a steering wheel.
- **Two caps on the rack at two heights.** At the same one it is a pair of scales.
- **The soles in the ring are one a step before the other.** Side by side they are two eyes in a face.
- **The ring has nothing in its floor.** Filled, it is the guard's light.
- **The smoke has one grey edge for the whole cloud.** An edge for each puff, and it is a bunch of grapes.
- **Yusimí's eyes touch nothing white.** There is a full row of skin under them, no teeth, no red on her lips: on brown skin at this size, white under the eyes is one white grin, the mask of an old racist caricature. The same for every head with the cap on: the peak ends a row of skin or more over the eyes, and the glass and the cup keep clear of them.
- **Her hair is hair**: brushed back from the forehead and gathered, one mass with its curls inside. The afro under the cap too: nothing stands out all round like spikes.
- **Pepín's moustache is white, in two halves, and a row of skin under his eyes.** Dark, it is a mask. In one piece and touching his eyes, it is a grin with teeth.
- **Nobody has three arms.** What a hand holds up is drawn with that arm, and the body under it is painted without it: Evelio with his cup, and with a hand to his cap while he has the lantern; the conga's first two. The singer's step is seen under her hem, for a foot beside the dress is one more hand.
- **Yusimí down on the floor has her arms on her shoulders**, and her hands on the boards beside her knees.
- **The stain is on every cell of the cloth**, and the cloth is in every cell he stands in: it never vanishes with whoever goes.
- **The stain is gold with a pale edge, and the handkerchief is lilac.** A stain that is red or dark is blood; a handkerchief in the cloth's colours is a piece torn out of it.
- **The checks are coral and cream.** In clear red and white with the turquoise shirt beside it, it begins to be a flag.
- **Yusimí does her own calls, and does them well.** She laughs with whoever plays, and never at whoever is out: she claps for them.
- **The instruments hang with their strings outwards.** Turned round, in one flat brown, they are a sack or a wing.
- **Evelio is not dancing.** One frame of a hip, and the line he says is a lie.
- **The microphone stays on the stage behind the two.** Neither uses it. That is why it is on.

## What the code has to give

- **A head with the cap on.** What is worn is not drawn today. With `gorra_del_hotel` on, `LookComposer` takes `hair_<head>_gorra` for `hair_<head>`, on every peer, and does it again when it comes off. The towel and the wristband of [hotel-huesped.md](hotel-huesped.md) are laid over that.
- **The rack's caps** from the number that is left: a second sprite over the stand, with frame 0, frame 1 or none.
- **A thing in both hands over the body, and under it from behind**: the tray and the cup, one sprite with the body's own cell and place, `flip_h` with it, lower in the crouch and 1 px up in the water ("What the hands do"). It is not `HeavyLoads`.
- **The four gestures by state**: a tray or a cup in hand, and in the conga with empty hands.
- **The spill by its own peer**, from the message that the cup is gone, at the place its holder ran.
- **The ring and the mark for one player alone**, on that player's peer: the ring on the ground, in the world's canvas at z -8; the mark in the HUD's layer, that the night does not dim.
- **A side for the words of the conga**: to the west on the road ("Words and prompts"), with the tail at the window's right end.
- **The volunteer drawn on the stage** for the others from the press to 0.24 s, then hidden until they stand under the thatched umbrella.
- **The conga by the clock**: eight sprites, no body, no cell taken, placed by the rule above from `hotel_round` alone; `hotel_gente`'s sheets for whoever is at home.
- **The pool's light under whoever stands before it.** The heads of those who go by on the south rim are over the lit water, and the night dims them as it does the rest of them.
- **The look of the rope.** What they get is an ordinary `rope`, which goes in a pile with the others. Its picture `soga_panuelos` is for the notice of what one got, and for the thing on the ground if it does not fit; in the bag it is a rope.

## What of the spec it answers

| It asks | Where |
| --- | --- |
| "the cap on every head, look and outfit, from the front, the back and the side, and its icon" | [The caps](boards/hotel_turno_gorras.png); row 3 of the first board |
| "the rack, with the caps that are left on it; the tray with a glass, full, half melted and water, and the cup, in both hands, clear of the face; the coffee that is spilled" | Row 1, and [the hands](boards/hotel_turno_manos.png) |
| "the ring on the ground, and the mark over the place an errand goes to" | [The ring](boards/hotel_turno_anillo.png), [the mark](boards/hotel_turno_marca.png), [the ice](boards/hotel_turno_pantalla_turno.png) |
| "while they have an errand its name, with a bar that empties until its time is up, and then the open eye"; "with the guard's coffee in hand it reads 'El café', with no bar" | [The row](boards/hotel_turno_fila.png) |
| "Yusimí with her megaphone, and the three small bodies of her calls" | [Yusimí](boards/hotel_turno_yusimi.png), [her calls](boards/hotel_turno_ordenes.png), [the game](boards/hotel_turno_pantalla_juego.png) |
| "El Gran Pepín in a cape that was a tablecloth, which stays when somebody goes, his smoke, and the volunteer's rope of handkerchiefs"; "With reduced flashes the smoke does not flash" | [Pepín](boards/hotel_turno_pepin.png), [the trick](boards/hotel_turno_humo.png), row 2 |
| "the conga, eight people two by two who dance along a line that bends, from the front, the back and both sides; the guard at its head" | [The eight](boards/hotel_turno_conga_gente.png), [the corner](boards/hotel_turno_conga_esquina.png) |
| "the line bends round the corner, nobody in it goes farther than 2 px from one frame to the next, and the lantern is always ahead" | the same board, and the painter's own count |
| "told at a glance at 640×360 and at night, by the lantern that goes in front" | [The corner at night](boards/hotel_turno_conga_esquina_noche.png), [the screen](boards/hotel_turno_pantalla_conga.png) |
| "the guard with a cup" | [His coffee](boards/hotel_turno_buchito.png) |

## Decided here

- **Yusimí and Pepín are sheets and never a look**: nobody turns to talk to them, and their arms are nobody else's. Counted from the front, standing, on the same body and clothes, the nearest head to hers is `hair_novio_fugao` at 145 px and to his `hair_de_civil` at 159; the rule asks 60.
- **The cap is a head of its own and not a layer over the hair**, because hair is taller than a cap. Thirteen small sheets and no rule at run time.
- **Whoever goes up is always at Pepín's left hand**, at our right, away from the corner where the guard stands.
- **The trio and the microphone stay as [hotel-gente.md](hotel-gente.md) and [hotel-piso.md](hotel-piso.md) have them** on the magician's night; he is drawn before the microphone.
- **The conga has the show's own people and their own clothes**, with their instruments on their backs, so that whoever saw them play knows them from behind.
- **The calls are in the large letters for everybody**: they are read in one second, from the side of the eye.
- **Nobody of the staff in this page is laughed at.** The laugh is the trick, the prize and the tablecloth.
