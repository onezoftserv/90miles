# Design

## Context

See proposal.md for why, and `docs/art-pass/review-2026-12-12/README.md` for the ranked review and the before and after shots (also in the project files under `art-review/`).

How these are drawn today: `RaftFittingsLook` (a `Node2D` child of a beached `Raft` or of the `Crossing`) rebuilds one `Sprite2D` per fitting spot from the fitting's item icon whenever the fittings it reads change. `SailPoint` (the mast's interactable) draws a line and a polygon in `_draw()` for the sail's state. `TitleScreen` is a sea shader under the logo, the menu and a description panel. Item icons are 16x16 builds of `tools/art/item_icons.json`; these nine are `hand` entries whose sources were rough first drafts.

## Decisions

### D1. Fittings and sail through the structure builder

Both sheets are hand sources in `tools/art/fixes/structures/`, built by `structures.py` like the fifteen `art-objetos` sheets: the fittings are wood and rope things, rimmed in `#45283c`; the sail is cloth on a pole and rimmed in `#222034`, the same tone as the tarp-like objects of `art-objetos`. Every colour is in the master palette. No pack was fetched (the network refuses opengameart.org and kenney.nl here), so the builder ran on a recipe holding only the two new sheets; the full recipe has both entries appended.

### D2. A fitting's look is its own frame, not its item's icon

`PIECES` keeps its keys and spots and names a frame of `raft_fittings_frames.tres` instead of an item. The sprites stay `Sprite2D` children rebuilt only when the fittings change, so nothing about when the look updates changes, and the look no longer needs the content database. One frame is drawn per spot; a look listed in `MIRRORED` (the fender) is flipped on the deck's right half, so both fenders face outward from one drawing. The frames are 32x20 and centred on the old spots, which already put each fitting where it belongs on the 64x32 raft.

### D3. The sail is the tarp, square on a yard

The fitting is made from the sandbar's blue tarp (`raft_vela` takes one `tarp`), so the sail is that blue tarp, not the pale cloth the polygon drew, hung square from a driftwood yard the way a balsero rigs a sheet of tarp: set, it bellies away from the viewer with its sheets down to the deck; furled, it is rolled on the yard and tied; ripped, strips hang from the yard and the mast stands bare. The frame's bottom row is the mast's foot on the point (`ART_FOOT_PX` 0), so the mast stands where the line stood. Rejected: the old triangle off one side of the mast (a lateen shape no raft of tarp and sticks carries) and an animated flapping sail (the crossing already scrolls and bobs; a still frame per state reads at a glance, as in `art-objetos` D2).

### D4. The title raft is a UI kit piece with two frames

The raft is a silhouette in the sky's darkest colour with the sun's orange on its top edges, so it reads against the sea bands and the glitter in front of the sun; it sits under the description panel, clear of the menu and the panel, where the glitter column runs. It is built by `ui.py` (UI art is under the palette rule, not the outline rule) as one 160x44 icon holding both frames, and drawn by a `TextureRect` with an `AtlasTexture` window that `TitleScreen` moves between the two frames every `RAFT_BOB_S`. The title duplicates the window on ready, so the bob never edits the scene's shared sub-resource. The bob is one pixel every 0.9 s: motion, not a flash, so the reduce-flashes setting has nothing to hold back.

### D5. Icons stay hand-drawn, in the builder's box

Each redraw replaces its `fixes/items/<id>.png`; the recipe entries do not change. Each source is a whole icon (closed black outline on its edge ring, inside the 14x14 box, palette only), and no two of the 106 icons share a silhouette (`items.py` refuses otherwise). The raw and roast hutía now differ in shape, not only colour: the raw one lies whole with ear and tail, the roast one is rounder, on a skewer, its legs tied. The ripe sea grapes (`sea_grapes`, a small bunch with no leaf) are redrawn as the new green bunch ripe, with one grape more so the two silhouettes stay apart: a fruit at two stages should look like one fruit.

## References

- DCSS: `tilepick-p.cc` `tilep_equ_armour()` and `tilep_equ_weapon()` give a worn item its own doll tile (a `TILEP_` part), not the item's floor icon (`tileidx_item()`). Borrowed: a fitting on the raft has its own drawing, made to sit on the raft, not its item's icon.
- Shattered Pixel Dungeon: `sprites/HeroSprite.java` `updateArmor()` and `tiers()` redraw the hero from the armour tier worn. Same idea: what the vessel carries shows on the vessel. Its `scenes/TitleScene.java` `create()` and `placeTorch()` set two small looping `Fireball` animations beside the banner. Borrowed: one small, slow animated thing on the title, never in the way of the menu.
- Brogue CE: `src/brogue/MainMenu.c` `titleMenu()` and `drawMenuFlames()` animate flames behind the title. Rejected for us: a full-screen effect would fight the sea shader; one raft on the glitter is enough. Brogue's glyph player shows no equipment at all, which is the opposite of what this finding asks for.
- Don't Starve Together (wiki, ideas only): "Mast" (a boat's sail is raised and lowered on its mast, and shows it), "Boat Bumper" (bumpers ring the hull and show where they are fitted) and "Boat Patch". Borrowed: a fitted thing is visible where it is fitted, and the sail's set and furled states read from the boat. No art, names, text or numbers taken.

## Risks / Trade-offs

- With the toldo and the sail both fitted, two blues sit in the middle of the deck, and the rider at the mast stands in front of the sail; the sail is drawn under the riders (`MAST_Z`) as before, so a rider is never hidden by it.
- The title raft is small (80x44 on 640x360) to stay out of the menu's way; a larger one would crowd the description panel.
