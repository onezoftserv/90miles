# Y la balsa, otra vez: the booby, her egg, her nest and the three gulls

![Her frames beside a person and the game's own booby, the gulls, by day, at night and in fog](boards/boba_poses.png)

Row 1: the game's booby standing, then her: awake, asleep, honking. Row 2: her flight with the egg. Rows 3 to 5: her again, the game's gull, and its two frames of laughing.

![Her nest, step by step, on sand, scrub and rock, at night and in fog](boards/boba_nido.png)

The strip on top is the game's own size. Then five times it: the four steps, and her in the last, awake and asleep.

![On the raft, bare and with every fitting, leaning both ways, by day, at night and in fog](boards/boba_balsa.png)
![The first sight of her, by day](boards/boba_pantalla_dia.png)
![The first sight of her, at night](boards/boba_pantalla_noche.png)
![What is said and what the raft's prompt says, with her in sight](boards/boba_pantalla_palabras.png)

Painter: `python3 -I docs/v2/art/painters/animales.py`. It prints whatever breaks the art rules and then returns 1. The clerk, the seller and the raft of the first half are in `y-la-balsa.md`.

## The drawings

| What | Sheet and cell (x, y, w, h) | Animation and frames | Anchor | Over and under |
| --- | --- | --- | --- | --- |
| Awake on her egg | `sheets/boba.png` 0, 0, 38, 28 | `idle`, 1 | the game's booby's: the cell centred on her point, its foot 6 px under it | y-sorted on her point |
| Asleep on it, her head turned back | 38, 0, 38, 28 | `sleep`, 1 | the same | the same |
| Honking | 76, 0, 38, 28 | `honk`: this, awake, this, 0.23 s each, once | the same | the same |
| Flying with the egg in her feet | 114, 152, 190 and 228, 0, 38, 28 | `move`, 4, 0.125 s each | the same, raised 9 px by the look | as any bird on the wing |
| The nest: three twigs; half a ring; a ring with grass; one she fits in | `sheets/nido_boba.png` 0, 36, 72 and 108, 0, 36, 24 | 1 each | corner 18 px left of the middle of its tile and 14 over it | z −1, flat on the ground, as `TurtleNest` |
| The near rim of the last one | 144, 0, 36, 24 | 1 | the same corner | over her, for as long as she sits in it |
| A gull laughing | `sheets/seagull_laugh.png` 0 and 16, 0, 16, 16 | `laugh`, 2, 0.17 s each | the game's gull's | the game's gull's |

She and the gulls look right and are mirrored by the way they face, as every creature. The nest is never flipped.

**Where each goes in the game**

| File | Becomes | Copied by |
| --- | --- | --- |
| `sheets/boba.png`, `sheets/seagull_laugh.png` | `tools/art/fixes/creatures/`, then `game/assets/art/creatures/` | `creature_sheets.json`, below |
| `data/boba_frames.tres` | `game/assets/art/creatures/boba_frames.tres` | by hand |
| `data/seagull_frames.tres` | the same name there, over the game's: that file whole, with `laugh` at the end | by hand |
| `sheets/nido_boba.png` | `tools/art/fixes/structures/`, then `game/assets/art/structures/` | `structure_sheets.json`, below |
| `data/nido_boba_frames.tres` | beside it: `step_0` to `step_3`, and `rim` | by hand |

Tried with both tools: they give back the same bytes. In the list of `tools/art/test_creatures.py`, `boba` goes after `boa` and `seagull_laugh` after `seagull_flight`.

**Credits.** She and her nest are our own work: say so in the `License.txt` of the two `fixes` folders and of `creatures/` and `structures/`. **The laughing gull is not all ours**: its head is new, but its body is the one of the game's gull (Tiny, Tiny Heroes - Animals, Kacper Woźniak, CC BY 4.0). It goes in that pack's block of `game/assets/art/creatures/License.txt`, and `art/creatures/seagull_laugh.png` in the Seagull row of `game/assets/CREDITS.md`.

```json
{"id": "boba", "size": [266, 28], "cell": [38, 28], "layers": [{"hand": "boba.png"}], "rim": true,
 "outline": "#000000"},
{"id": "seagull_laugh", "size": [32, 16], "cell": [16, 16], "layers": [{"hand": "seagull_laugh.png"}], "rim": true,
 "outline": "#000000"}
```

```json
{"out": "structures/nido_boba.png", "frame": [36, 24],
 "frames": [[{"hand": "nido_boba.png", "rect": [0, 0, 36, 24]}], [{"hand": "nido_boba.png", "rect": [36, 0, 36, 24]}],
            [{"hand": "nido_boba.png", "rect": [72, 0, 36, 24]}], [{"hand": "nido_boba.png", "rect": [108, 0, 36, 24]}],
            [{"hand": "nido_boba.png", "rect": [144, 0, 36, 24]}]],
 "loose": [{"rows": [16, 17], "colours": ["#8f563b", "#595652", "#cdc5b3", "#663931", "#9badb7", "#d9a066", "#ffffff"]}]}
```

The loose colours are the top of the near rim, which is cut out of the nest and has no dark line there on purpose. The same goes into `LOOSE` of `game/tests/unit/test_art_tracked.gd`:

```gdscript
const TWIGS: PackedStringArray = ["8f563b", "595652", "cdc5b3", "663931", "9badb7", "d9a066", "ffffff"]
"res://assets/art/structures/nido_boba.png": [[16, 17, TWIGS]],
```

**Her entry in `creature_art.tres`** is the one of `pajaro_bobo`, copied for the id `boba`, with no shadow while she sits. `move` keeps the order of the game's flight, so `glide_frame` 3 is still the glide.

## On the raft

- **Her point is 40 px from the raft's place towards the side it leans to, and 28 px over it.** That is the middle of the deck, 4 px further out than its centre, so that the stove or the box in front covers nothing but the end of her tail.
- **She faces the way the raft leans**: right on a raft that leans east. Her egg is then on the free side.
- **By day** she is a dark bird on the turquoise door in the middle of the planks, with a pale egg on the planks before her: 34 px from her tail to the far side of the egg.
- **At night she is seen from the landing**: her egg clears a circle of 40 px, its middle 10 px over her point, which adds no light and no colour. Without it the dark leaves nothing of a dark bird on a dark raft. It is drawing only: a `glints()` in the group `night_glints`, as `WindowLights` has it. Nobody is found, warmed or kept safe by it. The nest has none.
- **The raft's prompt ends 45 px over the raft's place while she is on it**, a pixel clear of her bill. At the usual 12 (`InteractPrompt.RISE_PX`) its rows lie over her and over the egg they are about.
- **What is said keeps clear of her.** The first words come from within 6 tiles, 30 px over whoever says them, and their window falls on her as often as not. Her cell (38×28) goes among the rects `CallWindows` avoids, and the window ends a pixel over it, as in the first of the two screens.

## The nest

- **In the tile the card picks**, one drawing a step: 0, 1, 2 and 3 things put in it.
- **She sits in it with her point on the middle of that tile**, the same anchor as on the deck. The near rim goes over her: a centred `Sprite2D` at (0, −2), the last child of her look.
- **She comes down facing the raft**, awake; once everybody is 6 tiles away she sleeps there too.

## The gulls

The game's own gull standing, `idle_side` and the rest. None of its frames opens its bill, so the two of `laugh` are new, in its cell, hand and colours: the head thrown up with the bill open and the eyes shut, and the head down with the back shaken. They go round while `gull_laugh` sounds (1.1 s), the gull turned towards the raft. `seagull_frames.tres` gains the animation `laugh`, over this sheet: 2 frames, loop, speed 6. Any gull may laugh; only these three do.

## What the code has to give

- `honk` played on her look when the raft is pressed, with `booby_honk` (0.7 s).
- `laugh` played on the gull's look with `gull_laugh`.
- Her `facing`, set by the raft's side as she is spawned.
- Her glint, only while she is on the raft.
- The place for the prompt that every target of v2 has (`README.md`): 45 for the raft's while she is on it.
- Her cell among the rects `CallWindows` avoids.
- The near rim over her while she is in the nest, and no shadow while she sits.

## Easy to undo by mistake

- **The egg is taller than it is wide, pointed at the top, and has its black line all round, against her too.** A booby does have a white breast: round, or with no line there, the egg is that and nothing else.
- **It stands before her breast, at the side she faces, and all of it is past her outline.** Under her nobody sees it, and there is only a bird on a raft.
- **Sitting, nothing else of her under the bill is pale.** The white belly of the bird at sea is not drawn: one strip of it, and the egg is the front of it.
- **The front of her breast is lighter than the shade beside it**: the egg throws the sun back on it. In the shade's own tone the black line between the two is lost.
- **The whole back of her neck shows while she sleeps**, looped over her back with the shut eye and the end of the bill in the feathers. Without the loop she is a coconut.
- **One yellow foot at each side of the egg as she flies.** With both in front it is a yolk.
- **No wing lifted over her, no nest under her on the deck.** She sits on the raft as if it were hers.
- **The nest's twigs lie along the ring.** Pointing outwards they are a crown of thorns.
- **The line round the nest is dark plum, not black**: it is a thing and she is an animal, and with her in it both must be read.
- **The feather is thin, leans out and has a grey quill.** Wide, it is a butterfly.
- **The newspaper has two grey lines and no letter.**
- **The first step is three twigs that do not touch.** It has to be a disgrace.

## What of the spec it answers

- `art-pass`, "The raft out there, the nest and the rollers": her two frames, the egg under her as she flies, the nest in four steps, and the bird's first sight at 640×360 by day and at night. The other two first sights belong to the page of the raft out there.
- `creatures-ai`, "The booby and the three gulls": asleep, awake and honking are three drawings; her egg is part of each; she is told from the booby at sea because that one stands.

## Decided here

- **A sheet of her own, not two cells more in `pajaro_bobo.png`.** She has an id, a look file and a way to fly that the bird at sea has not.
- **A third frame, honking.** She honks at every press on the raft, and with a shut bill the sound was somebody else's.
- **She sits, with her egg, 34 px long.** The nest is 35, so the two fit in it and nobody else does.
- **Two frames of laughing.** The three are a joke about being laughed at, and the prompt sends the player to whoever laughs next.
- **Her nest has no glint at night.** The prompt says how many steps and to which side; looking for it is the errand.
