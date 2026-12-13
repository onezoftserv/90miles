# Design: la-panza

## Context

Every person in the game is a composed look: a body sheet, an outfit and a hair part from `assets/art/characters/parts/`, blended by `LookComposer` in the 320×128 frame layout. Rows 0 to 2 face down, side (facing right) and up: walk in columns 0 to 5, crouch in 6 and 7, swim in 8 and 9. Row 3 holds the two downed cells and the dead one. Only the walk frames are drawn. `tools/art/poses.py` makes the rest by rules, and `PoseRules` (`tests/helpers/pose_rules.gd`) is the GDScript copy the GUT tests check every part with.

`el-chama` gave the pipeline figures. `LookPart.figure` names the figure a part is drawn for, and `companions.json` has a `figures` list of bodies and outfits built from tracked grown parts, each with the pose rules of its figure. Marisol wears `body_woman`, the grown T-shirt and shorts in her pink ramp, and `hair_marisol` (`caras-propias`). Her pregnancy is in her block and her lines, but not in her drawing (`caras-propias` 5.2).

## Goals / Non-Goals

**Goals:**
- Draw Marisol visibly pregnant in profile, readable at 16×28 while she walks, and keep the arm that swings across her waist in front of the belly.
- Keep the belly when she sits (the crouch cells the deck and the talk panel use), and keep every made cell exact by rule, tested in Python and GDScript.
- Build her body and clothes from the tracked grown parts, so a recipe run rebuilds them byte for byte and a change to `body_woman` reaches her.
- Make a wrong mix (a grown outfit on her body, or her headwrap on a grown body) visible to tests.

**Non-Goals:**
- Pregnant players or lobby choices.
- Any rule change: her block, seats and rations stay as `marisol` built them.

## Decisions

1. **A belly laid on, not a body reshaped.** Decided: the panza figure is `body_woman`'s walk frames with a small drawing laid on. The recipe entry's `bump` holds frame 0's pixels, moved by each frame's bob (0, −1, −1, 0, −1, −1). In profile the belly runs over rows 21 to 26 and stands 2 px in front of her waist at rows 22 to 24. It is shaded with skin row 0's light, base and shadow and closed by a black outline. Nothing is removed, so her head, arms, legs and feet are the grown woman's and her head anchors do not move. At this scale a seven-month belly is a 2 px curve in profile: more reads as a ball, and 1 px disappears in the walk's bob. Rejected:
   - An overlay part (an `item_` or a fifth layer). It would be drawn over a swung hand, and the grown crouch would delete its rows.
   - Scaling or redrawing the body by hand. Every pose would need drawing by hand, and nothing could be checked by rule.
2. **From the front, her hem dips.** From the front a belly does not change the outline at 16 px wide, and widening the outline would read as a wider woman, not a pregnant one. Decided: the body's front frames stay the grown ones, and the outfit's front facing takes an `over` bump. 4 px of the shorts' top row (row 25, columns 14 to 17) become the shirt's darkest key shade. The row above, the old hem, takes the shirt's base and shadow shades, so the hem dips a pixel over the belly. Rejected: a 2×2 light patch on the shirt, tried first. A flat patch says nothing about a shape under the shirt, and the hem's dip does.
3. **The arm stays in front.** In the MetroCity side walk the near arm swings over her waist on the raised frames. Decided: an `around` bump lays a pixel only where both the grown body frame and the part's own frame have room (transparent or an outline colour). A swung arm or a sleeve keeps its pixels and reads as drawn after the belly. The grown front's outline pixels are covered, so the belly's own outline closes the shape. An `over` bump lays every pixel; it serves the hem, which belongs to the shirt. Tested: no pixel of the arm changes, on the body or on the shirt, and the belly is never behind a grown woman's front. Rejected: drawing the belly as a layer under the arm. The arm is part of the body sheet, and splitting MetroCity's body into arm and torso layers would rework the whole pack.
4. **Seated, the belly rests on her lap.** The grown crouch deletes rows 21 to 23, the belly's widest rows, so a seated Marisol would lose it. Decided, in `poses.py` and `PoseRules` alike: the panza crouch deletes rows 19 to 21 (the chest above the belly) and 27 to 29 (the same shorts and leg rows as a grown crouch). Rows above 19 move down 6 px, so her head sits where a seated grown woman's does, and rows 22 to 26 move down 3 px. The belly lands on her lap (crouch rows 25 to 27). Rows 24 to 26 fold to the same rows as a grown crouch's, so the knees and feet are the grown ones and `body_woman`'s hand fix fits unchanged: `fixes/body_woman_panza.png` is a copy of it. Tested: her seated cells differ from a grown woman's only in rows 25 to 27.
5. **Lying and breathing use the grown rules.** The downed and dead cells come from the front walk frame 0, whose outline is the grown woman's (D2), so the grown lying rule and chest lift fit unchanged. From above, lying on her back, a 2 px belly would not read. Rejected: a lying belly drawn by hand, a fourth hand-drawn piece for a pose a player sees for seconds.
6. **The same figure machinery as `el-chama`.**
   - `LookPart.FIGURES` gains `panza`, and `poses.BODY_FIGURES` maps `body_woman_panza` to it.
   - `LookComposer` already reports a part drawn for another figure than its body's in `ComposedLook.fallbacks`.
   - A `figures` entry takes a `bump` only on the panza figure. The builder refuses: a panza part with no bump, a bump on another figure, an unknown facing or mode, a legend colour off the master palette or never drawn, a pixel that a raised frame lifts out of the cell, and an outfit whose grown body is not a figure body of the recipe.
   - An outfit's `around` room is checked against the grown body (`body_woman`). The builder finds it through the recipe: each figure body's `from` (`sources`).
7. **Her headwrap over her body.** Decided: `hair_marisol` is `over: body_woman_panza`. Its rows sit above the belly, so the sheet comes out byte for byte the same. Its `.tres` names the panza figure, so her headwrap on a grown body is reported.
8. **Ids, names, nobody else.**
   - `body_woman_panza` is "Cuerpo de mujer embarazada" / "Pregnant woman's body".
   - `outfit_tee_shorts_panza` is "Pulóver y short sobre la barriga" / "T-shirt and shorts over the belly".
   - Her look keeps her skin row and pink ramp (`caras-propias`).
   - Only her look wears the parts (tested). `Pinta.BODIES` stays the two grown bodies.
9. **Imported sheets in tests.** Godot imports a texture with its alpha border fixed, which colours each transparent pixel after its nearest opaque neighbour. A transparent pixel beside the belly therefore differs from the grown sheet's, though nothing is drawn there. Decided: the GUT checks compare transparent pixels as equal (`PoseRules.same_pixel`). The Python tests read the tracked PNGs directly and compare every pixel.

## Reference games

`reference/` is cloned in the main checkout. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `sprites/HeroSprite.java`, `updateArmor()` and `tiers()`: each armour tier is a whole row of one sheet, read with the same frame indices for idle, run, die and attack, so a changed figure plays the same animations. Borrowed: her figure is the grown frame layout with every animation in place, and only the drawing changes. Rejected: drawing each variant by hand, as SPD does per tier. Hers is made by rule from the grown frames.
- **DCSS**, `crawl-ref/source/tilepick-p.cc`, `tilep_fill_order_and_flags`: doll parts are drawn back to front, with the hands (`TILEP_PART_HAND1`, `TILEP_PART_HAND2`) last, and the order changes for skirts and trousers. Borrowed: what is held in front stays in front. Laying the belly around the arm (D3) has the same effect as drawing the arm after it. Rejected: reordering layers per look, since our four layers (body, outfit, hair, item) are fixed.
- **Brogue CE**, `src/brogue/Monsters.c`, `monsterDetails`: a creature's condition (captive, flying, an ally) is told in its sidebar text, because its glyph cannot change. Rejected for her: her state shows in her outline, so a player who never opens a panel still sees it. Her talk lines already say it in words.
- **Don't Starve Together**, wiki page *Wolfgang*: one character is drawn on different body shapes (wimpy, normal, mighty) through the same animations. Borrowed: the same person, clothes and animations on another body shape. Nothing is taken: no art, names, numbers or text from DST.

## Risks / Trade-offs

- **Another figure to keep.** A new pose cell needs a panza rule too. The per-figure made-cell lists and their invariant tests in both languages fail first if one is missing.
- **Her clothes are drawn for her figure.** Another outfit, or an item at her waist, means another `figures` entry.
- **A grown part change moves her.** That is intended (D6). The recipe test rebuilds the tracked sheets and fails if they were not rebuilt.
- **The belly is 2 px.** It is the smallest change that reads in profile, and from the front only the hem shows. Tested: 2 px at rest, and further than a grown woman on every step.
