# Los logros: the 27 pictures

![All 27, nine a row: won, and under each one the same not won yet](boards/logros.png)
![At 64 and 32 px on Steam's dark, won and then not won; then the small ones of the list, one to one and three times as large](boards/logros_chicos.png)

For two changes: `los-logros` (the page in Recuerdos) and `logros-en-steam` (the mirror on Steam). Each achievement has a postage stamp by day for when it is won, another by night for when it is not, and a small picture for its row. This page stays until both changes are built.

Painter: `python3 -I docs/v2/art/painters/logros.py`. It paints the sheets and the two boards. If a rule is broken it says which and writes nothing.

## The sheets

A column is an achievement, in the order of the table below. Column 0 is `first_run` and column 26 is `caught`. Every pixel is filled and in the palette. One frame each, never flipped.

| What | Sheet and cell (x, y, w, h) | Becomes | Where it is seen |
| --- | --- | --- | --- |
| Small, won | `sheets/logros.png`, 594×32: column × 22, 0, 22, 16 | `game/assets/art/ui/logros.png` | In its row of the list, and on the run summary |
| Small, not won: its dark shape | the same: column × 22, 16, 22, 16 | the same | In its row, once the row has a name |
| Stamp, won | `sheets/logros_sello.png`, 1728×128: column × 64, 0, 64, 64 | `game/assets/art/ui/logros_sello.png` | At the side of the page, one to one |
| Stamp, not won | the same: column × 64, 64, 64, 64 | the same | The same |
| Steam's two icons | none: each stamp with every pixel four times as large, 256×256 | `<id>_ACHIEVED.png` and `<id>_UNACHIEVED.png`, never in the game's copy | On Steam |

**The rows that copy them**, for `tools/art/ui_kit.json`, with the two sheets in `tools/art/fixes/ui/`. Tried: `ui.py` gives back the same bytes, and `check.py` and the tests of `tools/art` pass with the lists below.

```json
{"name": "logros", "kind": "painted", "size": [594, 32], "source": "logros.png"},
{"name": "logros_sello", "kind": "painted", "size": [1728, 128], "source": "logros_sello.png"}
```

- **In `tools/art/test_ui.py`**, two lists: the sizes in `test_sizes`, and the two names among those that `test_outer_corners_transparent` lets by, because these corners are filled.
- **A `.tres` that names each sheet**, or `check.py` refuses it.
- **The credit**, in the `License.txt` of `game/assets/art/ui/` and of `tools/art/fixes/ui/`. See "Licence".

**The ones for Steam** are not kept anywhere: `tools/build/steam_logros.py` (`logros-en-steam`, D7) makes them from the stamps' sheet, and at 64 px Steam shows the stamp itself. To have them before that tool is there: `python3 -I docs/v2/art/painters/logros.py --store <folder>`, with the names Steamworks reads. Both icons are ours, so the box that makes a grey one stays unticked.

## In the game

- **The row.** `RowPicture.show_on(button, picture)`, with the first row's cell or the second's. Do not pass `is_shut`: the second row is dark already, and with it the whole cell turns black.
- **The side.** `SightPicture.show_photo(stamp)`: 64×64 one to one, 66×66 with its dark line. Keep the line and hide its `mount`: the four paper corners cover the stamp's teeth. If it is ever larger it is exactly twice as large.
- **The run summary.** An achievement on a plate of its own shows its small won picture in `PrizeRow`, as a new cay does. The plate cuts 2 px off each side, and all 27 are still understood. An achievement that comes with another prize is only a name there.
- **A row with no name yet shows the empty place, and nothing of its own.** In the row it is `RecuerdosScreen.ART.empty()`, the dashes and the "¿?". At the side it is `SightPicture`'s own blank place, 66×66. Never its dark shape and never its night stamp: the shape of a dolphin says dolphin. The seven with a hint of their own (`driven_off`, `dolphins`, `turtle`, `almendron`, `scenes`, `stood_up`, `caught`) are like this until they are won. Those that wait for another are like this until that one is won.
- **On Steam** every one shows its night stamp from the first day. That is why the seven show only a clue there.

## The 27

The names and what each asks are in `lines.md` of `los-logros`. The picture shows the deed, so a name may change and it stays. The keepsake is the item the same deed opens, and its picture holds it.

| Column | Id | Won | Not won | Keepsake |
| --- | --- | --- | --- | --- |
| 0 | `first_run` | A photo of a smiling father, mother and child, pegged to a line and dripping | The same frame pegged up at night with only sea in the photo, and the moon beside it | `foto_familia` |
| 1 | `by_raft` | A raft from its side: patched blue sail, a beam with a big rope knot, two drums in the foam | The same raft dark on the shore, with one lit rope trailing loose | `nudo_pescador` |
| 2 | `last_island` | A grey-haired lady from behind, in a dotted dress, lifts a plug towards a lit city, with a white fan beside her | A lit fan and its loose plug on the sand, and one small light on a far coast | |
| 3 | `landing` | Two legs in rolled jeans on dry sand, one foot in a yellow flip-flop and one bare, and a hand with a key | A big golden key upright in the night sand, its cord loose | `llave_almendron` |
| 4 | `companion` | An old man and a red-haired woman share one striped towel and one steaming coffee in the rain | One lit, steaming cup, and beside it a dark cup upside down | |
| 5 | `favours` | An open hand with a coloured bow on each of its five fingers | Five bows on a dark wall, only the red one lit | |
| 6 | `shark` | A shark belly up with its tongue out, a gull asleep on it, a knife stuck in a plank | The knife stuck in the plank, and a dark fin out at sea under the moon | `cuchillo_abuelo` |
| 7 | `driven_off` | A red flip-flop flies at a tiger shark that flees wide-eyed and sweating | A red flip-flop behind glass in an emergency case, a hammer beside it | |
| 8 | `dolphins` | A lady in pink rollers, thumb up, in an inner tube that a dolphin tows by a yellow rope | An inner tube on a jetty, tied to a post with a lit lamp on it | |
| 9 | `turtle` | Somebody in a red cap naps on a big turtle, a pillow under the head and a foot in the air | A lit pillow on a dark dome that rises from the water | |
| 10 | `almendron` | An old man in a straw hat and dark glasses waves from a red classic car that crosses the sea at sunset | A lit steering wheel over the open dark sea | |
| 11 | `no_animal` | A woman smiles at a fly that has a small coffee on top of her orange swatter | The swatter hangs from a nail while the fly walks on the moonlit wall | |
| 12 | `stamp` | A large fist presses a wooden stamp, the purple mark of a sailboat on the paper, a boat in the window | The stamp at rest beside an empty dashed circle, a boat in the night window | |
| 13 | `scenes` | An old man looks aside over a big bag of popcorn, under coloured bulbs | A lit bag of popcorn on an empty chair, under a string with one bulb on | |
| 14 | `every_cay` | A brown suitcase with nine stickers, one for each kind of cay | The dark suitcase with only the palm's sticker, and eight blank shapes | |
| 15 | `ways_off` | Somebody in goggles laughs in a pink bath with an outboard motor and a striped parasol | A signpost with many dark boards stands in the dark bath; one lit board has a raft on it | |
| 16 | `never_caught` | A guard looks through binoculars at an empty sea while a raft passes behind him, its man waving | The binoculars hung up in the dark while a small raft with a lamp goes by | |
| 17 | `endings` | A large fist holds a fan of four cards: sun, sailboat, red tree, moon | Three dark cards face down, and a lit red one that lifts at its corner | |
| 18 | `neighbours` | A laughing friend in a purple wool hat listens to a tin on a string; far off, another in an inner tube has the other tin | A lit red tin open on a jetty, with sound waves coming out of it and its string going off | |
| 19 | `dailies` | A calendar page with a laughing sun, and two torn pages with green ticks flying off | A dark calendar with one lit square, a small sun | |
| 20 | `album` | A hand shakes the claw of a smiling red crab | Four frames with pairs of eyes in the dark, only the crab's lit | |
| 21 | `runs` | A three-tier pink cake with a raft on top, whose mast is a lit candle | The dark cake on a stand with no candles, and the lit raft on the table beside it | |
| 22 | `every_oficio` | Somebody in three hats, a white coat and a red tie holds a maraca and a spanner, a pencil at the ear | A lit straw hat on a shelf; a dark maraca, helmet and spanner hang above | |
| 23 | `landings` | A commuter, half asleep, reads the paper on a raft and holds on to a bus strap | A lit bus stop with a raft on its round sign, and an empty bench with a newspaper | |
| 24 | `every_companion` | Nine smiling companions pose like a team, the youngest in front with a baseball | A lit baseball on a dark, empty diamond | |
| 25 | `stood_up` | Somebody with sand on the cheek and a crab on the head, half smiling, the medal round the neck | The lit medal on the night sand, a small dark crab touching its cord | `medalla_caridad` |
| 26 | `caught` | Somebody with folded arms and an orange vest rides on a white launch, a gull on the head, a feather falling | A white feather falls in a searchlight's beam over the dark sea | `pluma_galleguito` |

## What the code has to give

- **`LogroData.column`** (`los-logros`, D16): the column of both sheets, 0 to 26 as in the table. It is never worked out from the row on the page.
- **The stamps in a resource of their own**, loaded with the page as `Postales` is, so that they are in memory only while Recuerdos is open. The small ones go in `VitrinaArt`, which the summary reads too.
- **`SightPicture`** with its `mount` hidden for a stamp, and its blank place at 66×66 for one with no name.
- **`PrizeRow._kept_picture`** learns the achievement.
- **A test** that every achievement of the game has a column of its own inside the sheets.

## To paint again, or to add one

- **Again:** change the drawing in `painters/logros_a.py` to `logros_f.py`, run `python3 -I docs/v2/art/painters/logros.py`, look at both boards, and copy both sheets. Two runs give the same bytes.
- **To look at one:** `python3 -I docs/v2/art/painters/logros.py --look dolphins --to <folder>` gives it at 8 times, 64 px and 32 px, and its row. Judge the 32 first.
- **To add one, always at the end,** wherever it stands on the page:
  1. Its id at the end of `ORDER` in `logros_kit.py`.
  2. Its `Logro(sky, won, asleep, mood, small)` in the `LOGROS` of a module. A new module goes in `MODULES` of `logros.py`. The top of `logros_kit.py` says how one is drawn, and `logros_a.py` is the model.
  3. A sky that `caught` does not have. The painter refuses two neighbours with the same one.
  4. Run the painter. Each sheet is a column wider: change both sizes in `ui_kit.json` and `test_ui.py`, and its `LogroData.column` is the next number.
- **At most 32 columns.** 2048 px is the widest picture that every phone is sure to take. After that, a second sheet.

## The rules of the hand

1. **One thing fills about three quarters of the stamp**, with one or two small ones at most. If a stranger does not understand it at 32 px with no name, take something out.
2. **At 32 px every 2×2 becomes one pixel,** counted from column and row 0. A pupil, a knot or a gap fills a whole 2×2. A line of 1 px goes grey.
3. **Light from the top left, three or four flat tones, a line of 1 px.** Black by day round what acts, #222034 by night round everything. None on sky, water, foam or light, and none between a hand and its arm.
4. **People come from the kit:** `head`, `arm` and `hand`, one size of head in a picture. A fist that fills half of it is the kit's `"huge"`. A small one is never enlarged. Vary skin, hair and age with the neighbours in the list.
5. **Faces.** Skin between the eyes and the mouth, no teeth, no big pale lips, no white in the eyes of a small head. If anybody sees a mask or an ape, draw it again.
6. **Not won is another picture, at night, with nobody in it and one warm thing lit.** It uses the things of the won one and says "not yet": a place kept, a thing hung up, a set with one lit. It is at most half as light as the won one, and yellow on a tenth of it at most.
7. **What is the same on both sides becomes a face.** Turn it, or put something off the middle. A pale round with a dark middle is an eye. Leave air round each small thing.
8. **The row is drawn again, not shrunk:** no features, and holes left clear so that its dark shape is understood too.

## Easy to undo by mistake

- **`landing` and `stood_up` are quiet.** Whoever wins `landing` may have died on the way. No raised arms, no rays, no big smile.
- **In `stood_up` the crab beside the medal is small, dark and does not smile.** Large and grinning, it laughs at the one who fell.
- **The night stamps of the seven show only the clue.** A turtle's head, a car's lamps or the launch would tell what the game keeps back.
- **The tube of `dolphins` is tied to a post with a lamp on.** Loose on the water at night it is somebody drowned.
- **No blood in `shark`.** What is under the knife is a darker tone of the plank, and the tongue is dark red with half a fold.
- **In `stamp` the whole knob is inside the fist,** and at rest it is flat, broad and dark. Round and over the fist it is indecent.
- **The raft of `by_raft` is seen from its side, with its knot off the middle.** From in front it is a face.
- **The cloak on the medal closes at the hem.** Open, it is a letter A.
- **The rope of `dolphins` is yellow.** In rope's own colour it is lost on cream and on skin.
- **The counts are the deeds:** five bows, four cards, nine stickers, and nine companions of the ten.
- **No words, numbers, flags or brands, and nothing of the secret cay.**
- **The notches of the paper are filled with the palette's dark, never clear.** Clear, each page would show through in its own colour.
- **Six have no room in their light:** `neighbours`, `landing`, `no_animal`, `every_cay`, `scenes` and `turtle` pass the rule of the half by less than half a point of 255. Lighten the night or darken the day of any of them and the painter refuses it.
- **Whole multiples only, and nearest.** At one and a half times the pixels are of two sizes.

## Decided here

- **Not looked at yet:** Steam's own pages, and the page of the running game with these pictures in it: [the four screens](../los-logros.png) are the page as it was tried in the game, with these laid over its first ones. Look at both when they are built.

## Licence

Own work, painted from palette colours alone, with nothing cut from a pack. The block for each `License.txt`:

```text
Work: 90 Millas achievements (los-logros)
Author: 90 Millas
Licence: All rights reserved (see LICENSE)
Source: 90 Millas (own work)
Files: logros.png (27 cells of 22x16, the second row not won yet) and logros_sello.png (27 stamps of 64x64, the second row not won yet), painted by docs/v2/art/painters/logros.py from palette colours alone
```
