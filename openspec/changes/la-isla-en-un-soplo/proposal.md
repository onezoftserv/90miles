## Why

An island is made and drawn in one or two seconds of a processor, and more on the late islands. Most of that time went on looking at the open sea cell by cell, over and over: most of a map is water nobody walks to. A player waits for it when an island begins again after a capture, when a kept run is gone back to and when they reach the next island before it is ready. The unit tests wait for it several times in nearly every file, and they are 44 of the 57 runner minutes that each pull request takes.

## What Changes

- **The same islands, by shorter ways.** The distances to the water, the walks from the landing, the ground's corners, the sea's soft edge and the search for a place are worked out with fewer looks. Every island, its art and its hash stay as they were for every seed.
- **A ground already worked out is not worked out again.** The island that begins again after a capture is drawn from what was kept of it, as the next island already was.
- **The game's own content folders are listed once.** Every question for a thing that is not there used to read the folder from the disk.
- Solo and co-op alike; nothing goes over the net.

## Impact

- Specs: `island-generation` (added "Faster ways make the same island"), `art-pass` ("Changing ground drawn without a freeze").
- Code: `island_grid.gd`, `poi_placer.gd`, `paraje_dresser.gd`, `island_layout.gd`, `terrain_art.gd`, `sea_mask.gd`, `terrain_view.gd`, `content_catalog.gd`.
- `NetVersion` is unmoved: two copies of the game, one with this and one without, make the same island.
