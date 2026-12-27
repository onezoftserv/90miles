# The hotel's beach, and everything one can lay a hand on

![Every drawing beside a person: what can be taken and the place it leaves, the eight chairs bare and with their towel, what gives shade or water, the clothesline with somebody behind it, the signs, the boats; and some of them at dusk, at night and in fog](boards/hotel_playa_cosas.png)

Row 1: the folded umbrella, the air mattress, the detergent jug, the swept leaves, the nails, the little table with the lighter and without it; then the three empty places. Rows 2 and 3: the eight chairs in the map's order, each bare and with its towel. Row 4: the thatched umbrella with somebody crouched in its shade, two players asleep on their chairs, the lifeguard's chair in use and off duty, the tap dry and running. Row 5: the clothesline's three frames, the first with a towel that a player has hung, the others with somebody behind each sheet; the hook with the raft's rope and swinging empty. Row 6: the boats' board, the sea's hours, the program, the buffet, the doors; the raft's number. Row 7: the six boats. Row 8: at dusk, at night, in fog.

![The row of chairs whole, and under it with two poles and two towels gone: by day, at dusk and at night](boards/hotel_playa_tumbonas.png)
![Six pedal boats and a raft: hooked at the left, free at the right; under them the raft's bed at night](boards/hotel_playa_botes.png)
![The clothesline in its place: by day; by night with the mark of an errand over its two free pegs; and with the towel hung](boards/hotel_playa_tendedera.png)

Whole screens, and the moment each is for:

![Half past three at night, just landed at (10,42)](boards/hotel_playa_pantalla_noche.png)
![By day: a hand on the hook while the man of the boats looks](boards/hotel_playa_pantalla_dia.png)

At night the raft, its number and its hook are on the first screen a player sees, but outside the 38 px they see well: the number is 155 px away. Under the dark one can tell a row of numbers and, at the end of it, something that is no boat. From the raft's own place number, rope and hook are all inside the 38 px. By day the whole row is in sight from the landing.

Painter: `python3 -I docs/v2/art/painters/hotel_playa.py`. With `sheets` or a board's name it paints only that. It prints whatever breaks the art rules and then returns 1. The chairs' board and the screens show what the other painters of the hotel draw, so they are painted last.

## The drawings

"Place" is the middle of the island's cell, where the picture's node stands and the row it is sorted by. "Top left" is counted from there; "offset" is the same said as `DecorLook.offset`. Nothing here is ever flipped: the light comes from the top left.

| What | Sheet and cell (x, y, w, h) | Becomes | Top left; offset | Frames | Over and under |
| --- | --- | --- | --- | --- | --- |
| Looks of pick-ups: umbrella, mattress, jug, leaves, nails, lighter | `hotel_cosas.png`, 216×44, cells of 36×44 at x 0, 36, 72, 108, 144, 180 | `finds/hotel_cosas.png` | (-18, -38) | 1 | sorted as every pick-up, with no shadow. The nails and the lighter go over the shed and the table of their own cell |
| The two towels of whoever lies on a chair | `hotel_rollo.png`, 23×18 | `finds/hotel_rollo.png` | (-4, -21) from the chair's | 1 | right over whoever lies there; only while they do |
| The empty places: umbrella, mattress, jug | `hotel_huecos.png`, 108×20, cells of 36×20 at x 0, 36, 72 | `decals/hotel_huecos.png` | (-18, -10); (0, 2), flat | 1 | on the ground, under every shadow. **Always there**, under the thing too |
| The lounge chairs | `hotel_tumbona.png`, 336×34, eight cells of 42×34 | `structures/hotel_tumbona.png` | (-15, -28); (6, 6) | 1 | sorted; shadow `shadow_30x11` with its middle at (6, 1) |
| Their towels | `hotel_toalla.png`, 336×34, the same cells | `finds/hotel_toalla.png` | (-15, -28) | 1 | right over the chair of the same cell |
| Thatched umbrella: pole, roof | `hotel_guano.png`, 84×45: 0, 0, 42, 45 and 42, 0, 42, 45 | `structures/hotel_guano.png` | (-17, -43); (4, 2), both | 1 | the pole sorted 1 px north of its cell's middle, or it is drawn over the face of whoever stands right there; the roof at z 1, over everybody. Shadow `shadow_34x12` (`y-la-balsa.md`) with its middle at (5, 2) |
| The little table with a dish of sand | `hotel_mesita.png`, 20×22 | `structures/hotel_mesita.png` | (-8, -27); (2, -5) | 1 | sorted; it stays when the lighter goes |
| The pedal boats, 1 to 6 | `hotel_bicis.png`, 168×264, cells of 56×44: number n at row n − 1, a frame a column | `structures/hotel_bicis.png` | (-24, -32); (4, 12) | 3, 0.6 s each | sorted. The post and the rope are part of the picture |
| Number seven's plate | `hotel_siete.png`, 96×64, the raft's own cell | `structures/hotel_siete.png` | the corner of the raft's picture | 1 | a child of the raft's look, so at the raft's own z (-2), after it and under everybody |
| The hook | `hotel_gancho.png`, 120×36, cells of 30×36: 0 with the raft's rope, 1 to 3 empty | `structures/hotel_gancho.png` | (-20, -31); (-5, 5), on cell (20,45) | 1 hooked; empty 1, 2, 1, 3 at 0.4 s each | sorted |
| The clothesline | `hotel_tendedera.png`, 216×52, cells of 72×52 | `structures/hotel_tendedera.png` | (-12, -46); (24, 6), from cell (24,14) | 3: 0, 1, 2, 1 at 0.45 s each | sorted; shadow `shadow_64x12` with its middle at (24, -1) |
| A towel that a player has hung on it | `hotel_toalla_tendida.png`, 11×19 | `finds/hotel_toalla_tendida.png` | (0, -34), from cell (26,14) | 1 | right over the clothesline |
| The tap | `hotel_pila.png`, 72×32, cells of 24×32: 0 dry, 1 and 2 running | `structures/hotel_pila.png` | (-24, -31); (-12, 1) | 1 dry; running 2 at 0.15 s each | sorted |
| The lifeguard's chair: in use, off duty | `hotel_silla.png`, 52×48: 0, 0, 26, 48 and 26, 0, 26, 48 | `structures/hotel_silla.png` | (-13, -43); (0, 5) | 1 | sorted; shadow `shadow_23x5` with its middle at (0, 3) |
| The signs: boats, sea, program, buffet, doors | `hotel_carteles.png`, 160×38, cells of 32×38 at x 0, 32, 64, 96, 128 | `structures/hotel_carteles.png` | (-16, -38), as `StructureLook` stands every sign; the boats' board (-8, -38); (8, 0) | 1 | sorted; the game's own shadow under a sign (`shadow_6x3`, 3 px up), and under the boats' board `shadow_23x5` with its middle at (8, -2) |

**Over 40 px tall**, so they open round whoever stands behind (`game/scenes/art/see_through.gd`): the thatched roof, the boats, the clothesline and the lifeguard's chair. The signs are 38 px and stay whole.

**The rows that copy them**, for `tools/art/structure_sheets.json`, with the fifteen sheets in `tools/art/fixes/structures/`. Tried in a scratch copy: `structures.py` gives every pixel back the same, and the outline rule of `check.py`, with `finds` as an actors' folder, refuses none.

```json
{"out": "finds/hotel_cosas.png", "frame": [216, 44], "outline": "#000000", "frames": [[{"hand": "hotel_cosas.png"}]],
 "loose": [{"rows": [40, 41], "colours": ["#c08a5a", "#e6bf88", "#efcf9c", "#fae8c4"]}]},
{"out": "decals/hotel_huecos.png", "frame": [108, 20], "frames": [[{"hand": "hotel_huecos.png"}]],
 "loose": [{"rows": [2, 17], "colours": ["#c08a5a", "#e6bf88", "#f6dcb4", "#fae8c4", "#ffffff"]}]},
{"out": "structures/hotel_tumbona.png", "frame": [336, 34], "frames": [[{"hand": "hotel_tumbona.png"}]]},
{"out": "finds/hotel_toalla.png", "frame": [336, 34], "outline": "#000000", "frames": [[{"hand": "hotel_toalla.png"}]],
 "loose": [{"rows": [13, 14], "colours": ["#45283c"]}]},
{"out": "finds/hotel_rollo.png", "frame": [23, 18], "outline": "#000000", "frames": [[{"hand": "hotel_rollo.png"}]]},
{"out": "structures/hotel_guano.png", "frame": [84, 45], "frames": [[{"hand": "hotel_guano.png"}]],
 "loose": [{"rows": [43, 44], "colours": ["#c08a5a", "#e6bf88", "#efcf9c", "#fae8c4"]}]},
{"out": "structures/hotel_mesita.png", "frame": [20, 22], "frames": [[{"hand": "hotel_mesita.png"}]]},
{"out": "structures/hotel_bicis.png", "frame": [168, 264], "frames": [[{"hand": "hotel_bicis.png"}]],
 "loose": [{"rows": [29, 37], "colours": ["#2fa9c4", "#847e87", "#8be8e0", "#8fe0f0", "#ffffff"]},
           {"rows": [73, 81], "colours": ["#2fa9c4", "#847e87", "#8be8e0", "#8fe0f0", "#ffffff"]},
           {"rows": [117, 125], "colours": ["#2fa9c4", "#847e87", "#8be8e0", "#8fe0f0", "#ffffff"]},
           {"rows": [161, 169], "colours": ["#2fa9c4", "#847e87", "#8be8e0", "#8fe0f0", "#ffffff"]},
           {"rows": [205, 213], "colours": ["#2fa9c4", "#847e87", "#8be8e0", "#8fe0f0", "#ffffff"]},
           {"rows": [249, 257], "colours": ["#2fa9c4", "#847e87", "#8be8e0", "#8fe0f0", "#ffffff"]}]},
{"out": "structures/hotel_siete.png", "frame": [96, 64], "frames": [[{"hand": "hotel_siete.png"}]]},
{"out": "structures/hotel_gancho.png", "frame": [120, 36], "frames": [[{"hand": "hotel_gancho.png"}]],
 "loose": [{"rows": [24, 35], "colours": ["#2fa9c4", "#847e87", "#ffffff"]}]},
{"out": "structures/hotel_tendedera.png", "frame": [216, 52], "frames": [[{"hand": "hotel_tendedera.png"}]],
 "loose": [{"rows": [11, 14], "colours": ["#8f563b", "#c08a5a", "#d9a066"]}]},
{"out": "finds/hotel_toalla_tendida.png", "frame": [11, 19], "outline": "#000000",
 "frames": [[{"hand": "hotel_toalla_tendida.png"}]], "loose": [{"rows": [0, 0], "colours": ["#8f563b", "#d9a066"]}]},
{"out": "structures/hotel_pila.png", "frame": [72, 32], "frames": [[{"hand": "hotel_pila.png"}]],
 "loose": [{"rows": [27, 31], "colours": ["#e6bf88"]}]},
{"out": "structures/hotel_silla.png", "frame": [52, 48], "frames": [[{"hand": "hotel_silla.png"}]]},
{"out": "structures/hotel_carteles.png", "frame": [160, 38], "frames": [[{"hand": "hotel_carteles.png"}]]}
```

**`game/assets/art/finds/`** is a new folder, with its `License.txt` (own work), for what can be taken, carried, worn or served and is bigger than an icon. It has a **black** outline, as an item has; everything that stays has a structure's dark blue or brown, because `check.py` refuses black in `structures/`. So that the black edge is checked there too, the change adds `finds` to `ACTOR_DIRS` and `OUTLINE_DIRS` of `tools/art/check.py`, to `ACTOR_FOLDERS` of `game/tests/helpers/art_checks.gd` and to `OUTLINE_DIRS` of `game/tests/unit/test_art_tracked.gd`. That last file has the loose parts too, in `LOOSE`, their rows counted in one cell: the six rows of the boats are one there, 29 to 37.

## What can be taken

| Look | Glyph and cells | Its item | Its empty place |
| --- | --- | --- | --- |
| Umbrella folded round its pole | `w`, eight, one at the west of each chair | driftwood | a hole with two raked rings round it |
| Air mattress | `u` (10,19) (10,22) | inner tube | the dry patch it kept |
| Detergent jug | `j` (28,15) (29,15) | plastic jug | a wet ring and three drops of suds |
| Swept leaves | `h` (13,40) (14,40) | dry grass | clean sand |
| A tin of nails | `n` (17,38) | nails | the shelf of the shed without it |
| The lighter | `l` (13,35) | lighter | its table, with the dish of sand |
| The towel | seven of the `L` | towel | the chair |

The curtain cord and the mirror hang on the bungalows ([hotel-casas.md](hotel-casas.md)). The aloe is the game's own.

- **Folded and open are never confused.** The beach umbrella is a bundle of white and turquoise stripes 10 px wide; the thatched one is 42 px of palm leaf. The pole is a piece of driftwood, knots and all: the bare 12 px of it are what the player takes it for.
- **Which are left is told by standing or lying**: a striped bundle with a coral tie, or a ring on the ground.
- **The jugs stand 7 px up and 3 to the east of the middle of their cell, and the tap 12 px to the west of its own and 6 px up**, or the ranchón's roof covers them. The tin stands on the shed's shelf. The little table stands 6 px up, so that sand is seen between its feet and the chair before it. All of it is already in the cells and offsets above.

## The chairs and their towels

All eight lie the same way, foot to the west, back raised to the east. In the map's order, from the top and from left to right:

| | Cell | The towel | On the chair, or by it |
| --- | --- | --- | --- |
| 0 | (13,27) | white with two bands | a paperback |
| 1 | (17,27) | folded | |
| 2 | (13,30) | broad stripes: Doreen's, never taken | Doreen |
| 3 | (17,30) | broad stripes | sunglasses |
| 4 | (13,33) | turquoise, thrown over the back with two red pegs | |
| 5 | (17,33) | turquoise with a white line | red flip-flops under it |
| 6 | (13,36) | two bands, crooked | |
| 7 | (17,36) | folded | a straw bag against its back; the chair has a strap missing |

**What lies on a chair stays there when its towel goes.** What the towel would cover is on both sheets, so the towel is laid over the chair and nothing else moves. The bag, the glasses, the flip-flops and the paperback cannot be taken: nothing offers them.

**Whoever lies on one** (only on a chair whose towel is gone) is drawn in the third cell of row 3 of their sheet (64, 96, 32, 32), the game's `Pose.DEAD`: eyes shut, head to the east on the raised back. In that cell the head is cut flat under the mouth and stands 2 px apart from the shirt, so **`hotel_rollo.png` always goes over it**, one picture with two towels of the hotel's: one rolled under the head, whose ends rise round the jaw and whose edge lies on the jaw's own line, so that the face is seen to be round, and one spread on the chest and down the side of the chair. They close both cuts, and nobody takes whoever sleeps for dead. It suits every head a player can have, with the hotel's cap on or without. The least clear is brown hair on the darkest skin: the game's cell has no line there between the two, a higher roll hides the eyes, and what says asleep is the towels. Legs, feet and head stay in sight.

Their own place is (5, -11) from the chair's (`LIE_AT`), so their cell's top left is at (-11, -38) and that of the towels at (-4, -21), which is (7, 17) of the cell; the roll goes 3 px under it. They go right over the chair, over what lies on it too, and lie still: the 11 px are a lift of the picture, and the row they are sorted by is the chair's. A body that stood at that place would be drawn under its own chair. Doreen has her own drawing for the same chair ([hotel-huesped.md](hotel-huesped.md)).

**The lifeguard's seat** is 21 px over the chair's place, on its middle column (`SEAT_AT`, 0, -21). While Yordan is up there the chair is cell 0. When he is down, and from six to six, it is cell 1: he keeps his place with a towel, like everybody else.

## The boats, and number seven

Each lies with its bow at the edge of the sand, tied to a post by a white rope with a turquoise strand, and a round plate at the bow: coral number on white. Two seats, the pedals before them, the paddle box behind. Number 2 has a swan's head. Frame 1 is a pixel higher and in frame 2 the light on the water opens. Number n begins with frame (n − 1) mod 3, so that they do not nod together. The tide leaves the water of a cell where something stands: when it is out each boat floats in a notch of its own, a cell wide, between two teeth of wet sand, with its post on the dry; when it is in the shore is nearly straight, as on the boards.

**The raft wears the same plate and hangs by the same rope.** The plate goes in its own cell at (77, 35), on the end of the last beam, and suits its three states (`raft.png`, one cell of 96×64 each). The hook's post is on cell (20,45), at the east end of the bed; the raft lies on rows 45 to 47, its picture's top left at (228, 701) of the island: `RaftBed` lays it there because the layout names `amarre`, (17, 44), in its `poi_cells`, and a named cell stays clear. One row higher it would lie over the umbrella's foot.

| | The plate | The hook |
| --- | --- | --- |
| `hotel:balsa` not set and the landing raft there | shown | frame 0 |
| Set, or no raft there | gone | 1, 2, 1, 3, always |

## The signs

White boards framed in turquoise, on white posts. Told apart by their shape first and one picture after:

| Glyph | Look | Shape | Picture |
| --- | --- | --- | --- |
| `v` | `hotel_botes` | low and wide | a swan boat; under it seven plates on hooks, the last a slice of a branch |
| `E` | `hotel_mar` | its lower edge is waves | a clock at six, and half a sun that goes into the water |
| `Q` | `hotel_programa` | tall, on two legs, a coral band on top | five lines with a small picture each; the last is the moon |
| `Y` | `hotel_bufe` | the lid of a serving dish, wider than the small board under it, on two legs | a fork with one pea on it, and a knife |
| `V` | `hotel_puerta` | the card one hangs on a doorknob | a door, crossed out in coral |

- **The boats' board is on (20,43)**, between number six and number seven, and drawn 8 px further east than its cell's middle: on the middle it covers Evelio's lantern when he calls somebody at the raft from (19,42). A sign's look has no offset, so this one is no entry of `sign_looks`: the sign on `v` has an empty `look`, and its cell hangs an upright `DecorLook`, `hotel_botes`, with `offset` (8, 0), `foot` `shadow_23x5` at (8, -2) and `carries_words`, as the arch and the stop do. The other four are entries of `sign_looks`.
- **The buffet's is on (29,17)**, in the gap between the ranchón and the main building, with nothing over it. The gap is 17 px and so is the lid with its line: no wider.

## The clothesline and the tap

A white sheet, a narrow turquoise one, and between them a swan made of a towel, the same as Zenaida's: it sits on the line as if it had landed there, and the end of its towel hangs under it. Then two pegs that hold nothing. The hems are 5 or 6 px over the ground. Whoever stands 3 to 6 px behind the white sheet shows only their legs under the hem, or their feet; from 7 px back the line opens round them like any tall picture.

**The two free pegs are where "¿Me tiendes una toalla?" ends** (`doblando-turno`). A towel hung there is a pick-up on (26,14), the cell that asks for it, with `hotel_toalla_tendida.png` for its picture whichever chair it came from; its own pegs are in it. It hangs still while the sheets sway, everybody sees it, and it can be taken as any other: then the pegs are free again. However many are hung, they lie on that one cell and one is seen. The errand's mark has its tip at (5, -37) from the middle of that cell, over the pegs and clear of the swan. Over the tap it is at (-12, -34) from the middle of (23,15), because the tap stands west of it.

**The tap** is a deep white basin, open to whoever comes, white enamel inside too, with a pipe out of its far wall, a spout and a handle over it. Dry, one sees the drain in its floor, a drop hangs under the spout and the sand at its foot is wet. It runs while somebody drinks or fills something at it, and for the length of its written sound. Through the errand "Cerrar la pila" it is the dry cell: the drop under the spout is what Evelio hears. Shutting it changes nothing that is seen, and the sound of the handle and the mark that goes away tell that it is done.

## What the code has to give

- **A glyph with several pictures.** `k` has six, `L` eight, and so have the towels of the `L`. A look for a decor, and for a pick-up, that holds a list and takes from it in the map's order: from the top, then from the left. The list is typed `Array[Resource]`: a script that exports an array of its own class stays in memory, and every import ends with "1 resources still in use at exit". The clothesline is one picture for four cells: it hangs on (24,14) and the other three `C` draw nothing.
- **A pick-up's `look`** drawn at the top left of the table and not centred as an icon is. A look with no name of its own (the leaves, the nails, the lighter) leaves the item's.
- **A pick-up with a picture of its own has no shadow and no raise.** `WorldItemLook` lays an 8×4 shadow under every icon and lifts it 3 px: under a look it would be a blot on the shed's shelf, on a chair or under the little table. What one needs on the ground (the sand round a pole, the wet ring of a jug) is in the picture or in its empty place.
- **A look opens only its own drawing.** `SeeThrough.finds_behind` cuts a hole as big as the pick-up's sprite, and the cells are 36×44: cut whole, the umbrella at (16,36) would keep half the shed see-through all day, and the jugs a third of the ranchón's roof. So `WorldItem` gets a `picture_rect`: with a look, the box of its drawn pixels (`Image.get_used_rect` of its cell, moved by the look's top left); with none, an empty `Rect2`, and it goes on as today. The boxes round the place (x, y, w, h): umbrella -5, -33, 10, 37; mattress -18, -11, 30, 15; jug -2, -20, 11, 17; leaves -9, -7, 18, 11; nails -6, -22, 11, 10; lighter 4, -24, 6, 9; a towel at most -9, -23, 29, 25; the hung one 0, -34, 11, 19. The signs need the same, `IslandSign.picture_rect`: whole, the buffet's cuts the edge of the main building ([hotel-casas.md](hotel-casas.md)).
- **The thatched umbrella is the small scene of several pictures** of [hotel-casas.md](hotel-casas.md), hung on each `U`: the pole at (0, -1) with offset (-17, -42), its shadow inside it, and the roof at (0, 0), offset (-17, -43), z 1, with `SeeThrough.over`.
- **Two orders inside one row**: chair, then towel, or whoever lies there and their two towels; table, then lighter; shed, then nails; clothesline, then the hung towel.
- **The plate and the hook** follow the state of the table above, on every peer. Neither the hook nor the lifeguard's chair has a letter on the map: `HotelView` lays them, at the cells of the tables.
- **The pose of whoever lies on a chair**: that one cell, still, with the two towels over it and nothing of what hangs over a dead or fallen body.
- **The arrow post on (18,40).** An island with a fork ahead has one, and by its rule it would stand on (18,42), half under the thatched roof. The layout names its cell (`flecha`, in `poi_cells`), and `RumboKeeper` takes it from there when it is named.
- **The lifeguard's chair** changes cell with him.

## What each change builds

`veintiseis-palmas` builds this page but for what follows. In it a towel lies on each of the eight chairs, drawn as part of the chair: nobody takes one, and nobody lies down. `se-te-nota` makes seven of them pick-ups with the same pictures, and brings whoever lies on a chair and the lifeguard's chair. `doblando-turno` brings the towel that is hung and the marks; the two free pegs are on the line from the first.

## Easy to undo by mistake

- **The umbrellas are closed.** Open, they give shade where the map has none, and hide the chairs. The cloth widens from the top all the way to its hem, which hangs in uneven points; the tie pinches it by one pixel, and the tip is the pole's bare wood, cut square. Widest near its top it is a spear, and with a red tip and two flares alike a rocket.
- **The jug's cap is turquoise and over one side, and one sees the ground through its handle.** A red cap in the middle over a black dot is a hen's comb and its eye.
- **The tap's basin is pale inside, with round corners and a drain.** Dark and square, it is a television.
- **The empty places lie under the things from the start.** Laid only when something is taken they need a message, and a joiner sees clean sand.
- **What can be taken has a black outline, and nothing else here has.** The book, the glasses, the bag and the flip-flops have a brown one: they stay.
- **No towel has three bands of three colours.** Any of them would be somebody's flag.
- **The plate is the boats' plate, to the pixel.** Another shape for the raft, and it is no longer one more on the list.
- **The numbers are the only coral of any size on the shore.** They are what is found first in the dark.
- **The boats' ropes lie slack.** Pulled straight they look like chains.
- **The signs have no letters.** They are read in a window. Nor anything that looks like one: a small plate between a fork and a knife is an "o", and the three are a word.
- **The two free pegs are not a gap to fill.** They say where the towel goes.
- **Nothing left on a chair looks like an item of the game.** A conch, a coconut or a bottle there would be pressed on all day.

## What of the spec it answers

| It asks | Where |
| --- | --- |
| "in both it can be told at a glance which umbrellas are left" | [hotel_playa_tumbonas](boards/hotel_playa_tumbonas.png): (16,27) and (12,33) are gone below |
| "the raft is told from the other six, with its number and its hook, and once it is free it has neither" | [hotel_playa_botes](boards/hotel_playa_botes.png) |
| "the beach umbrella folded round its pole, told at a glance from the thatched ones" | Row 1 and row 4 of the first board |
| "an empty place where something was taken looks empty" | Row 1, at the right |
| "the lounge chair with its towel and bare", "the chair empty" | Rows 2, 3 and 4 |
| "any hotel towel hung on the clothesline [...] it stays there and can be taken as any other" | [hotel_playa_tendedera](boards/hotel_playa_tendedera.png) |
| "Everything is told from what stands beside it at 640×360, by day, at dusk and at night" | The chairs' board, the two screens, row 8 |

## Decided here

- **The swan sits on the line and does not hang from it.** By the neck, over a buffet, it is a plucked goose.
- **Turquoise `#2fa9c4`**, with `#4fc7d1` in the light and `#2b93bd` in the shade, and coral `#d95763`.
- **The chairs differ by what people left on them**, not by their colour: a hotel buys them all alike.
- **The lighter stands on a small table of the hotel's**, beside a dish of sand and not in it: in the dish the two are one more drink.
- **The hook is a fixed arm like a lamp's**, taller than the boats' posts: somebody put it up for the seventh.
- **When number seven is unhooked its plate goes with the rope.** Nobody keeps it.
