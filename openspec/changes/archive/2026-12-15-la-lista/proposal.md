# Proposal: la-lista

## Why

The owner asked for Don't Starve Together's HUD patterns. In the workbench list the highlighted recipe is only a colour change, and a refused choice changes nothing in the list: the "Te faltan materiales." line shows in the notice area, away from where the eye is. DST's crafting menu slides the hovered recipe out, and a craft that can't be done gets a shake, so the answer is where you are looking.

## What Changes

- The highlighted row in the crafting list (bench and raft) stands 2 px right of the others, besides its sun-yellow colour.
- A refused choice shakes its row sideways in whole pixels (-2, 2, -2, 1, -1, 1, 0, a step every two frames, about a quarter of a second), and the notice line still shows.

## Solo

HUD only, on the local peer. `test_craft_list.gd` adds a solo test.

## Calls made without the owner

1. A 2 px slide, not an arrow glyph: the rows are cut at 29 glyphs to fit the panel, and an arrow would cost one.
2. The shake does not replace the notice line: the line says why, the shake says "no".

## Impact

Drawing only on the local HUD; nothing in the simulation changes.
