# Design

## Context

Several HUD pieces keep clear of the HUD's windows. They ask through `avoid` callables that end in `RunHud.panel_rects`, once or more a frame each.

## Decisions

- **D1 Keep the nodes, not the rects.** A window can move, hide or change its look within a frame, so its rect, visibility and theme variation are still read when asked. Only which `PanelContainer`s exist is kept.
- **D2 The tree says when the list is old.** `SceneTree.node_added` and `node_removed` fire for every node, also those deep in a branch that moves as a whole, so no HUD piece has to remember to report a new window. A box that is on its way out has already been reported and is not kept again (`is_inside_tree`).
- **D3 Measure scripts by calling them.** Godot's profiler needs the editor. The probe calls each node's `_process` and `_physics_process` by hand and times the call, so it costs one more simulated step a frame while it measures, and its wall-clock numbers are taken before that. It compares builds on one machine; CI does not run it, since runner speed varies 2.5 times.

## Measured

`reef_traps` island 6, seed 1, solo, scripts' ms a frame: 7.15 before, 5.91 after.

## Reference games

Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted: no mechanic is designed here.
