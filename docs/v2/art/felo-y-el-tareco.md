# Felo y el tareco: Felo, his sign and his six things

![The six beside a person, by day, at night and in fog](boards/felo_cosas.png)

Left to right: the barber's chair, the bike with no wheels, the mattress, the toilet, the yacht backdrop, the bust.

![Felo from every side, walking and crouching, beside Tito, Eusebio, Garrido and Papo; his six signs](boards/felo_quien.png)
![Felo between his sign and each thing on the beach](boards/felo_playa.png)
![The six tied, and the mattress after a squall](boards/felo_sogas.png)
![Each thing on a raft with every fitting, four riders and two companions](boards/felo_balsa.png)
![The three used by hand: with everybody and two leaks, then alone, frame by frame](boards/felo_a_mano.png)
![The words over each thing while it is loose](boards/felo_sin_amarrar.png)
![Overboard: both frames, by night, and a second and a half of the backdrop falling astern](boards/felo_al_agua.png)
![The crescent, the player ten tiles away](boards/felo_pantalla.png)
![The same ten tiles with each of the six](boards/felo_a_diez_pasos.png)
![At sea, everything aboard and one in the chair](boards/felo_pantalla_mar.png)
![By night, the toilet thrown over for the cutter](boards/felo_pantalla_taza.png)
![By night, the backdrop open while the captain is waved on](boards/felo_pantalla_yate.png)

Design only: nothing here is in the game yet. Spec: `openspec/changes/felo-y-el-tareco/`. Painter: `python3 -I docs/v2/art/painters/felo.py`. It prints whatever breaks the art rules and then returns 1.

## The drawings

Every cell of `tareco.png` and `tareco_soga.png` is 40×40 and stands on the same point: **put the cell's top left corner 20 px left of the point and 38 px above it** (a centred `Sprite2D` at (0, −18), or `PropLook.draw` with a foot of 2). The dark line (`#222034`, as every structure of the game has) under the thing then falls on the point's own row, on the beach and on the deck. All of it lies in columns 8 to 31 and rows 7 to 38 (the open backdrop, columns 4 to 35).

| What | Sheet and cell (x, y, w, h) | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The chair, `sillon` | `sheets/tareco.png` 0, 0, 40, 40 | 1 | beach: y-sorted on its point. Deck: z −20, added after `Deck` | front; never flip (one towel, one lever) |
| The bike, `bicicleta` | 40, 0, 40, 40 | 1 | the same | right; never flip |
| The mattress, `colchon` | 80, 0, 40, 40 | 1 | the same | foot to the left; never flip |
| The toilet, `taza` | 120, 0, 40, 40 | 1 | the same | front; never flip |
| The backdrop open, `telon` | 160, 0, 40, 40 | 1 | the same: on the beach, and on the deck only while the cutter speaks of the yacht | front; never flip |
| The bust, `busto` | 200, 0, 40, 40 | 1 | the same | front; never flip |
| The backdrop rolled, `telon_enrollado` | 240, 0, 40, 40 | 1 | the same, deck only | front; never flip |
| Before whoever sits, `sillon_delante`: both arms, the barber's cloth | 280, 0, 40, 40 | 1 | child of that rider's look, after its sprite | as the chair |
| Before whoever pedals, `bicicleta_delante_1`, `_2`: the near crank, the water of the pump | 320, 0 and 360, 0, 40, 40 | 2, 0.3 s each, in step with the legs | the same | as the bike |
| Over whoever sleeps, `colchon_manta_1`, `_2`: a flowered blanket from the chin down, whose chest rises | 400, 0 and 440, 0, 40, 40 | 2, at `PlayerPose.NAP_FPS` (0.7 a second) | the same | as the mattress |
| The mattress after a squall, `colchon_mojado` | 480, 0, 40, 40 | 1 | in the place of `colchon` once a squall has hit it (`tareco:gastado`), on the deck and ashore | as the mattress |
| The rope | `sheets/tareco_soga.png` 0, 40, 80, 120, 160, 200 (y 0, 40, 40): chair, bike, mattress, toilet, rolled backdrop, bust | 1 | right after the thing, same z; under a rider and what goes before them | as the thing |
| In the sea | `sheets/tareco_flota.png`, 40×40, two cells a thing: chair 0 and 40, bike 80 and 120, mattress 160 and 200, toilet 240 and 280, backdrop 320 and 360, bust 400 and 440 | 2, 0.6 s each | z −29 | as the thing |
| The sign | `sheets/cartel_felo.png` 0, 26, 52, 78, 104, 130 (y 0, 26, 30): `sillon`, `bicicleta`, `colchon`, `taza`, `telon`, `busto` | 1 | y-sorted; bottom centre on its origin, as every `IslandSign` | front; never flip |
| Felo's head | `sheets/people/hair_felo.png`, 320×128, cells of 32×32 | the body's own | look layer 2 | the body's |
| Felo's clothes | `sheets/people/outfit_felo.png`, the same | the body's own | look layer 1 | the body's |

**Where each goes in the game**

| File | Becomes | Copied by |
| --- | --- | --- |
| `sheets/tareco.png`, `tareco_soga.png`, `tareco_flota.png`, `cartel_felo.png` | the same names in `tools/art/fixes/structures/`, then `game/assets/art/structures/` | `structure_sheets.json`, "sheets": the rows below |
| `data/tareco_frames.tres`, which names the first three | the same folder | by hand |
| `data/cartel_felo.txt`: the sign's six cells as `AtlasTexture`s and their keys in `sign_looks` | `structure_art.tres` | pasted |
| `sheets/people/hair_felo.png`, `outfit_felo.png` | `game/assets/art/characters/parts/` | `companions.json`: the "parts" and the "clothes" of `docs/v2/art/painters/people_felo.json`, pasted as they are |
| `hair_felo.tres`, `outfit_felo.tres` beside them | the same folder | by hand |
| `data/felo.tres` | `game/scenes/npc/looks/felo.tres` | by hand |

The two ids also go into the [closed lists](README.md): `hair_felo` (`COMPANION_PARTS`), `outfit_felo` (`CLOTHES`), and both in `SHIPPED`. Tried with both tools: they give back the same bytes.

One row a sheet, one frame a cell: `{"out": "structures/tareco.png", "frame": [40, 40], "frames": [[{"hand": "tareco.png", "rect": [0, 0, 40, 40]}], ...]}`, 13 frames; `tareco_soga.png` the same with 6 and `tareco_flota.png` with 12; `cartel_felo.png` with `"frame": [26, 30]` and 6. Two of them also need their `loose`, or the tool paints a dark line on the pump's water, on the bare mattress over the blanket and on the foam. For `tareco.png`:

```json
"loose": [{"rows": [19, 23], "colours": ["#ffffff", "#fae8c4", "#4a85a8"]},
          {"rows": [32, 34], "colours": ["#5fcde4", "#8fe0f0", "#ffffff"]}]
```

and for `tareco_flota.png`:

```json
"loose": [{"rows": [28, 35], "colours": ["#ffffff", "#cbdbfc", "#8be8e0", "#45a9cf", "#1f649c"]}]
```

With the same rows and colours both go into `LOOSE` of `test_art_tracked.gd`.

**The looks of `tareco_frames.tres`.** One file serves the beach, the deck and the sea:

- Each cell of `tareco.png` has the name it has in the table. `bicicleta_delante` and `colchon_manta` are one look each, of two frames: `_1` and `_2` in the table are its first and its second.
- A rope is `sillon_soga`, `bicicleta_soga`, `colchon_soga`, `taza_soga`, `telon_soga` or `busto_soga`.
- A thing in the sea is `sillon_mar`, `bicicleta_mar`, `colchon_mar`, `taza_mar`, `telon_mar` or `busto_mar`, of two frames.

The two frames of a look have their seconds in the file. The clock is the crossing's or the legs', so `TarecoLook` takes the frame by its number and does not play the look.

**The keys of the signs** in `sign_looks` are `cartel_sillon`, `cartel_bicicleta`, `cartel_colchon`, `cartel_taza`, `cartel_telon` and `cartel_busto`.

**Credits.** It is our own work, to name in the `License.txt` of `tools/art/fixes/structures/`, and of `structures/` and `characters/parts/` in `game/assets/art/`. Only `outfit_felo` is cut from MetroCity's, so in `characters/parts/` it goes in its block.

**Shadows.** On the beach: `DropShadow.Size.LYING` (23×5) under a thing, the sign's own (`island_sign`), and the usual one under Felo. On the deck none.

**Once tied, its rope is drawn ashore too,** where the thing lies by the raft; but not on the backdrop, which is open there.

**Carried by two.** The 4 px lift of `HeavyLoad.LIFT_PX`, for the thing and its rope. The shadow stays down.

## On the beach

- **Felo between his sign and his thing.** The thing on his own row, two tiles west or east of him. The sign on his other side, two tiles away: on his row, or up to two tiles higher if a crown covers that cell. Never the sign in the thing's column: together they read as one object. Between any two there are 5 px of sand or more: his moustache takes 22 px, columns 5 to 26 of his cell.
- **On cells that no crown covers.** On the crescent: Felo (376, 584), at the foot of the fourth palm; the thing (344, 584); the sign (408, 552). There the crowns of the two palms with nests cover the cells to his right and under him, so west is the thing's only side.
- **The prompt over each**, its bottom edge this many px over the point, 2 px clear of the drawing: Felo 27, the sign 32; chair, toilet, backdrop and bust 33, bike 30, mattress 27. At the usual 12 (`InteractPrompt.RISE_PX`) it lies on his forehead, on the toilet's seat and on the drawing of the sign.
- **Nothing green shows under the thing nor behind it.** What grows there is of two kinds. The low plants and the trees are `GrowthView`'s: the thing's `Sprite2D` goes into its group `LAID_GROUP` (`laid_on_growth`), as the other balseros' raft does, and they are gone where its cell lies when it joins (each picture is looked at once, so it joins with its texture on and in its place). The round bushes are ground (`Terrain.SCRUB`, the layer `Brush` of `TerrainView`), and that group leaves them: on the cells whose middle the thing's 40×40 cell covers they are not drawn for as long as it lies there. Drawing only: whoever crouches there hides as always.
- The sign's `Still` goes into the same group, and nothing grows up behind its board; grass at the foot of the post may stay. On the crescent the thing's cell covers four bushes, at (344, 552), (328, 568), (328, 584) and (344, 584), and the sign none. `felo_pantalla.png` and `felo_a_diez_pasos.png` are laid on an island that has the four; `merengue_pantalla_playa.png` shows the place without them.
- Felo speaks in the talk panel, and his sign in the sign note: neither has a bubble.

## On the raft

It stands on (18, −12) from the deck's centre (its press is asked 2 px behind, at (18, −14), or the fourth rider would start nearer to it than to the paddle), moved by `CrossingRide.at` like everything on the planks. With the anchor above, the thing stands on columns 6 to 29 and rows −43 to −12 of the deck: 4 px in from its north edge, up and out over the sea, behind everybody.

| Order, back to front | z |
| --- | --- |
| awning and sail behind the mast | −24, −23 |
| deck | −20 |
| **the thing, then its rope** | −20, after `Deck` |
| weed, the jets and drops of the leaks | −19 |
| companions, mast, stove | −18 |
| riders, by their row | 0 |

**The backdrop goes rolled** and stands open in two moments: ashore, and at sea from the moment the cutter takes it for a yacht and for as long as its line ("¡Adelante, capitán! ¡Bonito yate!") is up. The open cell stands on the same point, without its rope, and covers only sea and awning.

**"¡Sin amarrar!"** is a `SpeechBubble` under a `Node2D`, whose place from the point is a number of each thing. The tail then ends 2 px over the top of its picture and covers none of it.

| `sillon` | `bicicleta` | `colchon` | `taza` | `telon` (rolled) | `busto` |
| --- | --- | --- | --- | --- | --- |
| (0, −21) | (6, −18) | (−9, −15) | (−2, −21) | (4, −21) | (1, −21) |

**Whoever uses it.** Their body stays on the point and only its sprite moves (the sprite's position, not the look's: `ride_px` has that one). So they sort behind the four starting places. Their name and what they say move with the sprite. Their shadow is hidden meanwhile, or it lies on the thing.

| Thing | Cell of the person (column, row of 32×32) | Move the sprite | Before it |
| --- | --- | --- | --- |
| chair | standing, front (0, 0) | (0, −7) | `sillon_delante` |
| bike | `walk_side`, columns 1 and 4 of row 1, 0.3 s each, facing right | (−3, −17) | `bicicleta_delante_1` with column 1, `_2` with column 4 |
| mattress | lying with the eyes shut, (2, 3), head to the right, with the 3 px that the game lowers whoever lies (`PlayerPose.LIE_DROP_PX`) | (1, −9) | `colchon_manta_1`, `_2` |

What goes before them keeps the thing's anchor and does not move with the sprite. It is a child of that rider's look, after its sprite, as `bush_front` is: at a z of its own above 0 it would cover whoever stands in front.

**The drops of the two leaks beside it** ((8, −8) and (24, −8)) are drawn once more over whoever uses the thing, for as long as they do, 6 px lower than their place: at their place they are two boxing gloves.

## Overboard

What a swell or a squall takes, and the toilet that somebody throws over, is seen in the sea until it is out of sight: the thing cut at the water, a line of foam, its dark foot under it. The chair sits in the water with its arms dry, the bike rides on with nobody on it, the mattress lies flat, the toilet has water at last and slops it, the backdrop opens so that its yacht sails, the bust is in up to its nose, eyes shut.

- **Anchor:** the left top corner of column 20, row 31, the first wet row: the cell's top left corner goes 20 px left of the point and 31 above it (a centred `Sprite2D` at (0, −11)).
- **Where:** it falls in at (74, 12) from the deck's centre, and the toilet for the cutter at (74, 12) or (−74, 12), the cutter's side. The picture never flips.
- **When:** first the game's splash (`SeaThrows.splash`), its foot on that point; the thing 0.2 s later. It goes astern at `Crossing.beat_speed_px()` (35.2 px a second) and is off the sea after about 5.5 s; then it is freed. The two frames go by the crossing's clock, 0.6 s each.
- **Over and under:** z −29, over the sea and the hazards, under the raft and the cutter's light.
- **At night** it is a glint of the sea like any floating piece, 1.5 tiles round it.
- **The toilet and the cutter.** The cutter stops for it, so for those seconds the ship does not leave to its side: it goes astern beside the toilet at the same speed, with its light on it.

## What the code has to give

- `TarecoLook`: the thing, its rope, `telon_enrollado` for `telon` on the deck, `colchon_mojado` once it is wet; the open backdrop, with no rope, while the cutter's line is up.
- The bubble's node a thing, at the numbers above.
- A move of the rider's sprite, the front part after it, the shadow hidden, and the same move in `BodyLook.head_anchor_y()`, which today knows only the pose.
- The leaks' drops drawn again over whoever uses the thing.
- The thing overboard: a node of the crossing on every peer, with the splash, and a row in `NightDarkness.sea_glints`.
- `CrossingCutterLook`: hull and beam go astern with the toilet, and only then leave.
- The prompt needs nothing: aboard, every job's stands in its place under the hull (`InteractPrompt._under_hull`), and so not over what comes.
- A height of its own for a prompt, where `InteractPrompt` has one for all: `el-amarillo` asks for it too, and the first one built adds it.
- `picture_rect` of each thing for the holes of `SeeThrough`: `Rect2(-12, -31, 24, 32)`, and `Rect2(-16, -31, 32, 32)` for the open backdrop.
- The ground bare under a thing and its sign ("On the beach"): `GrowthView.LAID_GROUP` for both, and in `TerrainView` the cells of `Brush` under a thing that lies there.
- A sign look for each thing's id: `cartel_` and the id, in `sign_looks`.

## Easy to undo by mistake

- **Six ropes, not one.** One rope over all six gags the bust, crosses the toilet's hole and hangs in the air by the mattress.
- **The rope is light between two dark lines, with a round knot.** A plain tan rope is lost on the cream things and at night; a bow makes each of them a present.
- **The rope goes over the bust's shoulders.** On its neck or its face it stops being funny.
- **The rolled backdrop is one roll, leaning, painted side out,** its two poles together at the top and its torn hem loose below. Two upright rolls are a holy scroll; straight and with the poles apart it is a glass with straws; with the rope near the ground, a bandaged leg.
- **The thing ends 2 px under the point, not 5 as a person does.** Lower, it covers the drops of the leaks and the boards where riders 3 and 4 have their heads.
- **The barber's cloth hides the legs.** The game has no sitting pose seen from the front that a chair can hold, and the cloth is what reads as sitting. Never use the crouch: the head sinks into the seat.
- **The blanket stays on for as long as they sleep.** That cell is the dead player's. Without the blanket a nap is a death.
- **The blanket is wider than tall, with mattress above and below it, and the sleeper's own feet stick out at its end.** Square, it is a bag beside a head. A strip of bare mattress in the same cell hides the arm that the lying pose holds up. Only the chest breathes.
- **Spring and straw are at the mattress's foot.** At its head the sleeper covers both and it is a white box.
- **A button of the mattress is one dot in its own shade, and the chair's back is pleated, not buttoned.** Bigger buttons read as crabs, and buttons on the chair as a robot's face.
- **The backdrop's hem has one torn strip and one loose thread.** A row of them reads as teeth.
- **The toilet is almost all pure white with cold shades, and the bust and the mattress are cream.** Its joke is that the searchlight always finds it, so nothing beside it may be whiter.
- **The toilet has no water in it until it is in the sea.** The lines say it: "Por fin le llegó el agua."
- **The price tag is blank.** A number would be a letter, and a price.
- **The bust is nobody:** big ears, a ball of a nose, a double chin, eyelids without pupils and a gull's gift on a bald head. No hat, no uniform, and nothing dark under its nose or on its chin: one pixel there is a moustache or a goatee, and then he is somebody.
- **The bust's sign is a head from the side,** in the bust's own cream grey, with that nose, one shut eye and an ear, on a thin neck, and under it a block of its own between two dark lines. All white, with no ear and no neck, it is a ghost; with a longer nose, a dog; from the front, with both ears, a trophy; with no face, a pawn. Never a hammer crossed with a tool.
- **The scissors lie on their side.** Standing open, blue, they are the hands of a clock.
- **The paint at the sign's edges, green, blue and pink, is the trades before this one,** and the ghost of a pair of scissors shows through the other five.
- **The bike has a pump, a bucket and a crate, and no wheel.** `structures/ciclo_balsa.png`, on the reef, has two wheels and rides on barrels.
- **Felo has a row of skin between his eyes and his moustache,** which only its middle crosses, under the nose. It is painted in `hair_felo`, in the tone of `skin_row` 0: he keeps that row. Without it the moustache joins the eyes and he has none.
- **Felo's moustache is brown to its tips, and the tips turn up,** past his cheeks, and show from behind too. It is dark under the nose and lighter outwards, and each tip is one pixel of brown inside its black line. Never a loop of black line with nothing inside: the sand is almost the tone of his skin, and on it a loop is a hand at his ear, or a big ear. From the side it is thick at the mouth and its tip leans out, with sand between the tip and the nose: filled with black, that gap is a dog's nose; long and thin, the whole is a pipe.
- **Same clothes for the six trades.** Shirt, bow tie, braces and an apron with a pencil serve a barber, a plumber and a sculptor. Only the sign changes.

## What of the spec it answers (`specs/art-pass/spec.md`)

- *One head of his own, a moustache that is nobody else's, the same clothes.* At least 165 px of his cell differ from every person in `scenes/npc/looks`, from the front, the side and behind (the rule asks for 60).
- *At most 24 wide and 32 tall, the backdrop 32 while it is open.* All exactly inside it.
- *Told apart at a glance, by day, at night and in fog.* `felo_cosas.png`; each has a silhouette of its own.
- *Not hide a head, a drop, the lashings' prompt or the stove; companions in front.* `felo_balsa.png`, `felo_a_mano.png`. The prompts are HUD, over all of it.
- *A front part so that a standing figure reads as sitting; the blanket.* Chair, bike and mattress.
- *The backdrop rolled aboard and open for the cutter; what the sea takes is seen.* `felo_pantalla_yate.png`, `felo_al_agua.png`, `felo_pantalla_taza.png`.
- *Its rope over it. The bust like nobody. No brand. No letter.* Done.

## Decided here

- **A sheet of thirteen cells.** The six, the rolled backdrop, the three parts that go over whoever uses a thing (five cells) and the wet mattress. A thing that comes later adds its cells at the end, so no number moves. The file now goes on with the fridge's and the cake's (`el-frio-y-el-merengue.md`); the rows and the looks here read the first thirteen.
- **"The rope that ties a thing down" is one rope of the game and one drawing a thing,** fitted. Its ends are short and stay by the knot; they do not reach the planks, because under a thing there are only riders' heads.
- **On the mattress they lie down.** Ashore people nap sitting up (`nap_*`), except in the family's bed. On a mattress that would be a joke lost, so it is the lying cell and a blanket.
- **The leaks' drops over whoever uses the thing.** The things hide no drop; whoever sits down does.
- **The rope of the chair and of the mattress is mostly under whoever uses them:** the barber's cloth and the blanket lie over it. It is still drawn, for when they get up.
- **Felo, his sign and his thing want cells that no crown covers.** `BalserosKeeper._under_a_palm` already asks this for the rafts of the camp. `SeeThrough` would open holes round them in the crown, but the scene wants them whole.
