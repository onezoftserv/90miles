# El frío y el merengue: the Russian fridge and the plaster cake

![Both beside a person, by day, at night and in fog](boards/merengue_cosas.png)

Left to right: the fridge, the fridge a squall has filled, the cake with three tiers, two, one and none.

![Felo's eight things side by side, by day, at night and in fog](boards/merengue_los_ocho.png)
![The three fridges of the game: the reef's, Felo's, the ice seller's](boards/frio_refris.png)
![Felo between his sign and each of the two; a gull goes past a coconut to bite the cake](boards/merengue_playa.png)
![The six cells tied](boards/merengue_sogas.png)
![The six on a raft with every fitting, four riders and two companions](boards/merengue_balsa.png)
![The drawn gulls on three tiers, two and one, near and on the raft](boards/merengue_gaviotas.png)
![The galleguito's bite: on the head, the peck, the look, the words; near, the peck and the look on three tiers, two and one](boards/merengue_mordida.png)
![The words over each while it is loose](boards/merengue_sin_amarrar.png)
![Overboard: both frames, and by night](boards/merengue_al_agua.png)
![The four last pictures, each with the thing that is funniest there](boards/merengue_finales.png)
![Each of the eight on each spot: with one person and with nine; *Solo* with its one](boards/merengue_finales_ocho.png)
![The crescent: the fridge about to be hauled while somebody shouts; the first bite of the cake](boards/merengue_pantalla_playa.png)
![At sea by day, two tiers and three gulls](boards/merengue_pantalla_mar.png)
![The last crossing, one tier, the galleguito's words](boards/merengue_pantalla_noche.png)
![A squall fills the fridge](boards/frio_pantalla_turbonada.png)

Design only: nothing here is in the game yet. Spec: `openspec/changes/el-frio-y-el-merengue/`. The two join the six of [felo-y-el-tareco.md](felo-y-el-tareco.md), on its four sheets and by its rules: what this page does not say is there. Painter: `docs/v2/art/painters/merengue.py` paints the cells and writes the boards; `felo.py` puts them at the end of its sheets, so **run `felo.py` too after a change to a cell**.

## The drawings

Same cell (40×40), same point (20 px in, 38 down) and same dark line (`#222034`) as the six. All of it lies in columns 8 to 31 and rows 7 to 38.

| What | Sheet and cell (x, y, w, h) | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The fridge, `refrigerador` | `sheets/tareco.png` 520, 0, 40, 40 | 1 | beach: y-sorted on its point. Deck: z −20, added after `Deck` | front; never flip (the door hangs from the left) |
| The cake with three tiers, `cake` | 560, 0, 40, 40 | 1 | the same | front; never flip |
| With two, `cake_dos` | 600, 0, 40, 40 | 1 | the same, with `tareco:pisos:2` | front; never flip |
| With one, `cake_uno` | 640, 0, 40, 40 | 1 | the same, with `tareco:pisos:1` | front; never flip |
| With none, `cake_nada` | 680, 0, 40, 40 | 1 | the same, with `tareco:gastado` | front; never flip |
| The fridge full of rain, `refrigerador_lleno` | 720, 0, 40, 40 | 1 | deck only, in the place of `refrigerador` from `filled_at_s` to the end of that crossing | as the fridge |
| The rope | `sheets/tareco_soga.png` 240, 0, 40, 40: the fridge, full or empty. 280, 0, 40, 40: the cake, whatever tiers it has | 1 | right after the thing, same z | as the thing |
| In the sea | `sheets/tareco_flota.png`, 40×40, two cells each: fridge 480 and 520, cake with three tiers 560 and 600, two 640 and 680, one 720 and 760, none 800 and 840 | 2, 0.6 s each | z −29 | as the thing |
| The sign | `sheets/cartel_felo.png` 156, 0, 26, 30: `refrigerador`, a snowflake. 182, 0, 26, 30: `cake`, a cake with a cherry | 1 | y-sorted; bottom centre on its origin | front; never flip |

The gulls are the game's own: `creatures/seagull.png` and the galleguito's.

**Where each goes in the game.** The four files again, over the ones `felo-y-el-tareco` copied to `tools/art/fixes/structures/`. In `structure_sheets.json`, the same four rows with more frames, one a cell: `tareco.png` 19, `tareco_soga.png` 8, `tareco_flota.png` 22, `cartel_felo.png` 8; their `loose` as it is. Tried with the tool: it gives back the same bytes. A row with fewer frames reads the first cells of the same file, so `felo-y-el-tareco` can be built with these sheets and its own numbers. `LOOSE` of `test_art_tracked.gd` has their rows since then.

**What names the cells.** `data/tareco_frames_ocho.tres` goes over the game's `tareco_frames.tres`, with that name: it has Felo's looks as they were, and the fridge's and the cake's besides. `felo.py` writes both files. Each cell of `tareco.png` has the name it has in the table; the ropes are `refrigerador_soga` and `cake_soga`; in the sea they are `refrigerador_mar`, `cake_mar`, `cake_dos_mar`, `cake_uno_mar` and `cake_nada_mar`, of two frames. The two signs go into `structure_art.tres` from `data/cartel_felo_dos.txt`, with the keys `cartel_refrigerador` and `cartel_cake`.

**Credits.** It is our own work: the new cells go in the lines the four sheets have in the `License.txt` of `tools/art/fixes/structures/` and of `game/assets/art/structures/`.

**Shadows, the lift when two carry it, the rope ashore once it is tied:** as the six.

## On the beach

- **The prompt**, its bottom edge this many px over the point, 2 px clear of the drawing: fridge 33; cake 33, with two tiers 27, with one or none 20.
- **A gull at the cake.** The island's own gull, its own swoop. It ends 12 px beside the thing's point, on the side it comes from, and 1 px south of it: 15 px up in the air, as the game draws it, its beak is then in the frosting of the middle tier, and it is drawn before the cake and not behind it.
- The fridge is empty ashore, whatever the last crossing poured into it.
- **No green under them nor behind them,** by the rule of Felo's page ("On the beach"). On the crescent four bushes grow where he lays the thing; left there, one sits on the couple's heads and another one sticks out under the tray.

## On the raft

The point, the order and the place of the six. Neither has a use by hand, so nobody sits on it and nothing goes before a rider.

**"¡Sin amarrar!"**, its `Node2D` from the point:

| `refrigerador` | `cake` | `cake_dos` | `cake_uno` | `cake_nada` |
| --- | --- | --- | --- | --- |
| (1, −21) | (0, −21) | (0, −15) | (0, −8) | (−3, −8) |

**The gulls that are only drawn**, by day and while there is a tier: three places on the cake. Each number is the middle of the lower edge of the gull's 16×16 cell, from the thing's point; the feet end on it.

| Tiers | 1, looks at us | 2, looks right | 3, looks left |
| --- | --- | --- | --- |
| 3 | (0, −31) | (−10, −8) | (9, −15) |
| 2 | (0, −25) | (−10, −8) | (10, −9) |
| 1 | (0, −18) | (−10, −8) | (10, −6) |

- Place 1 is `idle_down`, on the couple's heads; 2 and 3 are `idle_side`, 3 flipped, each with its feet on a shoulder of the cake. Each has its own clock.
- A `WildlifeCritter` hangs its cell 5 px under its `home`, so `home` is the point, plus the place, less (0, 5). It goes with the planks, as the thing does.
- **z −20, after the rope, in the order 1, 2, 3.** Over the cake, and under the drops of the leaks (−19), the companions and the riders. `Wildlife` is a node at −18: these need theirs absolute.
- No lift, no glide, no shadow. When they bolt it is from there, as they bolt today; when they come back it is to their place, if a tier is left.
- As a tier falls the three go up in that same moment and come down on the places of the cake that is left.
- With the galleguito aboard, place 3 is empty and the third gull flies as it does today.

**The galleguito's bite.** Its place, whoever may shoo it and the Ánimo stay with the head it sits on; from `CrossingTareco.pecked_at_s` only its picture goes to place 3 and back:

| Seconds from `pecked_at_s` | Its picture |
| --- | --- |
| 0 to 0.2 | flies there in a straight line, its own flight frames |
| 0.2 to 0.8 | at place 3, looking left, `idle_side` frame 0; two pecks: 0.2 s with the cell 1 px to the left and 2 down, 0.2 s in place, 0.2 s 1 to the left and 2 down |
| 0.8 to 1.2 | in place, `idle_side` frame 3: it looks at us |
| 1.2 to 1.4 | flies back to the head; at 1.4 it is on it, and the words come up |

With three tiers, two or one, each peck ends with its beak on the groom. At place 3 it has the z of the gulls on the cake; on the way, its own.

**The words over whoever has it on their head hang 16 px higher** for as long as it is there: at the usual height the bubble covers the gull, and it is the one that has just bitten plaster. The longest line takes two rows of 160 px.

## Overboard

The anchor, the place, the splash, the seconds, the z and the glint of the six. The fridge goes in up to under its handle, with its sock dry. The cake sits high, on its foam, with the tiers it had and the couple on top. A fridge that goes over full shows the same two cells as an empty one.

## The last picture

`EndingArtData.thing_at` is the thing's point in the picture's own px (320×180), with the anchor above: a centred `Sprite2D` at (0, −18) from it. It sorts among the people by that point, has no shadow, and takes the picture's tint.

| Picture | `thing_at` | Where that is |
| --- | --- | --- |
| *Todos* | (106, 84) | on the sand, left of the party |
| *Los que llegamos* | (148, 78) | between the pier and the raft, behind the first chairs |
| *Solo* | (234, 101) | in line at the pay phone, right behind whoever calls |
| *El Niño* | (236, 86) | on the sand, right of the party |

Looked at with each of the eight, with one person and with nine, with five chairs and with ten, on the raft's hull, and the biggest on the other hulls too: nothing hides a person, a chair or a hull. The nearest are the open backdrop and the first of nine in *Todos*, with 4 px between them. The lowest pixel of all is on row 101, and the caption starts at 116 at the earliest.

**Which cell:** as it was when it landed. The cake with the tiers it has; the mattress wet if a squall hit it (`colchon_mojado`); the backdrop open; the fridge empty, with its sock; the others the only one they have. No rope.

## What the code has to give

- `TarecoLook`: the cake's cell by the lowest of its flags that holds; `refrigerador_lleno` on the deck from `filled_at_s` until the raft lands; one rope for the cake's four cells; the thing overboard with the tiers it had.
- `InteractPrompt` and the "¡Sin amarrar!" node by the cell that shows, not by the thing: the cake gets lower. The field for a height is the one `el-amarillo` and `felo-y-el-tareco` ask for.
- `WildlifeCritter`: a way to sit at sea, at a place it is given, with `idle_down` or `idle_side`, no lift, glide or shadow, at an absolute z of −20 after the rope. `WildlifeView`: the three places by the tiers left, the third one only with no galleguito aboard.
- The galleguito's look: its picture away from the head for 1.4 s from a new `pecked_at_s`, on every peer. `PerchWatch`: that line waits 1.4 s, until the gull is back, as the seen line waits its `SEEN_DELAY_S`.
- `SpeechBubble` over a head with a gull on it: 16 px higher.
- `SwoopSteal`: the place of the swoop at the cake, 12 px to the side it comes from and 1 px south.
- `EndingArtData.thing_at` and the thing in `EndingPicture.build`, at the four spots above, with the cell it landed as.
- `picture_rect` for `SeeThrough`: `Rect2(-12, -31, 24, 32)` for both.
- Two sign looks more in `sign_looks`: `cartel_refrigerador` and `cartel_cake`.

## Easy to undo by mistake

- **The sock is the joke of the fridge,** and the line of the squall names it. It hangs by itself in the gap, white with two red bands at the cuff, a red heel and a red toe, and the dark is seen between it and the shelf. Striped down to the foot it is a stick of sweets; with a third tone or a fold, teeth; an egg or a bottle there makes it a fridge with food.
- **The door hangs a hand open and the dark shows from top to bottom.** Shut, it is a wardrobe or a safe. Wide open, it is the reef's.
- **Mint enamel, round shoulders, one chrome lever.** The reef's is a straight white box, 39 px tall; the ice seller's is white and lies on its back.
- **Full of rain, the water stands in the gap up to the upper shelf, the same sock floats on its foot and the sill drips.** The rest does not change by a pixel, or on the deck it looks like another fridge.
- **The cake is lopsided on purpose:** each tier sits a little off, and each has its chips, grey, with straight bevelled edges that bite into the dark line. Round chips inside the tier are pebbles or raisins.
- **The couple is one block with two heads,** her white and him dark, and they come down a floor with each tier. With none left they are sunk to the chest in the lump, still together, and no line is drawn under them: with one they are standing behind a rock.
- **The lump leans, has frosting on one side only and keeps its board.** Even and white it is an igloo; all frosting, a pudding, and the row says it is a rock.
- **One rope for the four cakes, low, over the bottom tier.** Higher it covers a whole tier, and then nobody can count them.
- **The sea cuts the cake lower than the rest,** under the frosting of the bottom tier. Any higher, with one tier or none, the couple are two people in the water.
- **The sign's cake has two tiers and a cherry, and no couple:** at that size a couple is two candles or a face.
- **The gulls touch only the cake.** Their feet are on its edge: 2 px further out they stand on air.
- **A peck goes down as well as forward.** Only forward, on a cake with one tier it bites the air over the couple.
- **In *Solo* it stands behind the caller, in line.** Beside the phone it is one more caller.

## What of the spec it answers (`specs/art-pass/spec.md`)

- *Two drawings for the fridge and four for the cake, after those that are there, on the same point.* Cells 13 to 18 of `tareco.png`, counted from 0. The first thirteen have not moved.
- *At most 24 wide and 32 tall.* All exactly inside it.
- *Told apart at a glance, by day, at night and in fog.* `merengue_los_ocho.png`: the fridge is the only mint one, with round shoulders and a dark slit; the cake is the only one in steps, and goes from a tower to a lump.
- *Smaller than the one among the wrecks, whose door is wide open.* `frio_refris.png`.
- *Not hide a head, a drop, the lashings' prompt or the stove.* `merengue_balsa.png`, `merengue_gaviotas.png`.
- *Full from the squall to the end of that crossing.* `frio_pantalla_turbonada.png`.
- *The gulls on their places; the bite seen, and the words clear of the gull.* `merengue_gaviotas.png`, `merengue_mordida.png`, `merengue_pantalla_noche.png`.
- *Its rope over it. In the sea until it is out of sight. No brand, no letter.* Done.

## Decided here

- **A full fridge shows, and only at sea.** The row says it once and the cups are in the bags; the drawing is for whoever looks up a moment later. Ashore they have emptied it: water that stayed would be water to drink.
- **The bite is seen at the cake.** Told only over a head, nobody would know what the gull bit.
- **Three gulls, three places, the third for the galleguito,** so that two gulls are never in one place.
- **The words come after the look.** The laugh is the gull's face, and the line explains it.
- **The wet mattress stays wet in the last picture.** It is the same mattress for the rest of the run.
