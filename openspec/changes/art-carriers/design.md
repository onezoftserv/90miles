# Design: art-carriers

## Context

`RouteSighting` (a route logic file the redesign thread is still extending) drew its own placeholder; `CrossingDeck` had two cases (car, else raft); `RaftLocker` and `RaftStove` drew rectangles. The art pipeline (`tools/art/*.py`) builds sheets from packs plus hand sources; no pack has a dolphin's back, a Cuban fishing boat, a loggerhead or a tin stove.

## Decisions

- **D1 Drawn in code, not cut from packs.** `tools/art/carriers.py` places shapes (ellipses, polygons) and small key grids on a canvas, then rims with `rim.py`. Re-running writes the same bytes (`test_carriers.py`). It also writes the SpriteFrames `.tres`, so frame regions never drift from the sheets.
- **D2 Vieja is one drawing at two scales of use.** The sighting and the crossing deck share one 64x32 Vieja: the deck version is rimmed in the dark tones (a vessel is a structure), the sighting in black (an actor). She is big because she carries two.
- **D3 The boat deck is taller than the deck rect.** The deck rect is 4x2 tiles; a boat moving north must be longer than wide, so the frame is 64x72 centred on the rect: riders stand on the open middle deck; bow and wheelhouse overhang. Its water row is 66 (`deck_water_rows`).
- **D4 The look is a child, not edits to the route logic.** `SightingLook` reads `RouteSighting.shown()`, `route.vessel` and `stage()` every frame; `route_sighting.gd` only adds the child. Every peer draws its own copy of the host's care state, as the prompts already do.
- **D5 Dolphins side-on, everywhere.** The sharks are side-on fins in the world and on the crossing, so the pod is too; each dolphin rests under the water between surfacings so three never move in lockstep.
- **D6 Animation on the peer's clock.** `StructureArt.loop_frame(seconds, fps, count, phase)`: drawing only, never synced.
- **D7 Budgets.** Creature animations keep at most 4 unique frames (dolphin split into SURFACE and DIVE); structures at most 6.

## Reference games

Art only: no mechanic (time, meters, stealth, generation, AI, items) is designed or changed, so the reference-game check for mechanics does not apply and none was borrowed. The look follows our own art direction (`docs/ASSETS.md`, direction C) and the existing in-repo sprites: the shark's side-on fin on a water line, the patrol boat's side-on hull with a 1 px bob, the raft's whole/worn/breaking deck frames.

## Risks

- The boat's bow and stern overhang the deck rect, so a rider walking to the rect's corner stands on water-coloured pixels beside the hull. The rect is the boat's beam, so only the bow taper shows it.
