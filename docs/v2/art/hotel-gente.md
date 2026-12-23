# The hotel's people: Evelio and his lantern, Zenaida, Cuco, and the show

![Every drawing beside a player: Evelio by day and with his lantern; Zenaida, her swan and her portrait; Cuco and his chair; the singer and the trio; the couple, the towel and the four guests](boards/hotel_gente_cosas.png)

Row 1: a player; Evelio by day, walking from the front, the side and behind, a hand to his cap, up with it, asking. Row 2: the same with his lantern; the lantern lifted to see a face; the goodbye, twice; at the show, twice. Row 3: Zenaida folds a sheet, folds a towel into a swan, calls down to the beach. Row 4: a wristband on somebody's wrist; the swan; her portrait; Cuco with his list, looking up; his chair with the list on it and without; Cuco off to lunch. Row 5: the singer's six frames, the guitar, the tres, the bongó twice. Row 6: the couple; the one who dances with her towel. Row 7: the four guests dancing alone, facing us, to the side and away.

![Who could be taken for whom, by day, at night and in fog](boards/hotel_gente_quien.png)
![Every face at eight, three and one times, from the front and the side, with three people of the game after them](boards/hotel_gente_caras.png)
![His light on the paving; by the raft, turned to whoever is at its hook, with the lantern up; and among the lounge chairs, at night and at dusk](boards/hotel_gente_farol.png)
![The mark over whoever he has called: seen, out of his sight, crouched; by day and at night](boards/hotel_gente_ojo.png)
![Three half beats of the show, and the magician's night](boards/hotel_gente_show.png)

Whole screens, and the moment each is for (the corners are the game's own captures, so their clock is the capture's):

![Two in the morning: his light has come down to the raft, and the player is in the bush right outside it](boards/hotel_gente_pantalla_farol.png)
![Noon at the foot of the lobby: called two seconds ago, with his longest line and the mark](boards/hotel_gente_pantalla_llamado.png)

An old man in ironed trousers walks all night for a hotel with five palms, asks everybody who they are and takes his cap off to do it. The chambermaid holds a sheet bigger than she is. The boat man counts six boats and a raft. The singer has given this evening four thousand times, and tonight she means it.

Design only: nothing here is in the game yet. Painter: `python3 -I docs/v2/art/painters/hotel_gente.py`, all of it with no arguments or some boards by name, the same bytes every time. It prints whatever breaks the art rules or this page and then returns 1. The stage, its bulbs and its microphone are in [hotel-piso.md](hotel-piso.md); the clothesline, the boats and the thatched umbrella in [hotel-playa.md](hotel-playa.md); the conga, the magician and Evelio with his cup of coffee in [hotel-turno.md](hotel-turno.md).

## The drawings

All the sheets are in `sheets/`. A cell is 48×40 where nothing else is said, and the figure's point (the middle of the cell it stands on) is the cell's pixel **24, 35**: `centered` off, offset (-24, -35). It is the same place in every cell of a sheet, so nothing jumps from one drawing to the next, and `flip_h` needs no correction.

| What | Sheet and cells (x, y of the first; 48 px a column, 40 a row) | Becomes | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- |
| Evelio by day | `hotel_evelio.png`, 672×240: rows 0, 40, 80 are the front, the side, behind | `game/assets/art/characters/hotel/hotel_evelio.png` | columns 0 to 5 the walk (0 is also standing); 6 a hand to his cap; 7 up with it; 8 and 9 asking; 10 and 11 the goodbye; 12 and 13 the show | by row, as people | the side faces right; flip it for the left |
| Evelio with his lantern | the same, rows 120, 160, 200 | the same | the same columns; in 9 the lantern is up | the same | the same |
| The lit glass alone | `hotel_evelio_luz.png`, 672×120: the same columns, rows 0, 40, 80 | `characters/hotel/hotel_evelio_luz.png` | with his | right over him, unshaded, so the night does not dull it | flips with him |
| Zenaida folds a sheet | `hotel_zenaida.png`, 240×160: 0, 0 | `characters/hotel/hotel_zenaida.png` | 5 | by row | never flip |
| Zenaida folds a swan | 0, 40 | the same | 3 | by row | never flip |
| Zenaida calls | 0, 80 to us; 96, 80 to the side | the same | 2 and 2 | by row | the side one faces right |
| Zenaida and the wristband | 0, 120 | the same | 2: open, shut | by row; whoever gets it stands one cell to her right, turned to her | flip if they are on her left |
| Zenaida standing and turning | `sheets/people/hair_zenaida.png`, `outfit_hotel_delantal.png`, 320×128; `data/zenaida.tres` | `game/assets/art/characters/parts/` with their `.tres`; `game/scenes/npc/looks/zenaida.tres` | the body's own | layers 2 and 1 | the body's |
| Zenaida's face | `hotel_zenaida_retrato.png`, 32×32 | `game/assets/art/portraits/zenaida.png` | 1 | in the talk's window | never flip |
| The swan | `hotel_cisne.png`, 16×16 | `game/assets/art/finds/hotel_cisne.png` | 1; its foot is column 8, row 14 | by row | never flip |
| Cuco sitting | `hotel_cuco.png`, 288×160: 0, 0 and 48, 0 his list; 96, 0 looks up; 144, 0 looks up to the side | `characters/hotel/hotel_cuco.png` | 2, 1, 1 | his chair is in the picture; by row; his point is 255, 696, 9 px west of his cell's middle, and there his hat is clear of the thatch | 144, 0 looks right; flip it for the left |
| Cuco on his feet | rows 40, 80, 120: the front, the side, behind | the same | 6, the walk | by row | the side faces right |
| His chair with nobody | `hotel_silla_cuco.png`, 96×40: 0, 0 with the list on the seat; 48, 0 without | `game/assets/art/structures/hotel_silla_cuco.png` | 1 each | by row, at his point | never flip |
| The singer | `hotel_musicos.png`, 288×160: 0, 0 | `characters/hotel/hotel_musicos.png` | 6 | behind the microphone (its row is 3 px lower) | never flip |
| The guitar, the tres, the bongó | 0, 40; 0, 80; 0, 120 | the same | 4 each | by row | never flip |
| The couple | `hotel_pareja.png`, 384×40, cells of **64**×40, point 32, 35, half way between the two | `characters/hotel/hotel_pareja.png` | 6: they sway four, she goes round in two | by row | never flip |
| The one with the towel | `hotel_baile_toalla.png`, 192×40 | `characters/hotel/hotel_baile_toalla.png` | 4 | by row | never flip |
| The four guests alone | `hotel_invitados.png`, 192×480, three rows each (front, side, behind): the lady of the couple 0, the gentleman 120, the one with the towel 240, the burnt one 360 | `characters/hotel/hotel_invitados.png` | 4 | by row | the side faces right |

Nobody here is over 40 px tall, so nobody opens for whoever stands behind.

**The rows that copy them**, for `tools/art/structure_sheets.json`, with the ten sheets in `tools/art/fixes/structures/`. In a scratch copy, `structures.py` gives them back pixel for pixel, and `outline_problems` of `check.py`, with black for `characters/` and `finds/` and the dark tones for `structures/`, refuses none.

```json
{"out": "characters/hotel/hotel_evelio.png", "frame": [672, 240], "outline": "#000000", "frames": [[{"hand": "hotel_evelio.png"}]]},
{"out": "characters/hotel/hotel_evelio_luz.png", "frame": [672, 120], "outline": "#000000", "frames": [[{"hand": "hotel_evelio_luz.png"}]],
 "loose": [{"rows": [0, 119], "colours": ["#df7126", "#fbf236", "#ffedde", "#ffffff"]}]},
{"out": "characters/hotel/hotel_zenaida.png", "frame": [240, 160], "outline": "#000000", "frames": [[{"hand": "hotel_zenaida.png"}]]},
{"out": "characters/hotel/hotel_cuco.png", "frame": [288, 160], "outline": "#000000", "frames": [[{"hand": "hotel_cuco.png"}]],
 "loose": [{"rows": [27, 38], "colours": ["#222034"]}]},
{"out": "characters/hotel/hotel_musicos.png", "frame": [288, 160], "outline": "#000000", "frames": [[{"hand": "hotel_musicos.png"}]]},
{"out": "characters/hotel/hotel_pareja.png", "frame": [384, 40], "outline": "#000000", "frames": [[{"hand": "hotel_pareja.png"}]]},
{"out": "characters/hotel/hotel_baile_toalla.png", "frame": [192, 40], "outline": "#000000", "frames": [[{"hand": "hotel_baile_toalla.png"}]]},
{"out": "characters/hotel/hotel_invitados.png", "frame": [192, 480], "outline": "#000000", "frames": [[{"hand": "hotel_invitados.png"}]]},
{"out": "finds/hotel_cisne.png", "frame": [16, 16], "outline": "#000000", "frames": [[{"hand": "hotel_cisne.png"}]]},
{"out": "structures/hotel_silla_cuco.png", "frame": [96, 40], "outline": "#222034", "frames": [[{"hand": "hotel_silla_cuco.png"}]]}
```

**`characters/hotel/`** is a new folder for whoever at the hotel is painted whole, because `structures/` refuses a black outline; it is shared with [hotel-huesped.md](hotel-huesped.md) and [hotel-turno.md](hotel-turno.md). **`finds/`** is the one [hotel-playa.md](hotel-playa.md) opens. In Cuco's sheet the arms and the legs of the chair he sits on keep the dark tone of furniture (`loose`).

For `tools/art/portraits.json`, with her bust as `tools/art/fixes/portraits/zenaida.png` (tried, the same pixels):

```json
{"id": "zenaida", "hand": "zenaida.png", "size": [32, 32], "outline": "#000000"}
```

**Zenaida is a body like everybody's**, because she is talked to: `hair_zenaida` ("parts") and `outfit_hotel_delantal` ("clothes") go from `docs/v2/art/painters/people_hotel_gente.json` into `tools/art/companions.json`, and their ids into the lists of `tools/art/test_companions.py` and `game/tests/unit/test_look_parts.gd`. **The others are only their sheets.** The rest of that recipe and `gestures_hotel_gente.txt` are what the sheets are painted from and stay in this folder: these arms are nobody else's, and as gestures of the game they would be painted for every look there is.

All of it is our own work on the game's bodies: `characters/hotel/` and `finds/` each have a `License.txt` that says so.

## Evelio

Past sixty, thin and very straight. The hotel's turquoise shirt buttoned to the neck, with a white collar and hem, dark trousers with a crease, black shoes with no sand on them. A flat grey cap, white temples and a grey moustache in two halves with skin between them. Under the cap, white hair combed with water. A ring of keys at his belt that swings to the front and back with each step.

| He | Cells | Time |
| --- | --- | --- |
| walks | 0 to 5 | 0.16 s each: a round of six is a little over two tiles at his 2.2 a second. His keys sound on 1 and on 4 |
| stands at the booth | 0, front | |
| stands by the boats, at (19, 42) | 0, side, flipped: he looks west over the beach. **There the front cells are flipped too**, so the lantern is always at his west, over the sand: at his east it is behind the boats' board | |
| turns to somebody | 6, 7, then 8, on the side they are | 0.12 s, 0.25 s, and 8 for as long as he waits. The seconds run from the first of them |
| does it at night | 6, 7, 9, 8 | the same, with 9 for 0.8 s: the lantern goes up beside his own face to see another. **The light on the ground does not move with it** |
| gives up | 7, 6, then the walk | 0.25 s, 0.12 s |
| says goodbye at the stop | 10 and 11 in turn | 0.3 s each, six times; then 8 until his words go, and he turns round |
| is at the show | 12 and 13 in turn, side | 0.3 s each, the son's half beat: he stands as straight as ever, and one foot and the keys keep time |

By day there is no lantern and he opens the free hand; by night that hand has the lantern, low and clear of his trousers. By the boats the tip of the thatch hides the outer 2 px of it while it hangs, and nothing of it once it is up.

## His light

**A circle of 64 px round his point is what he sees, to the pixel, and what is lit.** Inside the line he sees you; outside it he does not. It is the one light of the hotel that moves and the one with a clear edge.

- **The edge is hard.** The night's dark comes in at once, not over 24 px in three steps as at the other lights.
- **Two flat tones, warmer than the moon and than any lamp near it.** The colour is the game's lamp, (1, 0.82, 0.5); 0.42 of it up to 0.4 of the radius (25.6 px) and 0.27 from there to the edge. No third tone, no fade.
- **It is round his point and not round the lantern**, which hangs some 8 px to one side: turning round does not move the line.
- **It does not flicker**, with reduced flashes or without: he trims the wick every evening, and a line that shakes is no line. Nothing else changes for reduced flashes.
- **On sand** it is a pale gold disc; **on the paving** the slabs come out grey and warm and the kerb stays the whitest thing in it; **on the sea** the water is lit as by day and the line is as clear; **on the raft and on things** it falls the same, and cuts them where it ends. **On the pool**, that has light of its own, only the warmth is seen.
- **From six in the evening to six in the morning**, the hours he carries it. At dusk and at dawn, with nothing dark round it, the same two tones over the hour's own tint are enough to read the line. It is not multiplied by the dark, as the house lamps are, or it would be missing for its first hour.
- **While he stands at the show he sees 96 px, and the circle is 96 px**, from the frame in which he stops to the one in which he goes. The stage's own lights are soft and stay where they are. Where the hard line crosses them, the line is the one that counts.
- **By day he sees 94 px (5.9 tiles: the west lounge chairs, at 6 from the paving, are not his) and nothing is drawn.** It is fair: the whole beach is in sight and he is on it in turquoise, he never leaves the paving, his keys are heard at 160 px, and when he sees somebody he takes his cap off, asks, and gives them six seconds. A circle by day would turn a gentleman into a trap.

## The mark over whoever he has called

It is the game's own and nothing of it changes: `eye_open_plate.png` (11×7) and the bar that shares its last row, 11×9 in all, drawn by `scripts/ui/body_marks.gd`, centred over the body, its last row 3 px over the drawn head. The nine cells fill from the left: cream up to half, orange from half, alert red from three quarters.

**When he does not see them** only the eye changes: the plate is still 11×7 in #222034 over the same bar, and on it are the seven cream pixels of the game's closed eye (`EYE_PIXELS`), their 5×3 at 3, 2. The outline of the mark never changes. That is the one thing the game does not draw today. It never blinks. A crouched head is lower, and the mark comes down with it.

## Zenaida

Fifty, with copper curls out of a bottle, a finger of grey at the parting, two turquoise clothespins in them, gold earrings, the hotel's shirt and a white apron with a coral hem.

| She | Cells | Time |
| --- | --- | --- |
| folds a sheet | row 0: 0, 1, 2, 3, 4 | 1 s, 0.3, 0.3, 0.4, 0.8. In the last she shuts her eyes: it smells clean |
| folds a towel, every third time | row 1: 0, 1, 2 | 0.4, 0.6, 1.6 |
| calls down to the beach, when the raft is off its hook and nobody has talked to her | row 2, on the side the player is | 0.3 s each, in turn, for as long as her words are up |
| puts a wristband on somebody | row 3: 0, 1 | 0.5, 0.7 |
| talks | her body, turned to them; her face in the window | |

**Where she stands**: (20, 15), clear of the roof of the ranchón, with bare sand round her. Nothing opens for her and nothing covers her sheet.

**The sheet** is 40 px wide and 23 high and she is 20 and 30: her hair, her fingers and her toes are all there is of her. It needs 21 clear px on each side of her point. The smaller ones hang from under her chin, so her whole face is over them.

**The swan** is 14 px square. She shows it beside her, its neck clear of her face. When she gives it, it stands on the sand between the two of them for 1.5 s, at the player's feet, and then it is a cloth in the pack.

**Her portrait** is the talk's, 32×32, as the lieutenant's: the smile, with the mouth shut, of somebody who has known you for an hour.

## Cuco

Stout and unhurried: the hotel's shirt with the coral cuffs, white shorts, a straw hat with the hotel's band, frayed at the crown, and a blue ballpoint in the band. He sits on a white plastic chair with one leg a little bent, as in every hotel in the world: its two arms and its front legs stand out on both sides of him, and its slatted back is seen when he is not there. **The chair is part of the place**: it is there day and night, and nobody can take it.

| He | Cells | Time |
| --- | --- | --- |
| counts | 0, 0 and 48, 0 in turn | 1.2 s each: a finger goes down the list |
| looks at whoever pressed | 96, 0 if they are within 8 px of his column; 144, 0 or its flip if not | the 10 s |
| goes to lunch, and at nine | the walk, 0.16 s a frame, 32 px a second; behind him the chair, with the list on the seat from twelve to two and bare from nine to nine | |

**His way along the shore.** He gets up from 255, 696, steps down to row 44 and goes west along it with the side cells flipped, over the sand of the landing, to (11, 44), and from there on he is not drawn. All of it is free sand. At two and at nine in the morning he is in his chair, with no walk back.

## The show

Half a beat of the game's son (`tools/audio/score/song_son.json`, 100 beats a minute) is 0.3 s, and that is one frame for everybody. All of them count from the second the show began, so the hands fall on the beat.

| Who | Point | Loop |
| --- | --- | --- |
| The singer: pink hair put up high with a gardenia, silver sequins, a red belt | 390, 360 | 1.8 s: her free hand goes out, up, stays up with her eyes shut, and comes home. The other is on the microphone at 400, 363 |
| The guitar: slicked black hair, tinted glasses, a thin moustache | 377, 342 | 1.2 s |
| The tres: a cream Panama with a brown band, grey hair, a short grey beard on both sides of his chin | 426, 342 | 1.2 s |
| The bongó: bald, a little black hair over the ears, seated, smiling at his hands | 411, 355 | 1.2 s: one hand, the other, one hand, and both with his eyes shut |
| The couple: she in orange with short silver hair and gold drops in her ears, he with a ginger moustache, a white hat, a pink shirt, and white socks in his sandals. Their hands meet at the height of the chin, half way between the two faces, and while they sway each has a hand on the other's back | 366, 382 | 1.8 s |
| The one with the towel: a rubber bathing cap as tight as her own head, with a ribbed edge, one pink flower over the ear (from behind one sees the half of it) and its strap under the chin. She faces us with it stretched behind her, a corner in each hand, one hand up and then the other: she began by drying her back | 414, 382 | 1.2 s |
| The one who is a second behind: burnt to a crisp but for where his sunglasses, that he has now up on his hair, and his undershirt were | 440, 380 | 1.2 s, the front row of his four, **two frames after everybody**: always on the wrong foot |
| Evelio | 312, 392, side | 0.6 s |

The trio wear one cut of shirt in three turquoises: they were bought the same day and washed in three houses. The three are told apart as staff from a distance and as three men from near.

**Nobody stands on the paving.** The stage is theirs, and the dancers are on the sand between it and the walk (row 23), clear of the rim of the pool and of the guard's road. They are drawn and nothing else: no body, no cell taken, no prompt, and a player walks through them by row. With the conga, all eight walk ([hotel-turno.md](hotel-turno.md)).

**On the magician's night** the stage is his and there is no singer. The trio plays from the sand at both sides: the guitar at 354, 364, the tres at 444, 350, the bongó at 462, 352. Three guests have their backs to us and watch him, she at 440, 382, he at 456, 383, the one with the towel, without it, at 472, 382: the rows from behind of `hotel_invitados.png`. Any farther west and her hair is over whoever disappears and over the stain on the cloth. The burnt one has not noticed that the music changed: he dances on with his back to the magician, at 374, 383.

## Words and prompts

How many px over their point the tail of what they say ends, hats and lifted hands counted:

| Evelio | Evelio at the stop, waving | Zenaida | Cuco sitting | Cuco on his feet | The singer |
| --- | --- | --- | --- | --- | --- |
| 27 | 33 | 28 | 25 | 28 | 66, over the string of bulbs ([hotel-piso.md](hotel-piso.md)) |

**The prompt over Evelio while he asks goes under him**: "[E] Decirle la verdad", a plain press with no ring, its top 8 px under his point, for whoever is within the reach of a press (24 px). Over him are his words. Zenaida's and Cuco's stand where their words would, 28 and 25 px over the point, and give way to them.

**Shadows** are the game's own: `shadow_12x7` (`DropShadow.LARGE`) under everybody, its middle 1.5 px under the point, as `player_look.tscn` has it; `shadow_23x5` (`LYING`) at the same place under Cuco's chair, full or empty; under the couple a new one, its middle 3 px under their point; none for the lantern, the keys, the swan or the towel. The new one is a row of `tools/art/fx.json`, with no file to copy: `{"name": "shadow_30x6", "folder": "shadows", "kind": "shadow", "size": [30, 6], "colour": "#000000", "alpha": 78}`.

## Easy to undo by mistake

- **Evelio's cap comes off.** With a hand to it he salutes, and then he is the police. Bareheaded, he is a gentleman who asks. He holds it to his belly with its crown to us, and asks with the other hand open beside his chin and sand all round it: seen edge on, the cap is a grey bar, and with a hand behind it a pistol.
- **White eyes never touch another light shape.** On dark skin the two run together into one white grin, and that is the mask of an old racist caricature; on burnt skin they are a skull or a clown. Whoever has something under the nose or round the eyes (Evelio, Cuco, the singer, the tres, the bongó, and three of the guests) has the eyes one row higher than the body's, with their pupils and at the size of everybody's, and between them and anything light there is a full row of skin. A grey moustache or beard is in two halves, with skin down the middle. Nobody shows teeth: a smile is 2 px of a darker tone of the same skin, and a mouth that sings is dark brown. No red lips and no red cheeks, on Zenaida's portrait either. The painter refuses a sheet in which an eye touches anything light.
- **Zenaida's sheets and her swan stay clear of the face behind them**, for the same reason. **The towel that dances is behind its lady**: before her, in her two hands, it is an animal or a picnic cooler.
- **The lantern is held away and low, and his other side is the keys.** Together at the same hip they are one yellow lump.
- **The edge of his light is hard and nobody else's is.** Any softening, or a hard edge on another lamp, and the player cannot tell how far he sees.
- **The stage's light falls outside his circle too.** That is right: lit is not seen.
- **Zenaida's hair is copper with grey in the parting.** Dark curls with a turquoise band are the lifeguard's.
- **The clothespins are vertical and only two.** Lying down they are hair clips.
- **Cuco's ballpoint is in his hat and his finger is on the list.** With a pen in his hand too, he has two.
- **The bent leg of the chair**, and its white arms at both sides of him. With straight legs it is a chair out of a catalogue; without the arms he is squatting behind a bush.
- **The bongosero has no beard.** A black one hides the eyes he shuts on the last beat and the smile under them.
- **The hat of the tres is cream, his band brown.** A black hat with a white band over a dark face is a costume, and not his.
- **The mouth of the singer is open in four of the six frames**, widest with her eyes shut, and shut before and after: she breathes.
- **The burnt one's marks are the shape of a pair of sunglasses and of an undershirt, and no more**: two lenses and their bridge, and from the side the flank and the strap over the shoulder. A pale patch down to the mouth is a muzzle. Round the whites of his eyes the pale is a tan (`#d9a066`), not a cream. He is the one who enjoys himself most: nobody laughs at him.
- **No arm crosses a face.** The couple's hands are under the hats' brims and at the chin, and as she goes round he has stepped 3 px back, with sand between his nose and the arm that is up; a fist that dances from the side is under the chin; Evelio's arm, from the side, goes up before his face with sand between the two, to the tip of the cap's peak; Zenaida's hand, when she calls, is before her mouth and leaves the eye.
- **From the side Zenaida's hair stops at her temple**, and four px of forehead and a whole eye are before it. Forward of that, she is an orange ball on a neck.
- **Cuco's arm from the side has black only at its back and under the hand.** With a line all round it is a hole in his shirt.
- **The bathing cap is no wider than the head.** Wider, or with dots, it is a mushroom.
- **No guest has the hotel's turquoise on**, but the towel. That is how staff are told from guests at a glance.

## What the code has to give

- **A light with a clear edge in `NightDarkness`.** Today `edge_px` is one for all. His glint is (x, y, -64), and at the show (x, y, -96): the sign says that the edge is hard. `screen_lights` skips today whatever has a radius of 0 or less, so there the test and the growing of the view take `absf(light.z)`, 0 alone is skipped, and what it packs keeps the sign. `shade_at` and the shader take the absolute value for the radius, and an edge of 0 where it is negative. It counts as one of the 32.
- **A `PointLight2D` of his own**: a texture of 128×128 with the two flat tones (1 and 0.64), nearest filter, colour (1, 0.82, 0.5), energy 0.42 at every hour he carries it; a second texture of 192×192 for the show, not the first one scaled. The night's three-ring lamp texture has a soft edge and will not do.
- **One number for both.** The radius that is drawn is the one the host sees with (4 tiles, and 6 at the show), read from the same data.
- **Evelio as one sprite and the glass over it**, by the clock, with the four cells of asking set off by the call, and flipped to the west at (19, 42) also when he faces the front. Of this page, only Zenaida is an `NpcBody`.
- **Zenaida's body hidden while a cell of her sheet is up**: the sheet when nobody is within 2 tiles, her body, turned, when somebody is.
- **The closed eye on the open eye's plate, with its bar**, in `body_marks.gd`, and a share of the seconds in place of the patrol's fraction.
- **A height for the words of each speaker** (`CallWindows.DEFAULT_TOP_Y` is 16 px, which is their mouths) **and a side for a prompt** (under, for Evelio).
- **The written sound "Llaves"** in the sound bank. The window of written sounds has an arrow to the left or to the right and none to the north or the south: from right above, the word has none.

## What of the spec it answers

| It asks | Where |
| --- | --- |
| "Evelio with his keys and his lantern, from the front, the back and the side" | Rows 1 and 2 of the first board |
| "Zenaida folding a sheet"; "her figure and portrait" | Rows 3 and 4 |
| "Cuco sitting and walking" | Row 4 |
| "the singer, the trio and four guests who dance" | Rows 5 to 7 and [the show](boards/hotel_gente_show.png) |
| "The lantern lights a circle as wide as he sees by night, seen as a light on the ground and told from the moon's" | [His light](boards/hotel_gente_farol.png) and [the first screen](boards/hotel_gente_pantalla_farol.png) |
| "a mark SHALL stand over that player [...] the open eye the patrol's light uses, with its bar" | [The mark](boards/hotel_gente_ojo.png) and [the second screen](boards/hotel_gente_pantalla_llamado.png) |
| "told from what stands beside it at 640×360, by day, at dusk and at night" | [Who is who](boards/hotel_gente_quien.png) and both screens |

## Decided here

- **The eleven are new from head to foot.** Counted from the front, standing, pixel by pixel over the whole cell of 32×32 (another colour, or drawn in one and not in the other), against the 61 looks that the game and the rest of v2 have as files, and against Yusimí and El Gran Pepín. The rule asks 60.

  | | Nearest of the game and of v2 | Nearest of the eleven |
  | --- | --- | --- |
  | Evelio | Yusimí, 199; the raft groom, 218 | the tres, 161 |
  | Zenaida | Fefa, 274 | the bongó, 306 |
  | Cuco | Tomás, 252 | the bongó, 284 |
  | The singer | the raft bride, 265 | the bongó, 284 |
  | The guitar | Tito, 194 | the couple, he, 229 |
  | The tres | the raft groom, 192 | Evelio, 161 |
  | The bongó | the smugglers, 189 | the towel, 200 |
  | The couple, she | Yoyo, 252 | Evelio, 291 |
  | The couple, he | Alfredo, 197 | the guitar, 229 |
  | The towel | the smugglers, 222 | the bongó, 200 |
  | The burnt one | the old rafter, 276 | Evelio, 268 |

- **Staff wear turquoise with a white collar.** The lifeguard is the other way round, white over turquoise, because he is looked at against the sky.
- **Evelio's lantern is turquoise enamel**, because it is the hotel's. El amarillo's is red metal.
- **The trio is a guitar, a tres and a bongó**, with no maracas: a player who has them is the fourth.
- **The burnt guest's skin is of no player's ramp**, so he is a sheet and never a look.
- **Zenaida has a portrait** because she is the one of the hotel who is talked to and not only heard.
