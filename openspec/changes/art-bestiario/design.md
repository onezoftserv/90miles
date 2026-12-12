# Design

## Context

See proposal.md for why, and `docs/art-pass/review-2026-12-12/README.md` for the ranked review, how it was captured, and the before and after shots (also in the project files under `art-review/`).

How creatures are drawn today: `CreatureLook` plays the data's `sprite_frames`, picked by `CreatureAnim.pick` from the brain's state name, facing and motion, placed by the creature's `CreatureArtEntry` (feet, shadow, water line, one-shots). A creature with no frames and a `drawn_shape` is drawn instead by `CreatureMood._draw_shape()` from rectangles; the mood also draws the marks for stir steps, sleep, barks and hunger over any creature.

## Decisions

### D1. Hand-drawn sheets, rimmed by the pipeline

Every sheet is a hand source in `tools/art/fixes/creatures/<id>.png`, one sheet per creature, built by `creatures.py` with `"rim": true, "outline": "#000000"` like the crab and the shark. The outline family for actors is black (art-pass "Outline colour by family"). Each cell is drawn with its own outline, so the rim changes no pixel inside the silhouette. Every animation keeps the frame budget: at most 4 unique frames and 12 fps.

No pack was fetched: the network refuses opengameart.org and kenney.nl here, and the recent creatures (crab, shark, turtle, dolphins, boats) are own work too. The drawings use the master palette's existing 61 colours, so the palette does not grow.

### D2. Sizes and anchors

| Creature | Cell | Feet / water line | Shadow |
|---|---|---|---|
| hutía | 16×16 | feet on row 15, `foot_px` 5 | MEDIUM |
| stray dog | 24×16 | feet on row 15, `foot_px` 5 | LARGE |
| tied dog | 32×16 (stake 8 px behind it) | `foot_px` 5 | LARGE |
| gull colony | 32×16 | `foot_px` 5 | LYING (the nest is long and low) |
| moray | 16×24 | water line row 19, `foot_px` 7 | none |
| man o' war | 16×16 | water line row 11, `foot_px` 7 | none |
| picúa | 20×10 | water line row 7 (its belly's edge), `foot_px` 5 | none |
| El Tigre | 48×24 | water line row 15, `foot_px` 11 | none |

Land feet stand 5 px below the creature's position, like the crab and the gull (`foot_px` 5 with feet on the bottom row). Every water line falls 2 px below the position, like the reef shark's (9 − 16 + 9 = 2). Side-on frames face right and are mirrored when the creature faces left (`CreatureAnim.flipped`).

### D3. Animation names follow the states

The names are the brain state names, so `CreatureAnim.pick` finds them without code: the hutía `cower` (PassiveFlee), the dog `bark` and `hungry` (StrayFollow), the moray `hidden`, `rise` and `sink` (HiddenAmbush; `rise` and `sink` play once and hold, `rise` at 5 fps reaching the open jaws at 0.6 s of its 0.7 s windup), the man o' war `rest` (DriftTrap), the picúa `dart` (PackSwarm). States without their own frames fall back to `move` while moving (flee, follow, mill, back, scatter) and `idle` otherwise. El Tigre has `idle`, `idle_up`, `idle_down`, `move_side`, `move_up`, `move_down` and `strike`; its art entry plays `strike` once on `retreat`, like the reef shark's. Its windup stays the generic fin tell of `CreatureTell`, so no windup frames are drawn.

### D4. Sleep and stir pick frames in the look, not in the brain

A sleeping creature (`Creature.asleep`, synced) plays `sleep`, and a creature without a brain (the tied dog, the colony) plays its stir step (`Stir.Level` RUSTLE, ALERT, SWARM as `rustle`, `alert`, `swarm`), each only when its frames have the animation. `CreatureLook.animation_key()` makes that name and hands it to `CreatureAnim.update` in place of the state name; perch and air lifts still read the brain's state. A creature with a brain keeps playing its state whatever its stir. It reads only synced values, so every peer and a solo player draw the same.

Rejected: adding SLEEP states to the brains (it changes the simulation for a drawing), or drawing sleep in the mood (the sprite would stand awake under the Z's).

### D5. The shape fallback stays

`drawn_shape` stays on the data and the mood still draws it for a creature with no frames, and `CreatureArt.frames_problems` still exempts such a creature. Other threads add creatures in parallel, and the fallback keeps a new one visible before its art exists. No shipped creature uses it after this change, and a test says so.

## References

- Shattered Pixel Dungeon: `sprites/PiranhaSprite.java` plays its idle as frames 0, 1, 2, 1 for a swimming fish (borrowed for the picúa's 0, 1, 0, 2 tail flick); `sprites/CharSprite.java` `showSleep()` adds a Zzz `EmoIcon.Sleep` over the idle animation. We keep the Z marks (the mood) and add a sleeping pose under them, because a curled-up animal reads as asleep from across the screen without the marks.
- Brogue CE: `MONST_SUBMERGES` (`src/brogue/Rogue.h`): eels submerge in deep water and surface to bite. The moray's hidden bubbles, rise and sink follow that read: you see where it is, not the eel itself, until it comes up.
- DCSS: `tilecell.cc` `is_in_water()` and `tiledgnbuf.cc` pack a monster standing in water with its lower half masked. Our water creatures use the same idea through `waterline.gdshader`: the part under the line fades and is cut.
- Don't Starve Together (wiki, ideas only): "Rockjaw" shows only its fin at the surface while it hunts, as our sharks do; Shipwrecked's "Tiger Shark" page describes a boss that is bigger and reads apart from the ordinary sharks at a glance, which El Tigre's taller striped fin and the float behind it do; "Jellyfish" shows a creature you avoid in the water drawn as a soft floating bell, our man o' war's float; "Hound" and "Catcoon" have their own curled-up sleeping animations, which the dog and the hutía now have. No art, names, text or numbers taken.

## Risks / Trade-offs

- The picúa at 20×10 is small: its black outline is most of its silhouette. It is still the only silver thing in the water, and its foam belly line ties it to the shark.
- El Tigre's strike shows its head for one frame of 0.125 s; the bite is told by the fin tell before it and the spray after.
