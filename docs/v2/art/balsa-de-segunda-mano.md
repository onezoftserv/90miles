# How it looks: the raft's hole (`balsa-de-segunda-mano`)

![Every drawing at 4x with a person beside it: the hole on sand, at sea, without its plug, plugged, with the rag; its water; the plug that jumps; the rag that flies off; the fish that comes out](boards/medidas_hueco_cosas.png)

Design only: nothing here is in the game yet, but **all of it was tried in the running game** on 2026-12-27 (a crossing with one and with four, whole, worn and breaking, with every fitting, by day, at night and in fog; the beach; in tow; a raft that breaks), and the numbers below are the ones that came out of that. After it the hole, the plug when it is out, the rag and the water were drawn again in the same cells, with the same anchor and layers; those drawings the running game has not shown yet. Painter: `docs/v2/art/painters/medidas_hueco.py`. Spec: `openspec/changes/balsa-de-segunda-mano/`.

One sheet is new, `sheets/hueco_balsa.png` (288 x 240), and it is finished: copy the bytes. The hole is in **two short boards painted cream, one of them nailed on crooked**: whoever had the raft before mended it with them, and they had a hole. It has broken the upper one in two and goes out by its far edge. They are the palest thing on the deck, so one learns the place without the water. Its plug is **a corn cob on a cord**, the stopper of any gourd, and with the rag round it, it wears a scarf.

| Board | What it shows |
| --- | --- |
| [medidas_hueco_cosas](boards/medidas_hueco_cosas.png) | Every cell at 4x on its corner of the raft. Rows: the deck's five cells and a worn raft; the water, then at night and in fog; the plug jumps; the rag flies off; the fish |
| [medidas_hueco_balsas](boards/medidas_hueco_balsas.png) | At 3x, on every raft there is. Bare; worn with every fitting and the lamp of [ni-un-fosforo](ni-un-fosforo.md); breaking; with the nailed planks alone. With four aboard and three ordinary leaks; somebody at the left paddle; somebody plugging, companions seated; the plug in the air. On the beach on each side, held by the clerk, one row lower. In tow open and with the rag, at night, in fog |
| [medidas_hueco_pantalla_dia](boards/medidas_hueco_pantalla_dia.png) | Whole screen at 2x: the plug has just popped, four aboard, an ordinary leak to the east and so two drops beside the raft's bar, the words under the raft |
| [medidas_hueco_pantalla_pescao](boards/medidas_hueco_pantalla_pescao.png) | Alone on a bare raft, the first plug, and the rent |
| [medidas_hueco_pantalla_noche](boards/medidas_hueco_pantalla_noche.png), [neblina](boards/medidas_hueco_pantalla_neblina.png) | Open at night, with another leak and two drops; the rag taken in fog, with none |
| [medidas_hueco_pantalla_playa](boards/medidas_hueco_pantalla_playa.png) | On the beach, the job at the raft and where its words go |

## The drawings

Every cell is 48 x 48 and **they all have one anchor**: the cell's top left is at **(-6, 14) of the raft's own 96 x 64 picture**, which is (-54, -18) from the deck's middle. Nothing is ever flipped: the raft is not.

The middle of the drawn hole is (-31, 14) from the deck's middle, and the water comes up 4 px to the left of it. The point where it is plugged stays where design D2 has it, (-25.6, 11.2), beside it: whoever plugs it has it at their hand and not under their feet.

**What lies on the deck** (row 0, one frame each):

| Cell (x, y, w, h) | What | When |
| --- | --- | --- |
| (0, 0, 48, 48) | Open, sand in the shade under it, the plug lying on the sand on its cord | On the beach with no rag |
| (48, 0, 48, 48) | Open, the sea under it, the plug afloat on its cord | At sea, open; in tow; going down |
| (96, 0, 48, 48) | Open, no plug to be seen | Only while the plug is in the air |
| (144, 0, 48, 48) | Plugged | At sea, plugged; a raft that floated again |
| (192, 0, 48, 48) | A checked blue rag round the plug's foot, one corner of it over the edge in a point | With a rag, ashore and at sea; in tow too |

**What is drawn over whoever sits by it**:

| Drawing | Cells | Frames | Under it |
| --- | --- | --- | --- |
| The water | (frame * 48, 48, 48, 48) | 4, in a loop, 0.1 s each (`hazard_fps` twice as fast, as the waterspout) | cell (48, 0) |
| The plug jumps | (frame * 48, 96, 48, 48) | 4 once, 1/12 s each, then the water's loop from its second frame | cell (96, 0) |
| The rag flies off | (frame * 48, 144, 48, 48) | 5 once, 0.1 s each, then nothing | cell (144, 0) |
| The fish comes out | (frame * 48, 192, 48, 48) | 6: the first four 1/12 s each, then the last two by turns, 0.15 s each, until 0.9 s; then nothing | cell (144, 0) |

### Over and under

| | On the beach | At sea | In tow, and as it goes down |
| --- | --- | --- | --- |
| What lies on the deck | z -2, after every fitting, before the flags | z -19, the same | painted into the hull's own frame |
| The water and the three that play once | none | z -17: over the stove, the pot and the companions (-18), under every rider | none |

Under every rider, as an ordinary leak: nobody aboard is ever hidden by it, and round whoever stands on it the water shows on both sides.

### Where its words go

| | Upper edge of the plate | Its middle | Why there |
| --- | --- | --- | --- |
| At sea | **32 px below the deck's middle** | the hole's point for its own prompt (-26); the rider, as today, for any other | The plug on its cord ends at +29. Today's place, under the rider, is +18: over the hole |
| On the beach, the rag's job | **48 px below the middle of the raft's picture**, 21 under the raft's own place; with somebody standing there, 4 px under their feet | -31 | The locker and the stove of a beach stand as low as +43 |

At sea it is the same while one holds: the plate does not move, so the ring fills where the words were. It is also for the other prompts that `InteractPrompt` puts under a rider on this raft ("Amarrarse a la balsa", "Remar a la izquierda"): each of them covered the pool and the plug. A run without the medida keeps today's places.

With the cutter's beam of [ya-tienes-expediente](ya-tienes-expediente.md) on the raft there are eyes over the riders, and both rules hold. The hole's own prompt stays 32 px under the deck's middle, under the beam too, for it covers no eye; every other prompt goes over the highest eye.

### How it gets into the game

Copy the sheet to `tools/art/fixes/mood/` and add this row to `tools/art/mood_fx.json`. Tried with this very row: `mood.py` takes it and the bytes stay the same. It goes in as one frame because `mood.py` only knows frames side by side in one row; the cells are the tables'.

```json
{"source": "hueco_balsa.png", "to": "fx/hueco_balsa.png", "frame": [288, 240], "frames": 1, "colours": ["#000000", "#1f649c", "#222034", "#2670a8", "#2a5578", "#2b93bd", "#37946e", "#3a6f92", "#3f3f74", "#45283c", "#45a9cf", "#4a85a8", "#5b6ee1", "#639bff", "#663931", "#6abe30", "#8a6f30", "#8fe0f0", "#99e550", "#9badb7", "#b57251", "#c08a5a", "#cbdbfc", "#d9a066", "#df7126", "#e4b488", "#f6dcb4", "#fae8c4", "#fbf236", "#ffedde", "#ffffff"]}
```

It needs no `loose`: outlines are not asked for in `fx/`. The [README](README.md) has the lists it has to be written into. **Not `hueco.png`**: the game has that name already, for the pit a shovel digs (`class_name Hueco`, `scenes/structures/hueco.gd`).

## What the code has to give

The try took one new class of about 150 lines, `HuecoLook` (`scenes/art/hueco_look.gd`), and a few lines in each of the others.

1. **The deck's cell as the last piece of `RaftFittingsLook`, before its flags.** That look is already on the beached raft and on the crossing. A `Sprite2D`, not centred, with a region of the sheet, at (-54, -18); in `_ride` its `offset` is `CrossingRide.moved_at(position + Vector2(-31, 14))`, as each fitting's. `_rebuild` puts the fittings after it: move it to the end again, and then the flags. The cell comes from the state alone: ashore `Raft.rag`, at sea `Crossing.hueco.state`. A joiner gets the right one with no message.
2. **A sprite of its own for the water**, a child of the crossing at z -17, at `deck_center()`, its `offset` `CrossingRide.at(crossing, deck_center() + Vector2(-31, 14))`. It plays the plug, the rag or the fish when it sees the state change; whoever comes in later sees only the state. Hidden, with the deck's cell, once `integrity.intact()` is false.
3. **One clock for the two.** The deck's cell and the water have to change in the same frame. Each with its own `_process`, one frame showed two plugs, the one in the air and the one on its cord, and another showed none. So one function (`HuecoLook.meet`) says which row plays and since when, and both ask it.
4. **No ordinary spurt, growth or drop for the hole's leak.** In `CrossingHazards._draw_spurts` both loops pass over the leak whose id is `hueco.leak`. The big spout is the sign. In the HUD it counts as one more drop beside the raft's bar, as in the whole screens here; four fit.
5. **No ordinary leak at (-1.5, 0.5)** while the raft has the hole. That spot of `CrossingLeaks.DECK_SPOTS` is 3 px from the hole's point: its jet would be lost in the big one, and nobody could tell the two presses apart. Three spots are left to the west for three leaks.
6. **The words under the raft**: in `InteractPrompt._show`, after the rect is placed. At sea, if the target is a `RescuePoint` of a crossing with the hole and it is the hole's, or the rect would start below the deck's middle: `place(point, box, -box.y, ...)`, with `point` 32 px below the deck's middle, and no yellow mark for the hole's own. Ashore, for the rag's `RaftJob`: 48 px below `FittingsLook`, and if that covers a body, 4 px under it.
7. **The locker beyond the stove, on two beaches.** Where the raft lies one row south of its site and the locker would stand to the south of the work point, it covers the hole (up to 26 of its 36 px). There it goes to `work - across * 2`, one tile past the stove on the same line. In the other 34 combinations of side, row and work side nothing touches the hole: at most the far edge of its boards.
8. **In tow and going down, one picture.** `CrossingTowLook` and `CrossingWreck` give the raft's frame to a shader that cuts it at the water, rolls it and sinks it. A sprite laid on top would do none of that. So the hole is painted into the frame once, `Image.blend_rect` of its cell on the raft's frame at (-6, 14), kept by frame and state, and that texture is what `_shown` and `_dress` hand over. The plug's foot and its ripple, two pixels of which stick out to the left, lie below that cut: they are lost and nobody misses them. No water comes up: a raft in tow lets in none. The raft that breaks goes down with its hole.
9. **No hole on the site** until the raft is built. The raft on its side of [se-vende-balsa](se-vende-balsa.md) is not a `Raft` and shows none. The one out on a loan, of [y-la-balsa-otra-vez](y-la-balsa-otra-vez.md), has it plugged: draw it before the box, whose foot touches the cob's top.

With reduced flashes nothing changes: the water is always as bright in the same place, and only its drops and its crowns move.

## Easy to undo by mistake

- **The water is a thick spout that rolls over to the left, out over the side, sky blue with a white edge, and a pool.** All white and in spikes it was an explosion of the raft's corner, or a white bird; with thin arms, a statue; with small arms on both sides of a tall one, a swan.
- **Its right arm is short and low.** It ends below the seat and 6 px before the stove's tin, and no drop falls on the tin. As long and as high as the left one it began at the lap of whoever sat or rowed there, who seemed to pee, and it fell on a flame that went on burning.
- **The two boards do not lie even, and the far edge of the hole shows their thickness.** Squared up, with a picture in the middle, they were a small signboard.
- **The boards are cream.** Red or pink they were lips round a mouth; brown they were lost among the deck's. Pale, they show at night and in fog too.
- **The hole is ragged and longer along the grain, with no pale splinters on its lower side.** Round it was an eye, with splinters a mouth with teeth, and closed all round a mouth still. So it is a broken plank: the break goes out by the far edge of the upper board, with a split along the grain beside it. The plug stands just there and hides the way out, so the plugged cell is the same as before.
- **It is never black.** Under it there is sand in the shade, or the sea with one glint.
- **It has its own boards on purpose.** It lies across a pole, a lashing and two deck boards that a worn raft no longer has. With its own, the hole is the same on the three rafts.
- **The plug leans, has one leaf, and the boards' near edge goes over its foot.** Upright, with a leaf on each side, it was rude; without the edge, corn served on a plate.
- **Out, it is the same cob, leaning the same way, with its husk against its side.** So one knows it at once. Its kernels are in three rows along it, and the husk is green only at its foot and dry at the tips. Flat, with a round end and one green leaf behind, it was a small yellow fish on a line, and this hole does give fish. Half of one hanging from a cord, under a white burst, was dynamite; with the cord round its middle as a band, a wet chick.
- **It is on a cord when it is out.** It says that it is a plug, that it goes in again, and that the owner before had thought about it.
- **The rag has a check, and hangs as cloth does.** One corner over the edge, wide above, 3 px at its tip, with its fringe along the slanting side; a short one out at the other side. An end as thick below as above, with the fringe at its foot, was a leg in pyjamas with its toes, and two that hang are trousers. In plain blue it was a bird or a crab. It stays low, round the cob's foot: over the cob's shoulders it was somebody asleep under a blanket. The plug has to show: the first blow takes the rag and leaves it.
- **The rag is the blue of its icon** (`items/cloth.png`), its pale lines keep it apart from the blue drum, and the fish has the colours of the raw fish of the bag.

## What of the spec it answers

| It says | Here |
| --- | --- |
| "always in the same place of its deck, drawn on the beach and at sea" | One anchor for every cell; on the beach open with the plug out, or with the rag |
| "it drains 1.0 a second" | Some seventeen times the pixels of an ordinary jet, and a loop twice as fast |
| "the first blow SHALL take the rag and leave the hole shut" | The rag flies off with the plug in its place |
| "comes open again whenever something takes integrity" | The plug jumps, then the water |
| "one raw fish for that rider" | It leaps out beside the plug as it goes in and lands beside it; then it is in the bag or afloat |
| "the words of a prompt SHALL cover neither the hole nor its plug" | "Where its words go" |
| "a raft in tow lets in no water" | Open, still, no spout |
| "every raft of the run" | Seen on whole, worn and breaking, with each fitting, the sail, the chain, the locker, the stove and the lamp |

`kit.problems()` is empty; the open edges it is told of are the water, its foam, the cord and the rag's fringe. The painter also looks that no water passes at the lap of whoever sits or rows by the hole, comes within 6 px of the stove's tin or lies on it. It lays the hole against the stove, the sail, every flag, the fittings, the chain, the lamp, and the locker and the stove of a beach for the 36 ways a raft can lie, and prints whatever stands on the hole: nothing. The lamp of `ni-un-fosforo` hangs 19 px over the plug's top, and neither the plug, the rag nor the fish crosses it in the air.

## Decided here

- **On the beach the plug is always out**, as if whoever beached her had pulled it so that she drains. A crossing begins with it open, so the beach says so too.
- **The three small scenes** (plug, rag, fish) are extra to the three states that the change asks for. Each says who took what, without the line.
- **The nailed planks of `clavazon` lie under it**: it hides a third of the western pair.
