# How it looks: the clerk, the seller and their things (`y-la-balsa`)

![All of it at 5x by day](boards/balsa_cosas.png)

Design only: nothing here is in the game yet. Painter: `docs/v2/art/painters/balsa.py`. Spec: `openspec/changes/y-la-balsa/`.

`python3 -I docs/v2/art/painters/balsa.py` paints all of it: the sheets, the looks, the file that names the sheets and the boards.

| Board | What it shows |
| --- | --- |
| [balsa_cosas](boards/balsa_cosas.png), [balsa_cosas_noche](boards/balsa_cosas_noche.png) | Everything at 5x, by day and by night. Top: a person for size, the umbrella with the clerk and somebody resting, the windows folded, open and shut. Below: a new raft and a worn one with every fitting, both chained; the umbrella's two pictures apart |
| [balsa_gorras](boards/balsa_gorras.png) | His bare head and the three caps at 1x and 2x, by day and by night, alone and at their windows; then at 5x |
| [balsa_gente](boards/balsa_gente.png) | The clerk, the seller and the customer from the three sides; their two gestures; the clerk with his load; the sale on both sides of a raft |
| [balsa_pantalla_dia](boards/balsa_pantalla_dia.png) | Whole screen at 2x: he is at window 2, another player rests in the shade |
| [balsa_pantalla_noche](boards/balsa_pantalla_noche.png) | The same place by night: he is back under his umbrella, window 2 has its card on it |
| [balsa_pantalla_palabras](boards/balsa_pantalla_palabras.png) | What he says and what the game asks, in the game's own letters. Above: his longest line at window 1, out of its turn, with the prompt. Below: under his umbrella |
| [balsa_pantalla_venta](boards/balsa_pantalla_venta.png) | The seller and his customer by the same raft |

## The drawings

"Place" is the middle of the thing's cell. Everything that stands has its foot 5 px under its place, as set pieces have (`SetPiecePeople.FOOT_PX`). People are drawn as always: 32x32 with their top left at (-16, -27) from their place.

| Drawing | Sheet and cell (x, y, w, h) | Anchor | Frames | Over and under | Side |
| --- | --- | --- | --- | --- | --- |
| Umbrella, the pole and its heap of sand | `sombrilla.png` (0, 0, 40, 52) | Column 20, bottom row: 5 px under its place. Top left at (-20, -47) | 1 | y-sorted with people, z 0 | never flipped |
| Umbrella, the cloth | `sombrilla.png` (40, 0, 40, 52) | The same corner as the pole | 1 | z 1, over everybody; `SeeThrough.over` on it | never flipped |
| Its shade | `shadow_34x12.png` (0, 0, 34, 12) | Top left at (-15, -4) from the umbrella's place: a little to the right, the light is on the left | 1 | on the ground, with the other shadows | never flipped |
| Window 1 (green), 2 (blue), 3 (ochre), open | `ventanilla.png` (0, 0, 24, 52), (24, 0, 24, 52), (48, 0, 24, 52) | Between columns 11 and 12, bottom row: 5 px under its place. Top left at (-12, -47) | 1 | y-sorted, z 0; the clerk is behind it | faces down (south); never flipped, for its number |
| The three folded and tied | `ventanilla.png` (72, 0, 24, 52); the bundle alone is (72, 40, 24, 12), with a clear row on top | On the sand as a window. In his hands: that small region as `BalseroMate.walk`'s icon, which is drawn from its middle: with 11 rows it would lie half a pixel off | 1 | y-sorted; in his hands, over him | never flipped |
| Window 1, 2, 3, shut, with his card | `ventanilla.png` (96, 0, 24, 52), (120, 0, 24, 52), (144, 0, 24, 52) | As the open ones | 1 | y-sorted, z 0 | never flipped |
| The chain, the padlock and the seal | `cadena.png` (0, 0, 96, 64) | The same corner as the raft's picture ashore: (side * 36 - 48, -59) from the raft's place, and lower by the drop of `RaftBed` when it has one. `side` is 1 when the raft leans east, -1 west | 1 | z -2, right after the raft and its fittings; under the box, the stove and everybody (z 0) | the same picture for both sides, never flipped |
| The clerk, bareheaded | look `el_funcionario` | as everybody | the game's own | as everybody | as everybody |
| The clerk at window 1, 2, 3 | looks `el_funcionario_visera`, `el_funcionario_orejeras`, `el_funcionario_casco` | as everybody | same | he stands 4 px north of the window's place, so the window sorts over him | `idle_down` |
| The seller | look `el_vendedor` | as everybody | same | as everybody | as everybody |
| The customer, with his bag | look `cliente_vendedor` | as everybody | same | as everybody | as everybody |
| The seller, a hand on the raft | gesture `vende_down` | as everybody | 2, 0.67 s each, for ever | as everybody | drawn for a raft that leans east; mirrored for one that leans west |
| The customer holds out his bag | gesture `jaba_side` | as everybody | 2, 0.67 s each, for ever | as everybody | faces right: for a raft that leans west; mirrored for one that leans east |

### How they get into the game

- **`sombrilla`, `ventanilla`, `cadena`**: copy them to `tools/art/fixes/structures/` and add these rows to `tools/art/structure_sheets.json`; `structures.py` writes them to `game/assets/art/structures/`. Tried with these very rows: the bytes stay the same. The first one needs its `loose`, or the tool draws a dark line round the heap of sand; for the same reason `sombrilla.png` goes into `LOOSE` of `test_art_tracked.gd`.

```json
{"out": "structures/sombrilla.png", "frame": [40, 52], "frames": [[{"hand": "sombrilla.png", "rect": [0, 0, 40, 52]}], [{"hand": "sombrilla.png", "rect": [40, 0, 40, 52]}]], "loose": [{"rows": [47, 51], "colours": ["#fae8c4", "#e6bf88", "#c08a5a"]}]},
{"out": "structures/ventanilla.png", "frame": [24, 52], "frames": [[{"hand": "ventanilla.png", "rect": [0, 0, 24, 52]}], [{"hand": "ventanilla.png", "rect": [24, 0, 24, 52]}], [{"hand": "ventanilla.png", "rect": [48, 0, 24, 52]}], [{"hand": "ventanilla.png", "rect": [72, 0, 24, 52]}], [{"hand": "ventanilla.png", "rect": [96, 0, 24, 52]}], [{"hand": "ventanilla.png", "rect": [120, 0, 24, 52]}], [{"hand": "ventanilla.png", "rect": [144, 0, 24, 52]}]]},
{"out": "structures/cadena.png", "frame": [96, 64], "frames": [[{"hand": "cadena.png"}]]}
```

- **What names the three**: `data/retenida_frames.tres`, to copy beside them as it is. It is one file for all he brings, with a look for each cell of the table: `pole` and `cloth`; `open_1`, `open_2`, `open_3`; `folded`; `shut_1`, `shut_2`, `shut_3`; `bundle`, the small region he carries, whose texture is the icon of `BalseroMate.walk`; and `chain`. `PropLook.draw` with a foot of 5 puts each one where the table says, the chain with (side * 36, 0) besides.
- **The shade**: one row in `tools/art/fx.json`, no file to copy (the sheet here is what it gives): `{"name": "shadow_34x12", "folder": "shadows", "kind": "shadow", "size": [34, 12], "colour": "#000000", "alpha": 78}`. What names it is `scenes/art/shadow.tscn`: one texture more at the end of its `textures`, and `UMBRELLA` at the end of `DropShadow.Size`, in `shadow.gd`. A `DropShadow` is centred, so it goes at (2, 2) from the umbrella's place.
- **The people**: the entries of `docs/v2/art/painters/people_balsa.json` go into `tools/art/companions.json` ("parts" and "clothes"); `companions.py` makes the eleven files of `sheets/people/` with those names in `game/assets/art/characters/parts/`. Tried with the two recipes joined: no id twice, the same bytes. Each part has its `.tres` beside it, to copy with it. The new ids go into the [closed lists](README.md): `hair_funcionario`, `hair_funcionario_visera`, `hair_funcionario_orejeras`, `hair_funcionario_casco`, `item_carpeta_funcionario`, `hair_vendedor`, `hair_cliente`, `item_jaba_cliente` (`COMPANION_PARTS`), `outfit_funcionario`, `outfit_vendedor`, `outfit_cliente` (`CLOTHES`), and all eleven in `SHIPPED`.
- **The looks**: copy the six files to `game/scenes/npc/looks/`: `data/el_funcionario.tres`, its three `el_funcionario_*.tres`, `data/el_vendedor.tres` and `data/cliente_vendedor.tres`. The last two carry `gestures`, which `NpcLookData` gets first (below).
- **The gestures**: paste `docs/v2/art/painters/gestures_balsa.txt` at the end of `tools/art/gestures.txt` and run `gestures.py`. Tried: it takes them, and no other gesture moves.
- **Credits.** It is our own work, to name in the `License.txt` of `tools/art/fixes/structures/`, and of `structures/`, `shadows/` and `characters/parts/` in `game/assets/art/`. Only the three clothes are cut from MetroCity's, so in `characters/parts/` they go in its block.

## What the code has to give

1. **The gestures.** `NpcLookData.walking()` keeps the `idle_*` and `walk_*` animations and drops every other one, so `BalseroMate.stand(&"vende_down")` does nothing today and says nothing. `NpcLookData` gets `gestures: Array[StringName]`, empty by default: the gestures it keeps besides, in every facing they have. `el_vendedor` has `[&"vende"]` and `cliente_vendedor` `[&"jaba"]`. The first change of v2 that is built adds the field, with a test that `stand()` really changes the animation.
2. **How high the words hang.** What the three of them say goes by `CallWindows`, whose `top_of` gives -16 to everybody who is not a boat or a soldier: that is on their hats, and at a window on the cap, the awning and the number. It has to ask the speaker:

   | Who says it, and where | `top_of`, from the speaker's own place |
   | --- | --- |
   | Any of the three walking or standing, the seller and the customer at the sale | -30 |
   | The clerk at a window | -46: 50 over the window's place, 4 clear rows over its number |
   | The clerk under his umbrella | -50: 3 clear rows over the cloth |

3. **A window's prompt lies under it.** Its top edge is 30 px under the window's place, as a working prompt lies under its target (`_working` in `InteractPrompt._show`), and like that one it does not move off a body: whoever is in reach (24 px) has the feet over it. In two rows or in large letters it grows downwards. The seller's prompt stays where everybody's is, 12 px over his place: his words end 33 over it.
4. **`SeeThrough.over`** on each window's picture and on the umbrella's cloth, both with their origin at their place and `foot_px` 0. The window's works for every cell of the sheet. A picture opens for whoever is more than 7 px behind its foot (`BEHIND_PX`): the clerk stands 4 px behind and stays covered by his counter; a player one cell behind, 16 px, opens it.
5. **His look changes at a window**: `el_funcionario_visera`, `_orejeras` or `_casco`, and back.
6. **The seller's picture 3 px nearer the raft** than his cell while he sells.

## How the scenes are put together

**He arrives** along his path as `el_funcionario`, with the folded bundle as the icon of `BalseroMate.walk`: only his forehead, his glasses and his feet show. The windows, the umbrella and the chain appear in the same frame, and the icon goes. He leaves the same way.

**At a window.**
1. A window nobody is attending is drawn shut, with the coffee card. All three are at the start.
2. He walks to the window's own cell and stops 4 px north of its place. The last step comes from the north, the east or the west, never from the south: from there he would walk through the counter.
3. When he stops, in one frame: the look with that window's cap, `idle_down`, and the window's open cell. When he goes, the shut cell and the bare head.
4. The player asks from the cell south of it. From there the clerk's face, his cap and what is on the counter are all in sight.
5. From the top: his words, the number, his cap, his face, the counter, the player, the prompt. Nothing covers anything, in one row or in three.

**Under the umbrella.** The pole stands in the middle of its cell. The cloth's lowest pixel is 30 px over the foot, so whoever stands or rests in the cells to the left, to the right and in front is seen whole. He waits in the cell on the raft's side, bareheaded, `idle_down`. Only somebody in the cell behind the pole has the head behind the cloth, and `SeeThrough` opens it round them.

**The chain** shows from the moment he holds the raft until the raft is let go, whichever the door. It fits the raft's three states and all its fittings ashore. The raft's prompt is in the HUD and is drawn over it.

**The sale.** The seller stands on the raft's own row, 96 px from its place on the side it leans to: the first cell past its ground. While he sells, his picture is drawn 3 px nearer the raft than his cell, so that his hand is on the tube. The customer stands two cells further out and faces him. If either cell is taken, the seller takes another one by the raft and stands in plain `idle_down`: a hand on nothing is worse than no hand. Neither of them ever crouches here: the customer's bag has no drawing for it and would be cut.

| | Raft leans east (side 1) | Raft leans west (side -1) |
| --- | --- | --- |
| Seller, from the raft's place | (+93, 0), `vende_down` | (-93, 0), `vende_down` mirrored |
| Customer, from the raft's place | (+128, 0), `jaba_side` mirrored | (-128, 0), `jaba_side` |

## Easy to undo by mistake

- **The caps differ by shape and by lightness**: a thin green brim with the bald head over it, a dark crown over a broad pale band of fur with a flap at each ear, a dome white all over. By night the colour goes and those stay.
- **Window 2's hat is grey, and a dark line shuts its turned-up front off from the crown, the flaps and his forehead.** In the browns of his own hair, or with no line, the fur is a fringe and he is somebody else. In the window the frame leaves one column of each flap, so the front and the dark crown have to say it alone.
- **Nor is it navy.** A blue peaked cap over a white shirt is Garrido.
- **The four heads share every pixel of the face**, the glasses and the moustache. It is the same man; that is the joke. Never give one another face.
- **He has the cap on only at the window.** He walks, waits and leaves bareheaded.
- **The seller's smile is two white teeth with skin round them, under a thin brown moustache.** A row with skin at both ends parts the moustache from the whites of his eyes. With the moustache right against them, or with four teeth, his eyes and his mouth are one band, and that is a cruel joke. **The customer's grey moustache** has skin down its middle and a row of skin over it, or it is a white mask.
- **The 1 on the folded bundle has an edge all round its card and two white columns at each side.** Any nearer the edge, the pieces of white beside it make a letter.
- **The paper and the lock keep to columns 41 to 55 of the chain.** The box stands in front of columns 16 to 39 or 56 to 79, by the side the raft leans to. That is also why the chain is not mirrored.
- **The prompt at a window is not over the number.** The player who asks is in the middle of the screen, so it would lie above y 120 (`CallWindows.TOP_BAND_Y`), and from there a call window goes *under* the prompt: his words would fall on the number and the cap.
- **The things on the counters stand on its top row, on the left**, or they are lost against his folder: a stamp with a red knob beside its purple pad on 1, a steel bell on 2, papers on 3.
- **The mark on the paper seal is a square ring round a dot.** No letters, no star, no coat of arms.
- **The chain's line is navy, not black**: it is part of a structure, and the check of `structures/` refuses black.
- **The heap of sand has no outline**, or it reads as a plate.
- **The bent rib and the missing fringe are on opposite sides**, so the umbrella reads as old and not as badly drawn. Do not mirror it: its light would come from the right.
- **The shut window is not only a colour**: the slats close it and the card hangs on it.
- **The customer's hat is a paper boat**, folded from a newspaper: he came to look at a raft. Its two raised ends, the fold down the middle and the grey print tell it from a pointed straw hat; without the ends it would be one. Socks and long shorts: he is out for a walk. Nobody laughs at what he has not got.

## What of the spec it answers

`art-pass`, "The clerk, the seller and their things":

| It says | Here |
| --- | --- |
| "the clerk in shirt sleeves with a folder" | Braces, black oversleeves, small glasses, his last hair combed over and its end come loose over one ear, a cardboard folder under his arm |
| "at each window the same face under another cap, three new ones in all" | An eyeshade, a fur hat with ear flaps and a white helmet on three heads with the same face, and the bare one |
| "the seller with his hat and his hand on the raft's edge" | Brown felt, the brim turned up in front; a thin moustache over a smile, gold chain, open purple waistcoat; `vende_down` on both sides |
| "the customer in a hat folded from a newspaper, holding out an empty bag" | He walks with it, and `jaba_side` |
| "two tiles and a half wide over a pole that a player walks around" | 40 px of cloth, pole and cloth apart |
| "whoever is beside the pole or in front of it is seen whole, and the cloth opens round whoever is behind it" | The cloth ends 30 px over the foot; `SeeThrough` |
| "a folding wooden frame with a counter and its number" | 18 px of frame, 20 with its line, crossed legs, each in another paint |
| "open while he attends it, shut with a small card on it while he does not" | Two cells a window |
| "neither covers the other, a face or a number" | [balsa_pantalla_palabras](boards/balsa_pantalla_palabras.png), with the numbers above |
| "lie over the raft as it is drawn, whatever its fittings" | One cell laid on the raft's own corner |
| "None carries a real badge, flag, brand or name, and no letter" | The only signs are 1, 2 and 3 |
| "They SHALL not cover the raft's prompt, its box or its stove" | The chain is under both; the prompt is in the HUD |

From the front the people differ from everybody in the game by 220 px or more, and his four heads from one another by 95 or more (the rule asks 60). `kit.problems()` is empty for every sheet and every pose; the only open edge is the heap of sand.

## Decided here

- **Six looks**: the three caps, the seller, the customer, and the clerk's own bare head to walk, to wait under the umbrella and to leave. With a cap on, he would be at a window that is not there.
- **Three new caps.** The game's are on other people's heads with other faces, and these three must share one.
- **The windows shut when he is at another one.** An empty open window looks broken; the card with a cup says it with no words, and it goes with "La %s abre cuando cierre esta".
- **The three folded are one bundle**, and he carries them all: they are his office.
- **On each counter there is something of his**: the ink pad and a stamp on 1, a bell on 2, papers on 3.
- **The hand on the raft and the bag are gestures and not pictures.** `BalseroMate.stand` plays them with the look's own skin and clothes, and mirrored, once `NpcLookData` keeps them.
- **Two frames for each gesture.** With one, two people who argue about a raft look like statues.
