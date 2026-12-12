# Proposal

## Why

The owner asked for a full pass over all the art on 2026-12-12 ("add a full pass on all the art to see what dosnt looks good or can be improved"). The ranked review is `docs/art-pass/review-2026-12-12/README.md`. After the creatures (`art-bestiario`) and the world objects (`art-objetos`), three findings are left in this pass:

- **4. The raft's fittings are item icons.** `RaftFittingsLook` stuck the icon of the item each fitting is made from onto the deck (the tarp's icon for the toldo, an inner tube's for the defensas and the stuffed tube, the nails' for the clavazón, the drum's for lo-pesao), and `SailPoint` drew the tarp sail as a pale code polygon on a 1 px line. `TASKS.md` still lists "Real art for the toldo, the defensas and the clavazón on the raft (today the item icons stand in)".
- **5. The title screen has no raft.** A game about a raft crossing opens on a sunset sea with nothing on it.
- **6. The weakest item icons.** Nine icons read as something else at a glance: the rock-pool salt (a white cone), the atarraya (a checked tent), the outboard motor (a stool), the fins (two black tubes), the tyre sandals (two cans), the guamo (a blob), the unripe sea grapes (one leaf), and the raw and roast hutía (one shape twice).

## What Changes

Art only: no synced value, simulation number, content field or behaviour changes.

- **Raft fittings sheet** (`structures/raft_fittings.png`, five 32x20 frames, rimmed in dark wood): the toldo's blue tarp on sticks, a tube fender (drawn mirrored on the right), the clavazón's nailed plank, the float drum lashed at the stern, and the stuffed tube's arc under the bow. `RaftFittingsLook.PIECES` maps each fitting to its frame instead of an item.
- **Tarp sail sheet** (`structures/raft_sail.png`, three 32x32 frames, rimmed in dark slate): the blue tarp hung square from a driftwood yard on its mast, set (bellied), furled on the yard, and torn to strips. `SailPoint` draws the frame for its sail's state with `PropLook` (from `art-objetos`); its colour and length constants go.
- **A raft on the title screen**: an 80x44 silhouette of a raft under its square sail, two people aboard, rim-lit by the sun, out on the sun's glitter below the description panel, swapping between two frames (the raft a pixel up on the swell) every 0.9 s. Built by `tools/art/ui.py` as the UI kit piece `title_raft` (both frames side by side).
- **Nine icons redrawn by hand** in their existing `fixes/items/<id>.png` sources: salt crystals on a rock, the cast net hung from its coiled line, an outboard motor with cowl, tiller, leg and propeller, a pair of ribbed fins, tyre-rubber soles with rope thongs, a conch with its spire cut off and a pink lip, a green grape bunch with its round leaf, the whole raw hutía, and the hutía roasted on a skewer. The ripe sea grapes are redrawn too, as the same bunch ripe and a grape fuller, so the pair reads as one fruit at two stages.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: new requirements "Raft fittings and the sail are drawn as themselves" and "The title screen shows a raft".

## Impact

- Art tools: `tools/art/fixes/structures/raft_fittings.png` and `raft_sail.png` with their `structure_sheets.json` entries; ten `tools/art/fixes/items/*.png` redrawn; the `title_raft` piece in `tools/art/ui_kit.json` (and `tools/art/test_ui.py` counts it); licence blocks.
- Built art: two structure sheets and their `_frames.tres`, ten item icons, `ui/title_raft.png`.
- Code: `scenes/art/raft_fittings_look.gd` (frames and the mirrored fender), `scripts/crossing/sail_point.gd` (`look()`, drawn through `PropLook`), `scenes/shell/title_screen.tscn` and `.gd` (the `Raft` node and its bob).
- Tests: new `test_art_balsa.gd` (with a 1-player offline test); `test_raft_fittings.gd` messages name fittings, not icons.
- Manual: new `tests/manual/capture_art_balsa.tscn` (title, beached raft, sail states at sea) for before and after shots.
