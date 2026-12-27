# The two in the rowboat and the bottle that answers (`vecinos-que-vuelven`)

![The rowboat from its four sides, after each answer, and the bottle, beside a person of the game](boards/vuelven_mar.png)

Design only: nothing here is in the game yet. Spec: `openspec/changes/vecinos-que-vuelven/`. Painter: `python3 -I docs/v2/art/painters/vuelven.py`. It paints the sheet, the two icons, the two people and the boards, prints whatever breaks the art rules and then returns 1.

| Board | What it shows |
| --- | --- |
| [vuelven_mar](boards/vuelven_mar.png), [vuelven_mar_noche](boards/vuelven_mar_noche.png) | The nine rows of the sheet, in their order, by day and by night |
| [vuelven_tiempos](boards/vuelven_tiempos.png), [vuelven_este](boards/vuelven_este.png), [vuelven_horas](boards/vuelven_horas.png) | Both frames; east of the raft; by day, at dawn, by night and in fog |
| [vuelven_gente](boards/vuelven_gente.png) | The two ashore from the front, the side and behind, by day, by night and in fog. Last row: how they stand, her look, his look, and once somebody has made peace |
| [vuelven_los_mismos](boards/vuelven_los_mismos.png) | The boat beside the two on the sand: the same clothes |
| [vuelven_cartas](boards/vuelven_cartas.png) | The two letters, first in every line, beside the game's 12 loose papers, its 13 books, photos and maps and its 15 bottles and cups, by day and by night; and lying by the landing |
| [vuelven_pantalla_palabras](boards/vuelven_pantalla_palabras.png), [vuelven_pantalla_letras](boards/vuelven_pantalla_letras.png) | Whole screens: both speak and a point asks, in the west and in the east, with the normal letters and with the large ones |
| [vuelven_pantalla_vueltas](boards/vuelven_pantalla_vueltas.png), [vuelven_pantalla_no](boards/vuelven_pantalla_no.png), [vuelven_pantalla_correo](boards/vuelven_pantalla_correo.png) | Nobody answered, and round it goes; he was right; the bottle, a rider reading it |
| [vuelven_pantalla_playa](boards/vuelven_pantalla_playa.png), [vuelven_pantalla_noche](boards/vuelven_pantalla_noche.png) | The two on the coast cay with one player by day, and with four by night |

## At sea

Everything `docs/v2/art/vecinos-de-mar.md` says of a neighbour holds here: the place alongside, (215, 182) or (425, 182); z -29; the clock of the picture; the group `art_view`; the prompt in its place under the hull. This page adds only what is new.

One file, `sheets/vecinos_dos.png`, 128x432: 9 rows of 2 cells, each 64x48. It becomes `game/assets/art/sea/vecinos_dos.png`.

- **How it gets there.** Copy it to `tools/art/fixes/mood/`; add this row to `tools/art/mood_fx.json`, its name to the two `License.txt` (`tools/art/fixes/mood/`, `game/assets/art/sea/`), and `"sea/vecinos_dos.png"` to the list in `tools/art/test_mood.py`, after `sea/vecinos.png`. Tried: it gives back the same pixels. No `"outline"` key: its waterline is open on purpose.
  `{"source": "vecinos_dos.png", "to": "sea/vecinos_dos.png", "frame": [128, 432], "frames": 1}`
- **In the scene.** The node `Vecino` that `vecinos-de-mar` put in `game/scenes/crossing/crossing.tscn`, with `hframes = 2`, `vframes = 9` while it shows this sheet, `centered = false`, `offset = Vector2(-32, -42)`. The lines to add there are in `data/crossing_vecinos_dos.txt`: they name the sheet as the node's `second_sheet`.
- **Anchor, the same for all nine rows.** The left edge of column 32 and the top edge of row 42, the neighbour's place on the sea.
- **Frames.** 2, 0.6 s each, for ever, by the crossing's clock, as the other neighbours.
- **East of the raft** the whole sprite is flipped (`flip_h`). Nothing on it has a letter or a number.
- **No wake.** The boat lies across the way it goes, and a bottle leaves none. The blades have their own foam.

| Row | What it is | Cell (x, y, w, h) | What moves on frame 1, besides the one-pixel rock |
| --- | --- | --- | --- |
| `bote` | The boat from its side, about 3 tiles long. Back to back, each with an oar, each pointing over their own end: she to the left, he to the right | 0, 0, 64, 48 | The oars pull, each its own way; he lifts his head to talk and she lowers hers |
| `bote_2` | A quarter round: her end near, he behind | 0, 48, 64, 48 | One oar up, the other in |
| `bote_3` | Half round: he to the left, she to the right | 0, 96, 64, 48 | As `bote` |
| `bote_4` | Three quarters: his end near, she behind | 0, 144, 64, 48 | As `bote_2` |
| `bote_si` | She was right. She points ahead, to the left; he has turned round and rows her way with his mouth shut | 0, 192, 64, 48 | Both oars pull the same way |
| `bote_no` | He was right. He points ahead, to the left; she has let go of her oar and sits with her arms folded and her back to where they go | 0, 240, 64, 48 | His oar pulls; she says something to nobody |
| `correo` | The bottle: round, green, corked, a form inside with two empty boxes, and a pencil on a string floating beside it | 0, 288, 64, 48 | The pencil bobs on its own |
| `correo_si` | The upper box has a blue X | 0, 336, 64, 48 | The same |
| `correo_no` | The lower box has it | 0, 384, 64, 48 | The same |

### Which row, and when

The seconds are those of the stretch's 15; the picture comes in at -2.8 and is drawn until 16. A quarter of the turn takes **1.2 s** (`turn_s`, data), a whole round 4.8.

| When | Row |
| --- | --- |
| `bote`, before they speak (until 2.5) | It comes in going round and stops as `bote` just as she opens her mouth: `ROUND[posmod(floori((t - 2.5) / turn_s), 4)]`, with `ROUND` the four rows `bote`, `bote_2`, `bote_3`, `bote_4` |
| `bote`, from 2.5 to 9.5 with no answer | `bote`, still. The argument is read here, and both heads have to stay under their words |
| `bote`, from 9.5 with no answer | Round it goes again, until it is off the screen: `ROUND[posmod(1 + floori((t - 9.5) / turn_s), 4)]` |
| `bote`, once it is answered | `bote_si` or `bote_no` in that same frame, until it is off the screen. It never turns again: for once they row one way |
| `correo`, until it is answered, or for ever | `correo` |
| `correo`, once it is answered | `correo_si` or `correo_no` in that same frame |

A row after an answer has the name of its run flag: `vecino:bote:no` is `bote_no`.

### Where the words hang

A speaker node of its own on the anchor for each of the two, as the other neighbours have one: `SpeechBubble` puts its tail's tip 12 px over it, which is then 2 px over that hat. In the east x becomes -x - 1.

| Row | She | He |
| --- | --- | --- |
| `bote`, `bote_si` | (-10, -23) | (10, -23) |
| `bote_no` | (10, -22) | (-10, -24) |
| Going round (her goodbye) | (0, -32), over the middle, clear of the tallest of the four | |

Nobody speaks from the bottle: the rider who reads it does, with the bubble every rider has. As beside the empty raft, that bubble keeps off the bottle's cell (64x48).

**Two bubbles at once.** She speaks at 2.5 s and he at 4.5, and both lines are up together. His goes 2 px over hers by itself (`SpeechBubble._clear_older`).

| | Hers, y | His, y |
| --- | --- | --- |
| First time, normal letters | 132 to 144 | 104 to 126 |
| Again, normal letters | 122 to 144 | 94 to 116 |
| First time, large letters | 124 to 144 | 82 to 118 |
| Again, large letters | 108 to 144 | 82 to 102 |

With the large letters there is room for three rows in all between the course strip (it ends at y 79) and her hat. So his line is laid at up to 280 px at once, and not only when it takes more than two rows at 160; hers follows the rule of the other neighbours. Measured with the game's own font: no line of `lines.md` takes more rows than these, in either language. His plate is over the riders' heads, so it need not keep off their columns, but in the west it has to begin at x 138 at the earliest, clear of the meters and of the raft's number.

![Both of them speaking with the large letters, west and east](boards/vuelven_pantalla_letras.png)

## Ashore

![The two on the sand](boards/vuelven_gente.png)

| What | File here | Becomes | Copied by |
| --- | --- | --- | --- |
| Her head: a wide pink sun hat over a big dark bun | `sheets/people/hair_la_del_bote.png` | `game/assets/art/characters/parts/`, with its `.tres` | `companions.json`, "parts" |
| His head: bald on top and pink from the sun, an orange mask pushed up on his forehead and its tube | `sheets/people/hair_el_del_bote.png` | the same | `companions.json`, "parts" |
| His green undershirt and blue shorts | `sheets/people/outfit_camiseta.png` | the same | `companions.json`, "clothes" |
| Their looks | `data/la_del_bote.tres`, `data/el_del_bote.tres` | `game/scenes/npc/looks/` | by hand |
| Her gesture `cruza_side`, his `norte_side` | `docs/v2/art/painters/gestures_vuelven.txt` | pasted at the end of `tools/art/gestures.txt` | `gestures.py` |

The three parts are 320x128, cells of 32x32, the feet on row 30: the frames, the order over the body and the sides are everybody's. She wears the game's `outfit_vestido` in pink and white, he his undershirt in greens over blue shorts; the blue is in the sheet (#4a85a8, #306082, #222034) and the clothing ramp does not change it. The recipe is `docs/v2/art/painters/people_vuelven.json`: its entries go into `tools/art/companions.json`, and the new ids into the [closed lists](README.md): `hair_la_del_bote`, `hair_el_del_bote` (`COMPANION_PARTS`), `outfit_camiseta` (`CLOTHES`), and all three in `SHIPPED`. In the `License.txt` of `characters/parts/` the two heads are our own work, and `outfit_camiseta`, cut from the game's `outfit_tee_shorts`, goes in MetroCity's block. Tried with the recipes joined: no id twice, the same pixels, and no other part or gesture changes.

**Where they stand.** She on the free cell nearest the landing, as `NpcPlacement.cell_for` gives it; he on the next one at least 2 tiles from her: `apart_tiles = 2` in his rule, which exists already. On the coast cay with its landing on (10, 42) that is (10, 39) and (13, 42). Drawn as everybody is, 32x32 with the top left at (-16, -27) from their point, y-sorted, with the shadow everybody has.

**Which way they look: away from each other.** Whoever is further west looks west, the other east. In the same column she looks west. The gestures are drawn looking right; the one in the west is mirrored.

**What they do.** 6 frames of 1 s each, for ever, both by one clock (`floori(time) % 6`):

| Second | She, `cruza_side` | He, `norte_side` |
| --- | --- | --- |
| 1, 2, 4, 5 | Arms folded, her back to him | Points at his north |
| 3 | Looks at him over her shoulder | The arm is down. He was not pointing at anything |
| 6 | Arms folded | Takes a look at her |

They never catch each other looking. After `vecino:bote:paz` both stop, turn round and stand in `idle_side` face to face, until the party leaves.

**The prompt hangs 28 px over their point**, over the hat and the tube, and what they say goes in the talk panel. The can, when it does not fit in the bag, lies at the talker's feet as any item does.

## The two letters

| Item | Sheet (16x16, one cell) | What it is | Tool row |
| --- | --- | --- | --- |
| `respuesta_mar` | `sheets/respuesta_mar.png` | The same round bottle with your own white form in it: one box with a blue X, two printed lines, and under them a line in blue handwriting | `{"id": "respuesta_mar", "hand": "respuesta_mar.png"}` |
| `respuesta_mar_2` | `sheets/respuesta_mar_2.png` | A cream page full of the same handwriting, and a pink flower tied to the neck | `{"id": "respuesta_mar_2", "hand": "respuesta_mar_2.png"}` |

Copy the two to `tools/art/fixes/items/` and add the rows to `tools/art/item_icons.json`; `items.py` writes them to `game/assets/art/items/`. Tried: the same pixels, and it refuses neither (it does refuse two icons with one outline). The rows go in together with `game/resources/items/respuesta_mar.tres` and `respuesta_mar_2.tres`, whose `icon` names them, and the two counts of `tools/art/test_items.py` go up by 2. Both are our own work: say so in the `License.txt` of the two folders. On the ground they are drawn as every found page is, never flipped.

## Easy to undo by mistake

- **Each half of the boat has the paint of whoever sits on it**, hers pink and his green, and the seam in the middle is ragged. The boat has not agreed either, and it says from afar which end is which while it turns.
- **It turns only when nobody is reading.** Going round during the argument, the heads leave their words every 1.2 s.
- **`bote_no` goes to the left, as `bote_si` does.** His end is on the right in `bote`, but in the west that is where the raft is. So the boat has turned round.
- **The waterline stays still and the boat sinks a pixel behind it**, as the other neighbours. Add no bob.
- **Seen from an end, the far head is 5 px to one side and higher.** Straight over the near one they are a totem.
- **His tube leans back and its strap is dark brown.** Upright with an orange strap it makes a cross.
- **His mask is up on his forehead, never over his eyes.** Down, he is a diver and nobody sees his face.
- **He is bald and she has the hat.** Give him a cap and his head is one more of the game's.
- **His shorts are blue, never brown or cream.** Those are the tones of skin, and with the arm out over them he has nothing on below the shirt.
- **While he points, his shirt shows behind the arm and under it, down to the shorts**, and no second arm hangs at his side.
- **The arm ashore is down while she looks.** That is the laugh; do not even out the frames.
- **Her arms are folded in bare skin over a pink dress**, so that they read as arms under that hat.
- **The bottle at sea is larger than life**, 24 px tall out of the water, beside people of 28. The form is the joke, and it has to be seen that it has two boxes. The run's other bottle (`items/bottle_note.png`) is a slim one with a long neck.
- **The boxes are dark on white, with no letter beside them**: grey lines stand for the words.
- **The mark is blue, like the pencil's tip and like the handwriting** on the two letters.
- **The first letter's X goes from corner to corner of its box.** Inside the box it is a dot at the size it is seen.

## What of the spec it answers

`specs/art-pass/spec.md`, "The looks of the two who come back":

- "Two people back to back with an oar each, about 3 tiles long": `bote`, 50 px from oar to oar. "Turning when nobody has answered": the four rows.
- "Told from the run's other bottle": the shape, the form, the pencil.
- "They are the two from the boat at a glance": the hat, the tube and the colours are the same drawing in both places.
- "Look like no player": from the front she differs from everybody in the game and in v2 by 274 px or more (Fefa), he by 251 (`lancheros_del_fardo`); the rule asks 60.
- No brand, name or flag. `kit.problems()` is empty for every cell, icon and pose; what is open on purpose is foam, what is under the water and the pencil's string.

## Decided here

- **Four pictures make the turn**, not a rotation: the boat is never drawn tilted.
- **After an answer the loser is a joke of their own**: he rows and says nothing, she does not row at all.
- **The bottle comes back marked.** The box you chose has its X as it drifts off.
- **She wears a sun hat and he a mask and tube**: each of them dressed for another trip, as each rows for another north.
- **One idle gesture each, from the side only**, because the side is where they look.
- **The first letter is the form you sent**, and the second a page. Neither has a stamp: the text says so.
- **The rowboat is not ashore** (design D4), and no flip-flop is drawn: she points at it, and nobody else sees it.
- **Credits.** The boat and the bottle are our own work but for the bodies under their clothes, the game's `body_woman` and `body_man`, MetroCity (JIK-A-4, CC0). Add `art/sea/vecinos_dos.png` to the row "Player character parts" of `game/assets/CREDITS.md`.

## What the code has to give

- **At sea.** The sheet's nine rows in the neighbours' look (`crossing_vecino_look.gd`, one more exported texture, `second_sheet`, and `vframes` 9 with it), the row by the table "Which row, and when", with `turn_s` in data.
- **A second speaker node**, and both at the offsets of the row that is showing.
- **`SpeechBubble`, on top of what `vecinos-de-mar` adds:** a bubble that hangs over an older one uses `wide_px` as soon as it takes more than one row; and after `_clear_older` has moved it up it looks for its side again (`_step_aside` with the HUD's windows), because today nothing asks whether the new height is on the meters.
- **`keep_off` for the rider who reads the bottle**: the bottle's cell, as with the empty raft.
- **`NpcLookData.gestures: Array[StringName]`**, if no change before this one has added it, with a test that the animation really changes. Until then both looks stand still in frame 0 of their gesture (`waits_in`), which works today.
- **`NpcBody` plays that gesture**: an animated sprite, a flip of its own (who is further west), one clock for the two, and `idle_side` face to face once the run has `vecino:bote:paz`.
- **A height of its own for a prompt** (28 px), where `InteractPrompt` has one for all.
