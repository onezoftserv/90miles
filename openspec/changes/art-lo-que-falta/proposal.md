# Proposal

## Why

`TASKS.md` still lists art for things that draw themselves in code from rectangles, lines and arcs, with no outline, beside hand-pixelled structures and players: the tracks of el-rastro ("art for tracks and the domino box"), the tide's cave chamber and its mark post and the lights ("sprites for the bundle, tide band, cave chamber, posts and lights"), and the secret cay's glint and needle ("Art for the shimmer's glint, the needle and the chest"). The owner asked on 2026-12-14 to make them.

Already done elsewhere, so not in this change: the domino box and the chest (the secret cay's chest is the same `Chest`) were drawn by `art-objetos`; the sealed bundle has its item icon and the open bundle its frames from `art-objetos`. The tide band (the wet speckle in `TideKeeper`) is left to the tide work in progress.

## What Changes

Art only: no synced value, simulation number, content field or behaviour changes.

- **Tracks** (`TrailMark`): one 16 px frame per kind and facing, three kinds (catch, ambush, cache) by eight ways, in the old prints' browns. The mark faces the nearest of eight ways to `toward`.
- **The tide's cave chamber** (`TideKeeper`): a chamber floor `high` (dry) and `low` (the sea in), with the creeping water drawn as rows of the `low` frame over the `high` one as the tide comes, as the old rectangle grew.
- **The tide mark post**: a `dry` and a `wet` post; the wet rows climb from the post's foot with the level, as the old dark rectangle did, and three warning tick frames replace the notches.
- **Lights** (`LightSpot`): a burning flare on the ground in two frames that alternate on the old beat, and a small carried flame in two frames at the hand, still tinted by the light's glow.
- **The secret cay's glint** (`WorldItemLook`): a small and a full glint; each shimmer opens small, then full.
- **The broken compass** (`CompassNeedle`): a dial and sixteen needle frames; the needle shows the frame nearest its angle.

Hand sources go through the existing builders: the chamber and the post through `tools/art/structures.py` (rimmed in the structures' stone tone), the rest through `tools/art/mood.py` (effects copied unchanged, as the sea and fire effects are).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: new requirement "The last drawn shapes have frames".

## Impact

- Art tools: two hand sheets in `tools/art/fixes/structures/` and their entries in `structure_sheets.json`; seven hand sheets in `tools/art/fixes/mood/` and their entries in `mood_fx.json`; licence blocks.
- Built art: `game/assets/art/structures/{cave_chamber,tide_post}.png`, `game/assets/art/fx/{trail_marks,secret_glint,flare_burn,hand_flame,tide_ticks,compass_dial,compass_needle}.png` and their `_frames.tres`, licence blocks. Own work, so no row in `CREDITS.md`.
- Code: `_draw()` in `trail_mark.gd` (with `look()` and `facing()`), `tide_keeper.gd`, `light_spot.gd`, `world_item_look.gd` (`glint_look()`) and `compass_needle.gd` (`needle_frame()`); their colour and shape constants go, except `TrailMark.PRINT` and `PRINT_DARK` (the ending picture draws with them) and `TideKeeper.WET_SPECK` (the tide band).
- Tests: new `test_art_lo_que_falta.gd` (with a 1-player offline test).
- Not done: the clinging swimmer's look at sea. Clinging is host-only state in `crossing.gd` today (`el-salvavidas` D4), so a look needs a new synced value there first; left as its own item.
