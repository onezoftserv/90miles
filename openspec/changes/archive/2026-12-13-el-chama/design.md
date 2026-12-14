# Design: el-chama

## Context

Every person in the game is a composed look: a body sheet, an outfit and a hair part from `assets/art/characters/parts/`, blended by `LookComposer` in the 320×128 frame layout (rows 0 to 2 face down, side and up: walk in columns 0 to 5, crouch 6 and 7, swim 8 and 9; row 3 holds the two downed cells and the dead one). Only the walk frames are drawn. `tools/art/poses.py` makes the rest by rules taken from the MetroCity figure: the crouch deletes rows 21 to 23 and 27 to 29 and drops what is above, the lying cells move rows 0 to 17 as the head block by (5, 13), delete rows 18 and 19 and turn rows 20 and below on their side, and the second downed cell lifts the chest columns 7 to 11 a row. `PoseRules` (`tests/helpers/pose_rules.gd`) is the GDScript copy the GUT tests check every part with. `body_man` and `body_woman` share one alpha mask, so every overlay fits both. `caras-propias` gave Yunior a head of his own but left him on `body_man` (its D11, follow-up 5.1): any body shorter than the MetroCity one broke those rules.

## Goals / Non-Goals

**Goals:**
- Draw Yunior shorter than every grown figure, on the same feet and footprint, in every pose: walk, crouch (seated), swim, downed and dead.
- Keep the pose rules exact: every made cell of a boy part is its walk cell under the boy's rules, tested in Python and GDScript like the grown ones.
- Build his body and clothes from the tracked grown parts, so no new pack or hand-drawn sheet is needed, and a recipe run rebuilds them byte for byte.
- Make a wrong mix (a grown part on the boy's body, or his on a grown body) visible to tests.

**Non-Goals:**
- Marisol's belly, or any other body shape.
- Boy parts in the lobby, or a second child.
- Any rule change: his seats, swim and rations stay as `yunior` built them.

## Decisions

1. **Shrink the torso, keep the head and the feet.** Decided: the boy is the MetroCity figure with three torso rows taken out of each walk frame (rows 19, 21 and 23 of a frame at rest), everything above moved down, the feet and the 16 px footprint unchanged. A twelve-year-old reads at 16×28 as a shorter body under a head of the same size, which is how children are drawn at this scale; the head stays whole, so `hair_yunior` and its tests need only a 3 px move. Alternate rows come out, so the shirt keeps its shoulders, a plain row, the row with the arms and the hem, and the outline stays closed. Rejected: scaling the frame down (a 0.9 scale smears 1 px outlines), shortening the legs (the shorts and knees are what the crouch fix redraws, and short legs read as squatting), and a hand-drawn body (it would need every pose drawn by hand and could not be checked by rule).
2. **The cut follows the walk's bob.** The MetroCity walk raises the body a row on frames 1, 2, 4 and 5 (bobs 0, −1, −1, 0, −1, −1). Decided: on a raised frame the cut takes rows 18, 20 and 22, the same body rows one higher, so each frame loses the same stripes of shirt and the walk keeps its rhythm. Rejected: one fixed set of rows for all six frames, which took a shading row on some frames and a hem row on others and made the shirt flicker as he walked.
3. **The boy's pose rules are the grown ones moved to his rows.** Decided, in `poses.py` and `PoseRules` alike:
   - *Crouch:* delete rows 23 and 27 to 29, move rows above 23 down 4 and rows 24 to 26 down 3; rows 30 and 31 stay. His torso is already three rows short, so he loses one torso row where an adult loses three, and the shorts and legs fold exactly as an adult's: his crouched head sits 1 px under an adult's crouched head.
   - *Lying:* his neck row is 21 (the grown 18 plus his 3), so rows 0 to 20 are the head block, moved by (5, 10) to lie where an adult's head lies; row 21 is deleted; rows 22 and below turn on their side to column 33 − y (the grown 31 − y, two columns on), so his shoulders meet the head block where an adult's do and his feet end 2 px nearer.
   - *Chest lift:* columns 9 to 11, the columns his shorter chest lies in.
   Rejected: one rule set with the boy's rows as parameters of every function, which made the grown rules harder to read than the three short boy rules beside them.
4. **The hand fixes fit unchanged.** `body_man`'s hand-drawn fix (the crouching knees over rows 27 to 29 and the shut eyes of the dead cell) lands on the same rows of the boy: his shorts fold to rows 27 to 29 as an adult's do, and his lying head sits where an adult's sits. Decided: `fixes/body_boy.png` is a copy of `fixes/body_man.png`, applied by the same `compose.apply_fix` step; the builder takes `--fixes` so its tests can point at a scratch copy. Tested: the crouch keeps the knee rows and the invariant holds with the fix pixels exempt, as for the grown body.
5. **Parts name their figure.** Decided: `LookPart.figure` (a `StringName`, `""` for the MetroCity figure, `"boy"` for his), checked by `LookPart.problems()` against `LookPart.FIGURES`. `LookComposer` still blends a part drawn on another figure than its body's, and adds a line to `ComposedLook.fallbacks` with a warning. The fallbacks list is what every look test already reads for a missing part, so a grown hat on Yunior fails those tests by name, and a player never sees a hole. Rejected: refusing to blend (a mismatch would draw a bald or naked figure in a release build), and hiding or cutting the part (it hides the mistake).
6. **The recipe builds figures first.** Decided: `companions.json` has a `figures` list of `{id, from, figure, outline}` entries, with `over` for an outfit (its body of that figure). `companions.py` builds each from the tracked grown part's walk frames: shrink, the figure's rules, the fix, the black rim over its body, then the invariant by the figure's rules. Figures build before the heads, so `hair_yunior` (now `over: body_boy`, its rows 3 blank rows lower) rims over the boy's body built in the same run. The builder refuses an unknown figure, a body with `over`, an outfit over a body of another figure, a source that is not built, and an id that is not a body or an outfit. The tracked grown parts stay the source of truth: change `body_man` and the boy follows on the next run.
7. **Ids and names.** `body_boy` ("Cuerpo de niño", "Boy's body") and `outfit_tee_shorts_boy` ("Pulóver y short de niño", "Boy's T-shirt and shorts"), the grown id with `_boy`. Yunior keeps skin row 1 and the sky-blue ramp of `caras-propias` D8; his look file names the two parts and `hair_yunior`.
8. **Nobody else, not in the lobby.** Only Yunior's look wears boy parts (tested), and `Pinta.BODIES` stays the two grown bodies: a player picks among adults.

## Reference games

`reference/` is cloned in the main checkout. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `sprites/HeroSprite.java` (`FRAME_WIDTH` 12, `FRAME_HEIGHT` 15) beside `sprites/ImpSprite.java` and `sprites/WandmakerSprite.java` (their constructors: `new TextureFilm(texture, 12, 14)`): the small NPCs are drawn a row shorter in frames of the same width and stand on the same tile. Borrowed: a smaller person is a shorter drawing on the same footprint. Rejected: a frame of another size, because every pose, anchor and portrait here reads the one 32×32 layout.
- **DCSS**, `crawl-ref/source/tilepick-p.cc`: `tilep_species_to_base_tile` gives each species its own base doll (the kobold's and the halfling's are smaller), and `tilep_calc_flags` hides or cuts the equipment layers that do not fit a base's shape (a naga's or centaur's body armour is cut at the bottom, its boots hidden). Borrowed: a base body per figure, and a check that knows a layer drawn for one shape does not fit another. Rejected: cutting or hiding at draw time; here each part is drawn for its figure, and a mismatch is reported (D5).
- **Brogue CE**, `src/platform/platformdependent.c`, `glyphToUnicode`: small creatures are lower-case letters (`g` goblin, `k` kobold, `m` monkey) and big ones capitals (`O` ogre, `T` troll), so size reads from the glyph's own shape, not a label. Borrowed: Yunior reads as a child from his outline alone, with no badge or name tag.
- **Don't Starve Together**, wiki page *Walter*: the boy scout is drawn shorter than the grown cast and moves through the same animations as everyone. Borrowed: the same animation set on a shorter figure (his walk, crouch, swim and lying cells are made by the same kind of rules as everyone's). Nothing is taken: no art, names, numbers or text from DST.

## Risks / Trade-offs

- **Two figures to keep.** A new pose cell needs a grown rule and a boy rule; the per-figure made-cell lists and their invariant tests in both languages fail first if one is missing.
- **Overlays need a boy copy.** Any part he wears is drawn for his figure: an item in his hand or another outfit means another `figures` entry. Today he wears three parts.
- **A grown part change moves the boy.** That is intended (D6); the recipe test rebuilds the tracked sheets and fails if they were not rebuilt.
- **Head anchors move with him.** The composite's head anchors are measured per pose family, so his speech bubble and badge sit 3 px lower while he stands. Tested: his walk anchor is lower than El Chino's.
