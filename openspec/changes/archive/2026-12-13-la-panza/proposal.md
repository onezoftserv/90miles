# Proposal: la-panza

## Why

Marisol is seven months pregnant (`docs/CHARACTERS.md`), and the game already plays her that way: she eats for two, cannot swim or climb, rides only a raft, a boat or the almendrón, and Rodríguez lets a party with her go once. Her drawing does not say it. Since `caras-propias` she has a head of her own, but she still stands on `body_woman`, the grown MetroCity figure every woman in the cast shares. `caras-propias` left this as follow-up 5.2 ("a body shape"). `el-chama` then gave the art tools figures: a body built from a tracked grown part by a rule, with pose rules of its own. A belly is another figure.

## What Changes

- **A panza figure.** A new body part, `body_woman_panza`, built by `tools/art/companions.py` from `body_woman`. A small drawing in the recipe (the entry's `bump`) is laid on every walk frame and moves with that frame's bob. In profile the belly stands 2 px in front of her waist at rest, and on every step it stays in front of where a grown woman's front would be. Nothing is taken out, so her head, arms, legs and feet are the grown woman's.
- **The arm stays in front.** An `around` bump lays a pixel only where the grown body and the part's own frame have room (transparent or an outline colour). An arm swung over her waist, or a sleeve, keeps its pixels and reads in front of the belly. An `over` bump lays every pixel.
- **Her clothes over it.** `outfit_tee_shorts_panza` is the T-shirt and shorts with the same belly in profile, in the clothing key colours, so each look's ramp recolours it. From the front, her shirt's hem dips over the belly: 4 px of the shorts' top row become the shirt's darkest shade, and the row above takes its light and mid shades. From behind she is the grown woman.
- **Seated, the belly rests on her lap.** The grown crouch takes out rows 21 to 23, which are the belly's widest rows. The panza crouch takes out the chest rows 19 to 21 instead, plus the same shorts and leg rows. Her head drops as a grown woman's does, and the belly lands on her lap. The knees and feet are the grown ones, so `body_woman`'s hand fix fits her unchanged. Lying and the breath frame use the grown rules.
- **Her look wears the figure.** `scenes/npc/looks/marisol.tres` wears the two parts, and `hair_marisol` is drawn over `body_woman_panza` (same bytes, since its rows sit above the belly). `LookPart.FIGURES` gains `panza`, and `LookComposer` reports a panza part mixed with a grown one, as it already does for the boy's figure.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: Marisol is drawn seven months pregnant, in every pose, and her parts name the panza figure.

## Solo

Drawing only. No rule, meter, seat or message changes, and nothing needs a teammate. One offline player meets Marisol under her palm on the sandbar, drawn on the panza figure: from the front her shirt's hem dips over the belly, and in profile the belly stands 2 px out. `test_la_panza.gd` plays that meeting through the real shell.

## Out of scope

- **Pregnant players.** *Tu pinta* keeps the two grown bodies, and a test keeps `body_woman_panza` out of its list.
- **Her other clothes.** She wears one outfit. Another outfit on her would need another `figures` entry.
- **Story beats about the baby.** The *Todos* credits line already names the baby. This change is drawing only.

## Impact

- Art tools: `tools/art/poses.py` (the panza crouch, `bump_walk`, `BODY_FIGURES`), `tools/art/companions.py` (the `bump` of a `figures` entry, and the grown body of a panza outfit taken from the recipe), `tools/art/companions.json`, `tools/art/fixes/body_woman_panza.png`, and their tests (`test_poses.py`, `test_companions.py`).
- Art: `body_woman_panza` and `outfit_tee_shorts_panza` (PNG, `.tres`, `.import`), `hair_marisol.tres` (figure), and the licence blocks in `parts/License.txt` and `tools/art/fixes/License.txt`.
- Game: `LookPart.PANZA` in `LookPart.FIGURES`, and Marisol's look file.
- Tests: `test_la_panza.gd` (new), `test_look_parts.gd` (shipped parts, the belly and figure checks), `tests/helpers/pose_rules.gd` (the panza crouch, `bump_of`, `bump_problems`, `same_pixel`).
- Docs: `docs/CHARACTERS.md`, `TASKS.md`, `caras-propias` task 5.2.
