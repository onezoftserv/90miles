# El encargo: your aunt's box

![The box beside a person: its ten cells, tied, once it has travelled, at night and in fog](boards/medidas_caja_cosas.png)

Left to right and down: the feather out, half in, its tip, gone; an eye half shut, looking west, looking east, looking at you; gathering itself, in the air; with its rope three times. Third row: the box that has been ahead by itself.

![It looks out; it takes the feather in; it clucks, loose and tied; it looks out once it has travelled](boards/medidas_caja_momentos.png)
![Hauled by one to each side by the end of its nylon, carried by two, beside the raft](boards/medidas_caja_a_mano.png)
![On a raft with every fitting: loose and tied, with one, two and four riders, companions, leaks, by night and in fog](boards/medidas_caja_balsa.png)
![In the sea, by day, at night and in fog; the splash, 0.7 s and 2.8 s after](boards/medidas_caja_al_agua.png)
![On the raft a launch tows](boards/medidas_caja_remolque.png)
![Waiting on each ground, and with one rope and two beside it](boards/medidas_caja_suelos.png)
![The first beach: it has seen you; and on the way to the raft](boards/medidas_caja_pantalla_playa.png)
![A cluck in hand, and the patrol boat inside its ripple](boards/medidas_caja_pantalla_lancha.png)
![At sea: a swell took it; and at night, tied, with everybody aboard](boards/medidas_caja_pantalla_mar.png)
![It got there first: by ear; and at night, its eye five tiles off in the dark](boards/medidas_caja_pantalla_lejos.png)

Spec: `openspec/changes/el-encargo/`. Nothing here is in the game yet, but **all of it was tried in the running game, on 2026-12-27, on the main of that day**: hauled in four directions and by two, on a crossing by day and by night with one and with four, tied and loose, and its scenes in time; the numbers below are the ones that worked there. (Only on boards: in tow, the ropes beside it on the last bar, the bare ground under it, and what was mended after that day: the hand on the end of its nylon, the place of one leak's drop, and the feather and the sargasso as they are now.) It stands, rides, goes over and is carried by the rules of [felo-y-el-tareco.md](felo-y-el-tareco.md): what this page does not say is there. Painter: `python3 -I docs/v2/art/painters/medidas_caja.py`. It prints whatever breaks the art rules and then returns 1.

A carton that somebody used before and filled too much: its two flaps do not meet, their edges stand up in the middle, and it is dark under them. Two strings hold them down, one goes round, and a turn of blue nylon does what the string could not; they cross in a knot on the front. "This side up" is printed on it upside down. One corner gave way and is under tape. On the lid, two lines in blue ballpoint of a hand nobody can read, and a third, underlined. On the front, three small holes and a big one, and through the big one a white feather, by its soft side, with a shorter one behind it.

## The drawings

Every cell is 40×40 and stands on Felo's point: **the cell's top left corner 20 px left of the point and 38 px above it** (a centred `Sprite2D` at (0, −18)). The dark line under the box (`#222034`) falls on the point's own row.

| What | Sheet and cell (x, y, w, h) | Frames | Over and under | Faces, flip |
| --- | --- | --- | --- | --- |
| The box, `quieta`: the feather out | `sheets/encargo.png` 0, 0, 40, 40 | 1 | beach: y-sorted on its point. Deck: z −20, added after `Deck` | front; never flip (the lid is written on, and all of it lives in the one hole) |
| The feather half in, its tip, gone: `pluma_media`, `pluma_punta`, `callada` | 40, 80 and 120, 0, 40, 40 | see "What it does" | the same | the same |
| The eye: `ojo_entorna`, `ojo_oeste`, `ojo_este`, `ojo_fijo` | 160, 200, 240 and 280, 0, 40, 40 | the same | the same | the same |
| The hop: `agachada`, `brinco` | 320 and 360, 0, 40, 40 | the same | the same | the same |
| The same ten once it has been ahead by itself | 400 to 760, 0, 40, 40, in the same order: **the cell and ten more** | the same | the same | the same |
| Its rope, over the feather | `sheets/encargo_soga.png` 0, 0, 40, 40 | 1, with cells 0 and 10 of the box | right after the box, same z. On the deck only | the same |
| Its rope, any other time | 40, 0, 40, 40 | 1 | the same | the same |
| In the sea, the feather out | `sheets/encargo_flota.png` 0 and 40, 0, 40, 40 | 2, 0.6 s each | z −29 | the same |
| In the sea, the eye | 80 and 120, 0, 40, 40 | 2, 0.6 s each | the same | the same |
| The same four once it has been ahead | 160, 200, 240 and 280, 0, 40, 40 | the same | the same | the same |

With its line the box is 26 px wide and 27 tall, columns 7 to 32 and rows 12 to 38. The feather reaches column 36, the sargasso column 3. The rope takes the whole width of its cell, columns 0 to 39, rows 9 to 36.

**Where each goes in the game.** The three sheets keep their names in `tools/art/fixes/structures/` and `game/assets/art/structures/`. One row a sheet of `structure_sheets.json`, "sheets", one frame a cell: `{"out": "structures/encargo.png", "frame": [40, 40], "frames": [[{"hand": "encargo.png", "rect": [0, 0, 40, 40]}], ...]}`, 20 frames; `encargo_soga.png` with 2 and `encargo_flota.png` with 8, which also needs

```json
"loose": [{"rows": [28, 35], "colours": ["#ffffff", "#cbdbfc", "#8be8e0", "#45a9cf", "#1f649c"]}]
```

(the same as `tareco_flota.png`, and the same line in `LOOSE` of `test_art_tracked.gd`). Tried with the tool in a copy: it gives back the same bytes. The credit: own work, in both `License.txt`.

**Its picture in the window of the medidas and its stamp** are with the other seven's, on the page of `las-medidas`.

**The second ten** are shown from the moment the run has `encargo:solo`, and to the end of the run: sargasso that comes from under the string on the lid, with one strand hanging crooked over the corner to the foot, a short one down the front and a bit caught under the nylon; the foot wet with some salt on it; the ink washed. Nobody takes the sargasso off. It is how a party sees that this is the same box, and that it came on foot. The last page says "wet" of the same runs.

**Shadow.** On the beach `DropShadow.Size.LYING` (23×5); on the deck none.

## What it does

All of it is drawing: each peer by itself, with dice of its own, in step with nobody, solo and with four alike. Only the cluck comes with the sound, so it is on every screen at once. Cells are numbered from 0; add ten with `encargo:solo`.

| What | Cells and seconds | When |
| --- | --- | --- |
| **It takes the feather in** | 1 for 0.08, 2 for 0.08, 3 for 1.2, 2 for 0.1, 1 for 0.1, then 0 | by day, two times in three |
| **It looks out.** The feather goes in, an eye looks one way and the other, sees you, and the feather comes out as if nothing had happened | in: 1 for 0.08, 2 for 0.08, 3 for 0.7. The eye: 4 for 0.1, 5 for 0.7, 6 for 0.7, 4 for 0.1, **the look** for 1.0, 4 for 0.06, 3 for 1.0. Out: 2 for 0.1, 1 for 0.1, then 0 | by day, the third time; by night, every time |
| **It clucks** | 8 for 0.08, 9 for 0.12, 8 for 0.08, 9 for 0.12, 8 for 0.08, then 0: two hops of 1 px. The shadow stays | with each cluck |
| It clucks and cannot hop: tied, or in two people's hands | 1, 0, 1 for 0.1 each, then 0 | the same |

- **Between two of the first two, 6 to 10 s** at cell 0. A cluck cuts whatever was going on.
- **The look** is at the player of that screen: cell 5 if they stand more than 24 px west of the box, 6 if more than 24 px east, 7 if they are in front. At sea always 7: whoever rides is in front.
- **Its eye shines in the dark.** An island at night is much darker than any board, and beyond one's own light the box is gone. So while an eye is showing (cells 4 to 7) it is one of the night's small lights, 6 px round the eye, 6 px right of the point and 13 over it: from five tiles off there is an eye with nothing round it, which looks one way, then the other, then at you, and is gone.
- **In hand nothing of the first two.** Whoever takes hold of it finds cell 0 at once, whatever it was doing: it has been caught.
- **What goes with the cluck is what the game has.** In hand it is a noise, so the ripple that shows a player how far their steps are heard (`NoiseRing`, `patrol_cue_tuning.tres`: 0.7 s, 1 px, white) goes out from the box's point to its 8 tiles, 128 px: a boat inside the ring has heard it. On its own it is for the players only, and there is no ring. In writing it is a row of `WrittenSounds`, «La caja cacarea», with the arrow that window puts on the side a sound comes from. No notes, no word in the air, no new mark.

## In hand

It goes as the game's other finds go: hauled by one it lies low, comes in tugs, and leaves furrows and dust in the sand; let go, it drops and the sand jumps; carried by two it hangs 4 px up and bobs, its shadow on the ground. The box adds two things.

- **It follows a tile and a half behind** (24 px), where the others follow half a tile. At half a tile whoever goes up is lost behind it to the hair; at one, whoever goes down or to the right has the feather and the hole behind their own head, and no string is seen. At one and a half both are clear, all four ways and round a corner. It is still within the 2 tiles of `drop_reach_tiles`.
- **The loose end of its blue nylon is in a hand, whichever way they go.** One pixel of `#2fa9c4` with `#2a5578` under it (to its right, where it goes more up than across), and over its end 2×2 px of that person's own skin: the second colour of their row of `skin_ramps.png`, and the third in the lower right pixel. It is a line of the code's between points, and no sheet. Cream like the string, it was gone on the sand; with its end at the hip and no hand on it, it was a blue straw that floated beside them.
- **The prompt has no ring:** the hand is on the box as the key goes down, and for as long as it is down. Its lower edge is 29 px over the point, and the yellow mark that shows what a prompt means, when a head is in the way, 28. At the usual 12 and 10 they lie on the eye.

| They face | The hand: its upper left pixel, off the hauler's point | A line of black round it |
| --- | --- | --- |
| South | The one of their two fists that is on the box's side: (1, −7), or (−3, −7) on the left | none: it lies on the fist that is drawn |
| North | At the hip on the box's side: (6, −7), or (−8, −7) on the left | over it, under it and on its outer side; the other side touches the sleeve |
| East or west, with the box ahead of them, or behind and within 6 px of their height | The fist in front: (4, −7) to the east, (−6, −7) to the west | none |
| East or west, with the box anywhere else | The hand behind: (−5, −7) to the east, (3, −7) to the west | as at the hip |

- "On the left" is when the box's point is more than 4 px west of theirs. Right over or under them counts as on the right (and as ahead of who faces east), so it does not jump from one hand to the other as they walk.
- **It leaves the box** at (±12, −9) from its point, on their side, when they are more to a side than up or down. Else at −9 if they are below and −25 if they are above, over the place where it comes down: 8 px right of the hauler's point or 10 left of it, held within 10 px of the box's.
- **It goes straight to the hand**, but for one case: when it leaves the box more than 16 px over the hauler's point, it comes down beside the hair to (8, −9) from that point, or (−10, −9) on the left, and there it goes in to the hand. So it crosses no face.
- **All of it is drawn over the box and over them** (z 1), the black line first, then the string, then the skin.
- **Where the box is in front of that hand, there is no string**: the box is lower on the screen than they are, and the hand no more than 14 px to a side of its point and 28 over it. So it is with the upper one of two who carry it up or down the screen: they have it by the back of the lid.

Hauled to a side it hangs by a share of what it has to spare, from nothing at 30 px to 2 px at 18. Carried by two there is one to each, tight, by the same table. `HeavyLook` draws it instead of its own `RopeLine`.

## Ashore

- **The first beach.** Where the spec lays it. Under it and behind it nothing green, as under Felo's things: its sprite goes into `GrowthView.LAID_GROUP`, and the bushes of `Brush` on the cells it covers are not drawn.
- **On the last island, its rope beside it**: the game's own `items/rope.png` on the ground, as any other, 26 px east and 2 south of the box's point; the second one, with Temporada ciclónica, 26 east and 11 north. If the cell to the east is taken, the same to the west.
- **Its rope is not drawn ashore.** Felo's things keep theirs on; this one goes back to the bag, and the box stands on the sand without it.

## At sea

It stands on (18, −12) from the deck's centre, in Felo's order: deck, box, rope, weed, companions and mast, riders. Its lid, its feather and its eye show over the hair of four riders and two companions.

- **Tied and loose are told by the outline**, in the time of a look over the shoulder, at night and behind four people: the rope goes over the lid from one pole to the other and stands off the box on both sides. While the riders stand still the prompt for the lashings («Jalar la soga») covers the lid, and then it is the run on the right, past the feather, that tells.
- **Loose, it slides**: 2 px to the low side with each roll of the raft. Tied, it goes only with the raft.
- **The leaks beside it**: only the one at (24, −8) opens there. (8, −8) is the fourth of the raft's places and no raft has more than three at once, so no other drop lies on the box higher than its foot. **That one's drop hangs beside it: its middle 44 px east of the deck's middle, at its usual height**, clear of the feather (34) and of the tied rope (37). Over the box it lay on the big hole, hid the eye and the feather, and the box cried. The jet and the point to plug do not move.
- **"¡Sin amarrar!"**: the node of its `SpeechBubble` hangs at (−1, −17) from its point.
- **Overboard** as Felo's things go: the splash at (74, 12) from the deck's centre, the box 0.2 s later with the left top corner of column 20, row 31 on that point (a centred `Sprite2D` at (0, −11)), astern at 35.2 px a second. For the first 2.4 s it has the feather up like a sail; from then on the eye looks back at whoever let it go, until it is out of sight. A glint 1.5 tiles round it at night.
- **In tow**, on the raft astern: the same (18, −12), from that raft's middle, after its ropes (`CrossingTowLook`: with the launch, 65 px behind the boat's). Loose: nobody is there to tie it. It does there what it does on a deck.

## What the code has to give

- **`HeavyLoad.create`**: for this row, a child node with its look, which works the `Icon` that is there: `encargo.png`, `hframes` 20, the scenes above as lists of a cell and its seconds. `HeavyLoad.ICON_OFFSET` is one for all; the box rests at (0, −18), in `_place_icon()` and in `HeavyLook.step()`.
- **`HeavyLook`** as it is, but for four things: the box's rest place; `LYING` for `LARGE`; the puffs as wide as the box (14 px to each side as it drops, 13 behind it in a tug); no `RopeLine`, for it has its string.
- **The string and the hand on it**: a `Node2D` of the box's, z 1, that redraws while there are `carriers`: `RopeLine.point()` for each pixel, the hauler's place `body.global_position + body.drawn_off`, the way they face from `PlayerLook.facing`, their skin from `ArtTuning.standard().skin_ramps` at `PlayerLook.look_data.skin_row`, the box's end moved with the icon so that it goes with the tugs. The painter's `held()` is the whole rule.
- **A follow gap of its own in the row, 1.5 tiles**, read in `HeavyLoads._follow`; `HeavyTable.follow_gap_tiles` is 0.5 for all.
- **A height of its own for the prompt and for its mark**: `RISE_PX` and `MARK_RISE_PX` of `InteractPrompt`, two numbers of `Interactable` that `HeavyHandle` sets. `felo-y-el-tareco` and `el-amarillo` ask for the first: the first one built adds both.
- **A `NoiseRing`** under the box, on every peer: `pulse(128.0)` with each cluck in hand.
- **The eye in the dark**: the look in the group `night_glints`, with `glints()` giving its point and radius while cells 4 to 7 show. It is one of the 32 lights of `NightDarkness`, for less than three seconds in every twelve or so.
- **`CrossingHazards.leak_marks()`**: with the box on the deck, the drop of the leak at (24, −8), which is (1.5, −0.5) in tiles, has its middle at x 44 from the deck's middle. Its height, its drip and its ride with the planks as they are, and nothing else of that leak changes.
- **At sea `CrossingTareco`** takes the row's drawing, its rope and its four cells in the sea, and draws no rope ashore for a row that gives it back. Each frame its place is `deck_center() + (18, −12) + CrossingRide.at(crossing, crossing.to_global(at))`; loose, `2 * signi(CrossingRide.of(crossing).roll(0))` more in x.
- `CrossingTowLook` draws what the raft carries.
- `picture_rect` for the holes of `SeeThrough`: `Rect2(-17, -27, 35, 28)`.

Felo's tall things want the gap, the mark's height and the slide as much as the box does.

## Easy to undo by mistake

- **One hole for all of it.** The feather goes in where the eye comes out: that is the joke. An eye in one hole and a feather in another is two animals.
- **The eye never shows while the feather is out.** It takes it in, looks, and puts it out again to say that there is nobody.
- **The pauses are the joke's timing.** 0.7 s of black hole before the eye, and 1.0 s after it. Without them it blinks like a lamp.
- **The eye is white with a black pupil, and not a hen's.** A yellow one with a ring answers the question that has to last to the last page; so would a comb, a beak or an egg. In one trip in six it is your aunt.
- **The eye has two rows of pupil and one of white under it.** A row of white with dots in it is a mouth with teeth: that cell, the half shut one, never stays more than 0.1 s.
- **Nothing on the box is red.** There is something alive in it, and an eye: a red line on the lid was blood, and where it had run it was worse. The ink is blue, and once wet it is grey.
- **The flaps do not meet.** Closed, with a flat lid, it is a chest.
- **The feather is white.** Orange or brown, it is lost on the cardboard, and at night.
- **It comes out by its soft side**, wide in the hole, with notches in its lower edge and a shorter tip behind it in the shade. With a dark quill down to a point and a clean edge it was a pen in its inkwell, and the box a letter that somebody was writing. Deep notches at its end make a hand of it.
- **The rope stands off the box, and has no knot in the middle.** Down the front it was a clothes-peg, or a little person tied to the box, and at night nobody could tell whether it was there.
- **The rope lies behind the feather and not over it.** That is what its two cells are for.
- **The knot of the string is a slanted twist with two ends, on the front.** Square it is a star, and with two loops the box is a present.
- **The three small holes are not in a row nor round the big one.** Round it they are a paw.
- **One arrow, broad, pointing down.** Two thin ones were crosses, and pointing up it is any box.
- **The lid's lines have no letter.** What it says is said by the row.
- **It is 1 px that it hops, and on the shadow.** Two is a ball.
- **The sargasso hangs, crooked and in thin strands, and no end of it is seen on the lid.** In an even arc over the corner, with yellow floats, it was a wreath, and a wreath on a box at sea is a funeral. On top and in the middle it was somebody with green hair, or a potted plant; with leaves that stood up on the lid, a sea monster looking over it; with more than one leaf at the end of the short strand, a green claw. The floats are `#8a6f30` with one pixel of `#d9a066`. It has a line of its own, `#323c39`.
- **No drop over its front, and no end of its string without a hand.**

## What of the spec it answers

- `art-pass`, "The aunt's box, drawn": all of it.
- `medidas`, "El encargo": a box, never open; the lid that says something; the cluck in hand and on its own, told apart by the ring. Nothing drawn says what is in it.
- "The box that gets there first": found on eight grounds, by day and at night, and seen to be the one that came by itself.
- "The box at sea": loose, tied, gone, in tow. A loose one hops and slides, a tied one cannot.

## Decided here

- **26 wide with its line, 2 more than Felo's things may be.** That rule is of his six. The box is squat and overfull, and at 24 it was a crate.
- **Its rope is a sheet of its own** and not a cell of `tareco_soga.png`: the box is no row of Felo's, and a run may have either change without the other.
- **The box that travelled is ten cells and not an overlay.** The wet and the ink lie under the strings and the feather, and the sargasso over them: as layers they would be three.
- **It clucks from cell 0.** The beak that does it is never seen.
