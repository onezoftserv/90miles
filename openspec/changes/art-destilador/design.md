# Design

## Context

`art-objetos` (PropLook, one still frame per look, hand sources rimmed by `tools/art/structures.py`) is the pattern; the still was added by `agua-dulce` the same day with a code drawing.

## Decisions

- **D1 Five looks from the state the still already syncs.** `cups` picks `empty`, `one` or `two` (clamped, so a tuning with more cups still draws); `dripping` adds `_drip` only where the sheet has that frame, so a full still (which counts no sun) never asks for a frame that is not there. Alternative: separate drip overlay drawn in code; rejected, it brings code drawing back.
- **D2 The sheet is clear plastic over the jug.** A filled tent of the lightest blue with a white sheen and the jug seen through it, because a 1 px line of sheet would be rimmed to the dark outline by the builder. The stones are 4x3 so they keep a lit pixel inside the rim.
- **D3 Same ground line.** `ART_FOOT_PX` 1.0 puts the 13 px frame at y -12..0 and x -8..8, the box the rectangles used, so nothing around it moves.

## Reference games

Art only; no mechanic changes. The look follows our own art direction C and the art-objetos sheets (no reference-game art or data used).

## Risks / Trade-offs

- A 16 px tent reads as a still only up close; the item icon and the prompt name it. The art-review gallery can refine the frames later without code changes.
