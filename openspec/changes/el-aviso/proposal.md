# Proposal: el-aviso

## Why

The owner asked for Don't Starve Together's text patterns. The refusal row ("Te faltan materiales.", "No tienes nada ahí.") switches on and off in one frame. It is easy to miss a line that appears with no motion, and a line that vanishes mid-read feels cut. DST's spoken refusals pop up and fade away.

## What Changes

- A refusal line rises into its row from 2 px lower, one whole pixel every two frames.
- In its last 0.3 s it fades out instead of vanishing.
- The resting line (the selected item's effect) neither pops nor fades. The text and the 2 s it shows do not change.

## Solo

HUD only, on the local peer. `test_el_aviso.gd` has exactly one player, offline.

## Calls made without the owner

1. A 2 px rise, not a slide from the side: the row is centred text in a 400 px panel, and a sideways move would read as a scroll.
2. The panel rises and fades with the line, so the frame never shows empty.

## Impact

Drawing only on the local HUD; nothing in the simulation changes.
