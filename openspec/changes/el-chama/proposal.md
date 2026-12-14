# Proposal: el-chama

## Why

Yunior is twelve. Since `caras-propias` he has a head of his own, but he still stands on `body_man`, the grown MetroCity figure every adult in the cast shares, so on the cay, on the deck and in the talk panel he is as tall as Tomás. `docs/CHARACTERS.md` says he is small enough to ride the turtle with one adult and fits anywhere; the game already plays him that way (seats 0, half rations, a short swim), and the art should say it too. `caras-propias` left this as follow-up 5.1 because a shorter body broke two of the pose rules: the lying rule moves rows 0 to 17 as the head block, so a body shortened below the head would lose its chin there, and the crouch takes out torso rows a shorter body no longer has.

## What Changes

- **A boy's figure.** A new body part, `body_boy`, built by `tools/art/companions.py` from `body_man`: three torso rows come out of every walk frame, so his head sits 3 px lower over the same feet and the same 16 px footprint. On a raised walk frame the same body rows sit one higher, so the cut follows the walk's bob and the animation keeps its rhythm.
- **Pose rules per figure.** `poses.py` and its GDScript copy `PoseRules` get the boy's crouch, lying and chest-lift rules: the MetroCity rules moved to his rows. The crouch takes out his lower torso row and the same shorts and leg rows, the lying head block is his head and his neck row, and his body turns to lie with its shoulders where a grown body's are. The hand-drawn fixes of `body_man` (the crouching knees and the dead cell's shut eyes) fit him unchanged.
- **His clothes and head on that figure.** `outfit_tee_shorts_boy` is the T-shirt and shorts shrunk the same way, and `hair_yunior` is drawn over `body_boy` (the same rows, 3 px lower). His look (`scenes/npc/looks/yunior.tres`) wears the three; his skin row and sky-blue ramp stay.
- **Parts name their figure.** `LookPart.figure` (`""` for the grown figure, `"boy"`) on every part drawn for him. `LookComposer` reports a part drawn on another figure than its body's in `ComposedLook.fallbacks`, the list its tests already read, so a grown hat on Yunior or his crop on an adult shows up as a problem instead of floating a few pixels off.
- **The recipe builds the figure.** `companions.json` gets a `figures` list (a body or outfit shrunk from a tracked grown part), built before the heads; a run with no pack rewrites the tracked sheets byte for byte.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: Yunior is drawn as a boy, shorter than every grown figure in every pose, and a look part names the figure it is drawn for.

## Solo

Drawing only: no rule, meter, seat or message changes, and nothing needs a teammate. One offline player meets Yunior on his coast cay drawn on the boy's figure, shorter than the player, and the talk panel shows the same frame. `test_el_chama.gd` plays that meeting through the real shell.

## Out of scope

- **Marisol's belly** (`caras-propias` 5.2): another body shape, its own change.
- **Children in the lobby.** *Tu pinta* keeps the two grown bodies; a test keeps `body_boy` out of its list.
- **Other children.** Only Yunior is a child in the cast. A second child would wear the same figure with parts of their own.

## Impact

- Art tools: `tools/art/poses.py` (boy rules, per-figure made cells, the bob-aware shrink), `tools/art/companions.py` (the `figures` recipe list, `--fixes`), `tools/art/companions.json`, `tools/art/fixes/body_boy.png`, and their tests (`test_poses.py`, `test_companions.py`).
- Art: `body_boy` and `outfit_tee_shorts_boy` (PNG, `.tres`, `.import`), `hair_yunior` rebuilt, the licence blocks in `assets/art/characters/parts/License.txt`.
- Game: `LookPart.figure` and its check in `LookPart.problems()`, the figure check in `LookComposer`, Yunior's look file.
- Tests: `test_el_chama.gd` (new), `test_look_parts.gd` (shipped parts, the shrink and figure checks), `tests/helpers/pose_rules.gd` (the boy's rules).
- Docs: `docs/CHARACTERS.md`, `TASKS.md`, `caras-propias` tasks 5.1.
