# Proposal

## Why

`agua-dulce` brought the solar still (`destilador`) in after `art-objetos` had moved every self-drawing world object to frames, so the still is the one prop left drawn from rectangles and a half-clear polygon: it does not match the props around it and its cups read as loose blue bars.

## What Changes

- A hand-drawn sheet for the still, five 16x13 frames in the master palette, built by the structure builder and rimmed in the structures' dark tone: `empty`, `empty_drip`, `one`, `one_drip`, `two` (a clear sheet pitched over the plastic jug, held down by two stones; the water in the jug rises with the cups; a drop hangs under the sheet while it counts sun).
- `SolarStill` picks its look from its synced `cups` and `dripping` and draws it with `PropLook`, standing where the old drawing stood; its colour constants go.
- Its class comment says it counts daylight (dawn, day and dusk), as the spec and the item text do.

## Capabilities

### New Capabilities

### Modified Capabilities
- `art-pass`: the still joins the world objects drawn from frames (an ADDED requirement of its own, since "World objects are drawn from frames" lists its fifteen objects by name).

## Impact

- `tools/art/fixes/structures/destilador.png`, `tools/art/structure_sheets.json`, `game/assets/art/structures/destilador.png` (+ `.import`), `destilador_frames.tres`, `License.txt`.
- `game/scenes/structures/destilador.gd` (drawing only; no simulation change, nothing new synced).
- Tests: `game/tests/unit/test_art_destilador.gd`.
