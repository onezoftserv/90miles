# Proposal

## Why

The owner asked for a full pass over all the art on 2026-12-12 ("add a full pass on all the art to see what dosnt looks good or can be improved"). The ranked review is `docs/art-pass/review-2026-12-12/README.md`. After the creatures (`art-bestiario`), its third finding is the world objects: fifteen things a player walks up to and uses still draw themselves in code from flat rectangles, lines and a polygon, with no outline, beside hand-pixelled structures, palms and players:

the fish trap (`Nasa`), the drying rack (`Tendedero`), the bundle spread open (`JabaAbierta`), the pot on the fire (`Caldero`), the Ánimo set pieces (`AnimoPlace`: the Virgencita's niche, the wrecked raft, the cairn, and the flower on a tended place), the chest (`Chest`, whose comment still says "Placeholder until the chest's art"), the domino box (`DominoBox`), the comité's porch (`ComitePost`), the bottle's wreck (`BottleWreckLook`), the buried cache (`BuriedCache`), the manual's stand and loose pages (`ManualStand`, `ManualPage`), the cave's crevice (`CaveCache`), the rite's flowers (`RitePoint`) and the promise candle (`PromisePoint`).

## What Changes

Art only: no synced value, simulation number, content field or behaviour changes.

- **A sheet per object, one frame per look**, drawn by hand in the master palette and rimmed in the structures' dark outline tones by `tools/art/structures.py`: the trap's five states (empty, baited, one catch, two or more, torn open), the rack and a raw and a dried piece hung from it, the cloth and a lump of load, the pot empty and at three broth levels, the shrine, the wreck, the cairn and the laid flower, the chest shut and open, the domino box locked and open, the porch dark and lit, the wreck marker, the cache buried and dug, the manual stand with none to three pages and strapped together, a wet page, the crevice with its glint and searched, the shore's wild flowers and a laid flower, and the candle unlit and lit.
- **`PropLook`** (`scripts/art/prop_look.gd`), a small static helper: draw one frame of a `SpriteFrames` by look name, centred on the object, its ground row `foot_px` below the object's position, on whole pixels. Each object keeps its own `_draw()` and asks it for the frame its state names (`look()`), so nothing about when it redraws changes.
- Repeated parts stay repeated: the rack draws one hanging piece per hung item and the bundle one lump per item, 5 px and 3 px apart, up to four, as the code drew them.
- The comité's pool of light stays code-drawn circles under the porch; only the porch becomes a frame.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: new requirement "World objects are drawn from frames".

## Impact

- Art tools: fifteen hand sheets in `tools/art/fixes/structures/`, their entries in `structure_sheets.json`, licence block.
- Built art in `game/assets/art/structures/`: fifteen sheets and `_frames.tres`, licence block.
- Code: new `scripts/art/prop_look.gd`; `_draw()` and a `look()` in `nasa.gd`, `tendedero.gd`, `jaba_abierta.gd`, `caldero.gd`, `chest.gd`, `animo_place.gd` (`piece_look()`, since `IslandSign` already has a `look` field), `domino_box.gd`, `comite_post.gd`, `bottle_wreck_look.gd`, `buried_cache.gd`, `manual_stand.gd`, `manual_page.gd`, `cave_cache.gd`, `rite_point.gd` (`looks()`) and `promise_point.gd`; their colour and rectangle constants go.
- Tests: new `test_art_objetos.gd` (with a 1-player offline test).
- Manual: `tests/manual/capture_art_review.tscn` shows the objects that lie flat on the sand (it hid them under its fallback floor) and the states the old drawing could not show apart.
