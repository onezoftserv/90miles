# Ni un fósforo: the stick, the torch and the lamp, lit and not

![Row 1: what burns in a hand, then what does not. Row 2: the same from the side. Row 3: on the ground, and the fire that waits](boards/medidas_palo_cosas.png)

Rows 1 and 2: a stick with another behind it, the last stick, its last half, a torch, a lamp; then stick, torch and lamp not lit. Row 3: torch, lamp and driftwood, each burning and not; a fire laid with no flame, today's fire, today's embers, and somebody for the size.

![Every frame of walking, running and crouching, from the front, the side and behind; then the last half of the last stick, held away; then the shallows, a step deeper each time](boards/medidas_palo_pasos.png)
![Not lit: stick, torch and lamp, three frames of the walk and the crouch, from each side](boards/medidas_palo_bajo.png)
![Another behind it, the last, its last half, not lit: eight grounds, fog, and each alone at night](boards/medidas_palo_lejos.png)
![In time: it catches, the ember, it burns down to the fingers, rain](boards/medidas_palo_momentos.png)
![In time: deep water. Then both hands at work, and the relay](boards/medidas_palo_manos.png)
![Asleep, fallen with a flame, fallen with the ember, and the name over a flame, by day and at night](boards/medidas_palo_cuerpos.png)
![Aboard with the raft's lamp: beside an oar by day, by night, in fog](boards/medidas_palo_balsa.png)
![The neighbor's fire and its cups, for one and for four, by day, at night and in fog: today's drawings](boards/medidas_palo_vecino.png)
![By day at the neighbor's fire](boards/medidas_palo_pantalla_dia.png)
![At night, home with the last half of the last stick, and the fire laid](boards/medidas_palo_pantalla_noche.png)

Painter: `python3 -I docs/v2/art/painters/medidas_palo.py`. It prints whatever breaks the art rules and then returns 1. The board aboard reads `sheets/hueco_balsa.png`, so run `painters/medidas_hueco.py` ([balsa-de-segunda-mano](balsa-de-segunda-mano.md)) first when that one changes.

**Today** (`la-candela-viva`) `HeldLight` draws a lit torch or lamp low in the hand, `LaidLight` the flame of one set down, `FireLook` the fire, `FireOut` its end and `SmokeColumn` the smoke, all from `fx/candela.png`. A run without this medida keeps every bit of it. With the medida, and only with it, what burns is held up, and what does not hangs.

It was tried in the running game: four bodies walking, running, crouching, wading, at work, asleep, fallen and dragged, by day, at night, in fog and in rain, and on a raft at sea. What came after that has been seen on these boards only: the lamp's wire, the torch's white rag, the sandy stick, and the last half held away from the head.

## How it is told at a glance

- **Lit: the arm is up. Not lit: the arm hangs.** That is seen before any colour.
- **How high the flame is says how much there is.** Over the head: another stick behind this one. At the brow: the last one. At the cheek, and at arm's length: its last half (5 s).
- **A stick is thin, sandy and crooked, with a twig.** A torch is straight, with a dirty white rag. A lamp is a wide tin under a wire.

## The drawings

Places are in pixels from the body's point (its feet) to the cell's top left, looking right, down or up. Left is right mirrored: x becomes -x minus the cell's width.

**New**, fifteen cells and an arm:

| What | Sheet and cells | Becomes | Copied by | Anchor | Over and under | Faces, flip |
| --- | --- | --- | --- | --- | --- | --- |
| Held up, burning | `sheets/palo_mano.png`: cells of 16×22 at x 0 `entero`, 16 `ultimo`, 32 `cabo`, 48 `mechon` (torch), 64 `chismosa` | `game/assets/art/fx/palo_mano.png`, `palo_mano_frames.tres` | `mood_fx.json` | pixel (5, 17) is the fist's top left: "The hand up" | behind the body, hat and fist | one picture for every way; flipped with the body to the left |
| The arm that holds it | no sheet: `painters/gestures_medidas_palo.txt` | pasted at the end of `tools/art/gestures.txt` | `gestures.py` | the body's | the arm over what they wear | `palo` 6 frames, `corre` 6, `agacha` 2; and for `cabo` alone, the arm stretched out, `cabo` 6 and `cabobajo` 2; each down, side and up; the pace is the pose's own (`PlayerPose.fps`) |
| Not lit, in the hand | `sheets/palo_bajo.png`: cells of 20×22 at x 0 stick, 20 stick to a side, 40 torch, 60 torch to a side, 80 lamp | `fx/palo_bajo.png`, `palo_bajo_frames.tres` | `mood_fx.json` | the hand is at (4, 12): "The hand down" | over the body | flipped with the body |
| On the ground and in the bag's slot | `sheets/palo_suelo.png`: cells of 16×16: 0 torch not lit, 1 lamp not lit, 2 driftwood that burns, 3 lamp that burns | `fx/palo_suelo.png`, `palo_suelo_frames.tres` | `mood_fx.json` | as any icon: `WorldItemLook` | as any pick-up | never flip |
| A fire laid, with no flame | `sheets/candela_puesta.png`: 0, 0, 16, 16 | a sixth cell of `structures/fire.png`, look `laid` of `fire_frames.tres` | `structure_sheets.json` | the fire's | the fire's | never flip |

**Today's**, with nothing to copy: the flames `torch`, `torch_blown` and `wick`, the lamp of the raft (`lamp`), the smoke (`puff_pale`, `puff_white`) and `flame_dying`, all of `fx/candela.png`; the icons of a torch that burns, and of driftwood that does not; the neighbor's fire (`structures/fire.png`) and its cups (`items/agua_hervida.png`). The cups' points, from the fire's, in the order the players are counted: (17, 1), (-17, 1), (9, 11), (-9, 11). Alone, only the first.

**The rows.** The first three go in `mood_fx.json`, with the sheets in `tools/art/fixes/mood/`; the last is one more frame at the end of the row of `structures/fire.png`, with its sheet in `tools/art/fixes/structures/`.

```json
{"source": "palo_bajo.png", "to": "fx/palo_bajo.png", "frame": [20, 22], "frames": 5},
{"source": "palo_mano.png", "to": "fx/palo_mano.png", "frame": [16, 22], "frames": 5, "outline": "#000000"},
{"source": "palo_suelo.png", "to": "fx/palo_suelo.png", "frame": [16, 16], "frames": 4, "outline": "#000000"}

[{"hand": "candela_puesta.png"}]
```

Two lists ask for them: the targets in `tools/art/test_mood.py`, and the count of the fire's looks in `game/tests/unit/test_structure_art.gd` (2, now 3).

## The hand up

Where the cell of `palo_mano` goes, a place for each frame of the gesture.

| Gesture | down | side | up |
| --- | --- | --- | --- |
| `palo`: standing (frame 0) and walking | (2, -28) (2, -29) (2, -29) (2, -28) (2, -29) (2, -29) | (2, -27) (2, -28) (2, -28) (2, -27) (2, -28) (2, -28) | as down |
| `corre`: running | (2, -28) (2, -29) (2, -30) (2, -28) (2, -29) (2, -30) | (4, -27) (4, -28) (4, -29) (4, -27) (4, -28) (4, -29) | as down |
| `agacha`: crouched; frame 0 is sitting too | (2, -22) (2, -23) | (2, -21) (2, -22) | as down |
| `cabo`: the last half, standing, walking and running alike | (6, -28) (6, -29) (6, -29) (6, -28) (6, -29) (6, -29) | (6, -27) (6, -28) (6, -28) (6, -27) (6, -28) (6, -28) | as down |
| `cabobajo`: the last half, crouched or sitting | (6, -22) (6, -23) | (6, -21) (6, -22) | as down |

**The last half is held away.** The flame is at the fingers by then, so the fist goes 4 px farther out. Two pixels of ground or more stay between the flame and any hair or hat, from every side.

**In the shallows** the body stands and walks on its feet (`BodyWater`), so it has `palo` there (`cabo` for the last half): the thing and its flame go down with it, by `passage.sink_px()`. The flame never touches the water.

**The flame** is `CandelaArt.draw_flame` on this pixel of the thing's cell, two frames, 8 a second:

| Thing | Flame | Pixel |
| --- | --- | --- |
| `entero` | `torch` | (9, 3) |
| `ultimo` | `torch` | (8, 11) |
| `cabo` | `wick` | (7, 15) |
| `mechon` | `torch` | (8, 6) |
| `chismosa` | `wick` | (8, 10) |

- **Only `entero` and `mechon` are blown** (`HeldLight.blown`, as today: by a walk to a side and by a strong wind). The other three never are: blown back, they set the hair on fire.
- **As a stick ends and the next one takes**, the flame stays. The stick in the hand does not change unless it is the last.
- **With flashes reduced** every flame holds its first frame, as today.

## The hand down

Where the cell of `palo_bajo` goes, by the column of the walk (0 to 5) and of the crouch (6, 7). It is drawn over the body and leaves the hand free, so it needs no gesture: the body walks as ever.

| | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| down | (0, -17) | (-1, -19) | (-1, -20) | (0, -17) | (0, -18) | (0, -19) | (0, -18) | (0, -19) |
| side | (-6, -17) | (-2, -19) | (-1, -20) | (-6, -17) | (-8, -18) | (-9, -18) | (-2, -18) | (-2, -19) |
| up | (0, -17) | (-1, -18) | (0, -19) | (0, -17) | (0, -18) | (0, -19) | (0, -18) | (0, -19) |

- **The tip**, where it catches and where its ember glows, is this pixel of the cell: stick (15, 2), to a side (16, 2); torch (13, 3), to a side (16, 7); lamp (9, 8).
- **Running**, it is 1 px higher in frames 2 and 5, as the body is.
- **In any water, and in any gesture but a blink or a look, nothing hangs from the hand**: it would be under the sea, or in the way of the work.
- **With a heavy load** nothing hangs from it either. The stick, the torch or the lamp lies on the ground beside them with its ember, as when somebody falls ((13, -9), below), for the three seconds, and then nothing is drawn.

## It catches, it goes out

- **It catches** in the half second of the spec: nothing for 0.12 s, `wick` on the tip until 0.3 s, then `torch` (a lamp keeps `wick`). Then the arm goes up.
- **The ember of the three seconds of grace**: the thing hangs from the hand, whatever tool or food was taken in it, for the game draws none in a hand at rest. (A heavy load is the exception: "The hand down".) Four pixels on the tip in `EDGE`, `FLAME` and `HEART` of `CandelaArt`, unshaded, and a `SmokeColumn` straight up from it, `own_wind` on with no lean: `height_px` 12, `count` 1, `life_s` 0.8, `thin` 2.
- **The last stick ends**: the arm stays up (`cabo`, `cabobajo`) for 0.35 s with nothing in the fist. The stub falls from it to the ground in the first 0.2 s, and lies there the rest: two pixels, one over the other, `HEART` over `FLAME` in the air and `FLAME` over `EDGE` on the ground, unshaded. The smoke of `FireOut` starts at the fist, never at the head: its foot is pixel (6, 17) of the thing's cell.
- **It goes out in deep water**: `FireOut` where the hand went under. The foot of its smoke is on the water, (15, 2) from the body's point to a side, (12, 2) from the front and from behind. Here and as the last stick ends there is no tongue of flame (`flaming` off). The swimmer has the game's own ring round the neck (`swim_ring`).
- **It goes out in the rain**: `FireOut` where the flame stood. In all three a camp fire's smoke is too much for a hand: `count` 3 and then 2, `thin` 1 and then 2, `height_px` 15, fed for 1.1 s.
- **Rain on a flame** has nothing of its own: the wind of a squall blows it over, the drops fall across it, and a fire's white specks were lost among them.

## When no hand holds it

- **Both hands at work** (`work`, `row`, `fish`) **and asleep**: it stands planted beside them and burns on. It is the cell of `palo_mano` without the row of its foot (the lamp's whole), over the small shadow and one row of 6 px of `CandelaArt.COLD`. The cell goes at x 9; y -16 for `entero`, -15 for `ultimo` and `cabo`, -14 for the torch, -12 for the lamp. At work to a side it goes behind them, at x -19, clear of the oar. It is before the body. On a raft it is the same, stuck between two planks.
- **Fallen, dragged or carried**: it lies where the hand let go of it, with its flame, and does not follow a body that is dragged away. The icon's cell goes at (13, -9): today's torch, or cell 2 (stick) or 3 (lamp) of `palo_suelo`, with today's flame on pixel (11, 4) (`torch`), the lamp's on (8, 7) (`wick`). It has the three seconds of the spec, and then it is out.
- A blow taken, a swing, a take, a bite, a cheer, talking and blinking leave the arm up: they are not drawn while something burns in it.

## The raft's lamp

It stands on the left end of the top pole, bottom centre at (-30, -16) from the middle of the raft's picture. It is `lamp` of `candela.png`, `CandelaArt.draw` at (-30, -17), and `wick` 5 px over it, unshaded. It is at z -2 ashore and -19 at sea, the last piece of `RaftFittingsLook`, after the hole of [Balsa de segunda mano](balsa-de-segunda-mano.md) and before the flags. It burns at any hour. It never flips. Today `LaidLight` draws one on a beached raft at (4, -14), and nobody draws one at sea; with the medida that one is left out.

The lamp of whoever borrowed the raft in [y-la-balsa-otra-vez](y-la-balsa-otra-vez.md) is another one (`farol.png`, (-14, 21)) and stays where that page has it.

## Easy to undo by mistake

- **The thing is behind the body and the flame too.** Over it, the stick crosses the fingers and the hat's brim, and it floats.
- **The flame is unshaded and the stick is not.** Under the night's blue a shaded flame turns olive.
- **What is not lit leans up and out, and the stick keeps its twig and its length.** Short, or with no twig, it is a pistol or a sword; pointing down, a wrench; with a twig as long as the rest, a fork. To a side it has its own picture, which goes out under the chin and turns up: with its smoke, a gray stick that points ahead is a gun that was just fired. The wood is sandy with brown shade, never gray.
- **The last half's hand is farther out than the others.** At the place of the rest, somebody's hair is on fire.
- **The torch's rag is dirty white, wound aslant, with one thin loose end and a burnt tip, on wood grayer than any skin.** In browns and creams it is a long bare arm with its hand; round it is a maraca, all dark a mace, and with straight turns a fist in a glove.
- **The lamp has its wire closed over the flame, a tin wider than it is tall, and its orange as a label with gray all round it.** Pale glass with the orange down to the bottom, held up by somebody who runs, is a bottle of petrol. Not lit, it keeps the orange: the gray one with a dry line is the empty lamp, `chismosa_seca`, another item. It is the same lamp in the hand, up or down, and on the ground.
- **The laid fire is a tent of brown sticks on the same two logs, with straw.** Even at the top it was a rabbit, gray it was a stone. It has no red: red is the embers.

## What the code has to give

- **What each peer needs to know of a hand**: which of the three is in it, lit, ember or not; and for a stick, whether another is behind it and whether the last one is past its half. One small number a player, with the marks the host already sends.
- **`HeldLight`**: with the medida on, the places of this page in place of `HANDS` and `STICK_TIPS`, `show_behind_parent` true for every way, and the planted and the lying ones with it false. Today it hides for whoever sleeps or lies down.
- **A second child of `PlayerLook`**, after the sprite, for what is not lit, with its ember.
- **`PlayerLook`**: while something burns in the hand, `palo_` for standing and walking, `corre_` for running, `agacha_` for crouching, crawling and sitting, as `carry_` is swapped in today for whoever hauls; for the last half of the last stick `cabo_` for the first two and `cabobajo_` for the third; and no `BodyGesture` but `work`, `row` and `fish`.
- **Names, bars, words and prompts go up** while the arm is up: lower edge at y -38, crouched -32. One place does them all, `BodyLook.head_anchor_y()`. A bird on a head keeps the real one (`CreatureLook`).
- **The stick as a light**: `LightKeeper` gives it the torch's colour at its 3 tiles, by day too.
- **`LaidLight`** only over what is `WorldItem.lit`; **`WorldItemLook` and the bag's slots** take the cells of `palo_suelo` for what is not, and for driftwood and a lamp that burn.
- **`StructureLook`** shows `laid` in place of the stake once the wood and the tinder are in.
- **The cost**: 66 more cells on every look's sheet, about 270 KB each.

## What of the spec it answers

"A stick that burns in the hand, drawn in every body and facing" (task 2.3): man and woman, the three skins, the four players as they start and the widest things won for the head, each frame checked by the painter for a closed outline. A lamp and a torch that lie or hang unlit (D13). The catch in half a second, the last piece, its half, and why it went out (`medidas`, "Fire comes from fire"). The fire laid that waits. One's own hands and a friend's look the same, alone or with four. Yunior never holds one: `LightKeeper` lights the hands of players only, and his hand is 3 px lower than these tables.

## Decided here

- **The amount is told by height, not by a bar or a colour.**
- **The viewer's right hand**, from the front and from behind, because today's flame is there.
- **Three looks of the stick and not a stick that shrinks**: a full one from a last one is a yes or no.
