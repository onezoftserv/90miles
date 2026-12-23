# ¿Hay puesto?: the pig, Treinta y Uno

![Every frame beside a person: lying, standing, nervous, scratched, and swimming beside his owner](boards/puerco_poses.png)

Row 1: the two frames lying, the two standing. Row 2: the two nervous, the two scratched. Row 3: both frames swimming.

![On the deck: calm, nervous and scratched, with one rider and with four, by day, at night and in fog](boards/puerco_balsa.png)

Rows 1 and 2: calm, nervous, scratched, on the bare raft with one rider and on the fitted one with four. Rows 3 and 4: calm, then both nervous frames.

![Beside his owner at the arrow: lying, up, at night and in fog, on both sides of the post](boards/puerco_flecha.png)
![At sea by day: calm, and nervous with all the words there can be](boards/puerco_pantalla_dia.png)
![At night: calm, and nervous](boards/puerco_pantalla_noche.png)
![In fog: calm, and nervous](boards/puerco_pantalla_niebla.png)

Black and white, happy to be aboard, and with no idea what December is. His owner, the rope and where the two wait are in `hay-puesto.md`.

Painter: `python3 -I docs/v2/art/painters/animales.py`, after `pasajeros.py`, whose man is in these boards. It prints whatever breaks the art rules and then returns 1.

## The drawings

One sheet, `sheets/puerco.png` (320×24, cells of 32×24), which becomes `game/assets/art/creatures/puerco.png` by the row below. `data/puerco_frames.tres` becomes `puerco_frames.tres` beside it, by hand. The black line under his trotters is on row 22 of every dry cell; swimming, the first wet row is 17. He looks right in all of them.

| What | Animation | Cells (x, y, w, h) | Frames | Size with his line |
| --- | --- | --- | --- | --- |
| Lying down, calm | `lies` | 0, 0 and 32, 0, 32, 24 | 2, 0.8 s each: he breathes | 29×13 |
| Standing | `stands` | 64, 0 and 96, 0 | 2, 0.7 s each: the tail | 27×17 |
| Nervous: up, trotters together, ears back, tail straight up, eye wide, then in the air | `nervous` | 128, 0 and 160, 0 | 2, 0.2 s each | 25×21, and 3 px higher in the air |
| Scratched: one eye shut, tongue out, a back leg going | `scratched` | 192, 0 and 224, 0 | 2, 0.125 s each | 28×19 |
| Swimming, snout up | `swims` | 256, 0 and 288, 0 | 2, 0.5 s each; the second is 1 px lower | 27×11 over the water, then 27×10 |

**Which one, when**

- `lies`: aboard, for as long as he is calm; and beside his owner while the owner sits.
- `stands`: ashore only, when his owner stands: the arrow points their way, or they have landed.
- `nervous`: from the moment it starts until he is calm.
- `scratched`: while somebody holds at him. Let go too soon, and he is `nervous` again.
- The squeal: the second frame of `nervous` held for as long as the sound lasts, then `lies`.
- `swims`: once the vessel has broken.

**Where**, for a centred `Sprite2D`

| Where | Place | Over and under | Flip |
| --- | --- | --- | --- |
| On the deck | (1, 2) from the deck's centre, moved by `CrossingRide.at` like everything on the planks (cell's top left corner at (−15, −10)) | z −18, added after `Companions`: over the deck, its fittings, the mast's foot and the stove; under every rider | only `scratched`, and only when whoever scratches is east of the centre: then the head is on the other side |
| His owner sits, at the right of the post | (18, −7) from his owner's point (corner at (2, −19)) | right before his owner, whose arm lies over him | mirrored: his head is in his owner's lap |
| His owner stands, at the right of the post | (15, −6) from his owner's point (corner at (−1, −18)) | right after his owner, over the end of the rope | mirrored |
| The same two, at the left of the post | (−18, −7) and (−15, −6) | the same | as drawn |
| In the sea | (25, −1) from his owner's point (corner at (9, −13)) | as his owner | as drawn |

**Shadows.** Ashore the game's `shadow_23x5`, on (18, 0) from his owner's point lying and (15, 1) standing, with the sign of the side. On the deck and in the sea, none.

**In the sea** the cell brings its own water: foam on the line and his belly under it, with no black line there. Do not put `waterline.gdshader` on him, or he is cut twice.

**The row that copies the sheet**, for `tools/art/creature_sheets.json`, with the sheet as `tools/art/fixes/creatures/puerco.png`. Tried: it gives back the same bytes. Its id goes into the list of `tools/art/test_creatures.py` after `platino`, and `puerco_frames.tres` is what names the sheet. It is our own work: say so in the `License.txt` of `tools/art/fixes/creatures/` and of `game/assets/art/creatures/`.

```json
{"id": "puerco", "size": [320, 24], "cell": [32, 24], "layers": [{"hand": "puerco.png"}], "rim": true,
 "outline": "#000000",
 "loose": [{"rows": [17, 21], "colours": ["#ffffff", "#cbdbfc", "#8be8e0", "#45a9cf", "#1f649c"]}]}
```

And the line for `LOOSE` in `game/tests/unit/test_art_tracked.gd`, for the water he swims in:

```gdscript
const WATER: PackedStringArray = ["ffffff", "cbdbfc", "8be8e0", "45a9cf", "1f649c"]  # if it is not there yet
"res://assets/art/creatures/puerco.png": [[17, 21, WATER]],
```

He is no creature: no `CreatureData` and no entry in `creature_art.tres`.

## On the deck

- **Told from calm by his outline alone.** Lying he is a low loaf of 13 px. Nervous he is 21 px tall, on two thin pairs of legs with air under him, his tail a mast, and he jumps 3 px every 0.4 s. At night and in fog his white and that jump still show.
- **Where the riders start with him aboard**, in their order, from the deck's centre: (−14, −4), (14, 1), (29, −7) and (−29, −7). Each is 7 to 13 px from a paddle and nearer to it than to the pig, the stove, the mast or Felo's thing. Nobody's face is behind another rider, and those of the two end seats are seen. With four riders and two companions or more, his owner, in the raft's north-west corner, is behind the fourth until that one takes a step.
- **What covers him:** the riders. The one who starts at (14, 1) hides 3 columns of his snout, and the one at (−14, −4), while he is nervous, his tail and the back of his rump. The eye, the ear and the air under him stay in sight.
- **What he covers:** 10 to 16 px of the stove's right edge, never its flame; while he is nervous, the elbow of whoever has the third seat, (−18, −5); and of a leak at (±8, 8) the jet, but not the drop that marks it, except for a third of it at the top of his jump.
- **The prompt goes under the rider**, its top 14 px under their feet, and what his owner says goes under the vessel, out from it. `puerco_pantalla_dia.png` has the row, the prompt and the words up at once: they cover the tank and the pontoons, and neither the pig nor a face.
- **Whoever scratches** plays the game's `work_side`, facing him.

## What the code has to give

- `CrossingPasajeroLook`: the pig's sprite, its animation from what the host says (calm, nervous, held, squealed, broken), and the flip while he is scratched.
- Its node after `Companions` in the crossing, at the same z, −18.
- `InteractPrompt.vessel_key` knows `RescuePoint` alone: teach it `PuercoPoint`, as `felo-y-el-tareco` asks for `TarecoPoint`. Without it the prompt lies over the pig and the player's face.
- Ashore, the pig drawn by his owner's look: behind him while he sits, before him while he stands.

## Easy to undo by mistake

- **Aboard he never stands while he is calm.** Standing and nervous are too near each other at the game's size; lying and nervous are not.
- **Two black ends and a white middle.** All white he is a sheep; with a black middle his legs are lost on planks at night.
- **The white round his eye when he is nervous is 4 px wide.** One pixel less and it is his everyday eye.
- **His mouth turns up at the corner in every pose but the nervous one.** He is the happiest of the three.
- **Scratched, he turns his face to the player.** From the side, one shut eye is one pixel.
- **The tail is a ring with a dark middle.** Filled in, it is a bow; and nobody puts a bow on this pig.
- **No price, ribbon, tag or mark, and nothing of a kitchen near him.** The joke is that everybody knows but him.
- **The rope is his owner's drawing** (`item_soga_puerco`). A second rope here would make two.

## What of the spec it answers

`art-pass`, "The passengers and the pig": own work, black and white, a tile and a half long and one high, five poses, no price, no ribbon, no mark; the nervous pose told from the others without its sound by day, at night and in fog. "Solo at the paddle": `puerco_balsa.png`, first two pictures of row 1, and the three screens.

## Decided here

- **27×17 px with his line, 25×15 without it**, against people of 28: a real pig, not a piglet.
- **`stands` is for the beach**, so that aboard a pig on his feet always means one thing.
- **The squeal has no frame of its own.** It lasts less than a second and is heard.
- **He lies 12 px under the middle of the deck** and not on it, so that whoever starts beside him does not stand on his back.
- **He swims ahead of his owner.** Between the two, everybody can see who is being pulled.
