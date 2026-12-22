# Design

## Decisions

- **D1 The whale's distance is data.** Water creatures on a crossing keep a station 2 tiles off the deck's side. That is where a remora or a hammerhead belongs, and it is half a whale too near. `station_off_tiles` on `CreatureData` says it for each; only the whale changes. Every rider sees it wherever it is (a crossing's sighting has no radius) and its wake reaches the raft from anywhere, so nothing else moves.
- **D2 The blow has a rhythm.** One breath takes three seconds, two of them quiet. The old one flickered twice a second for the 15 s it stays.
- **D3 The fog is a shader.** The rings came from drawing a round gradient twice. A dozen lines of value noise push the same steps in and out by up to three tenths of the sight. The noise is held to the ground, not to the player: they walk through the banks. It costs one rectangle a frame; nothing is baked, so the first fog of a run has no hitch.
- **D4 The rule holds.** Inside half the sight nothing is grey; at the sight's end the grey is as thick as the two old layers were together (95 %), so no hole shows what the 8 tiles hide. Banks past that are told apart by shade and not by thickness.
- **D5 The pools are one flat piece.** A pool a cell would need art per cell and could cut across the cliff; one picture under everything else lies round the place's own cell, and the cups to drink from are still the island's finds round it.

## Rejected

- A bigger whale (two rafts long): at 640×360 its head or its tail would sit under the notices.
- Sheltering the fog's drift from the pause: it runs like the rain, which has always gone on.

## Reference games

The clones in `reference/` are not on the machine this was built on and no page was looked up. No rule moves, so nothing is borrowed; `la-fauna-del-cruce`, `la-neblina` and `la-piedra` hold what the reference games gave to each.
