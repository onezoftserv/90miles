## Why

The first picture of the game was four flat bands of colour, a yellow half circle and a few white dashes. It said nothing about where the boat leaves from, and it is what a new player sees behind every menu.

## What Changes

- The title and every menu before a run show Havana at sundown from the water: a dithered sky with stars and high thin cloud, the sun half under, a bank of cloud that drifts, and the shore left behind, with its dome, its tall hotel, its sea wall and the castle's light.
- The sea under it is drawn in deeper bands with swells that open out toward the raft and the sun's road broken on them.
- The horizon stands 20 px higher, so the sun and the city are clear of the menu and the description.

## Impact

- Specs: `art-pass`.
- Code: `scenes/shell/sea.gdshader`, one `sea_material.tres` for both scenes that use it; tool `tools/art/title.py`.
- Looks only.
