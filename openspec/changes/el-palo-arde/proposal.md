# Proposal

## Why

A look at what landed since the 2026-12-22 art and sound review. The wreck, the drowned man, the seven reef scenes, the things that float by, the Miami fisherman and the new screens match the rest. The weakest is the lightning at sea (`el-rayo-en-el-palo`):

- **A bolt burns the sail and nothing burns.** The costliest strike in the game leaves the same torn blue rags as a gust, so a player who left the sail up is not shown what took it.
- **A bolt in the sea leaves nothing**: the flash, then flat water, 4 tiles from the raft.
- **The sail has no sound at all**: not when it is set or furled, not when the squall tears it off.

## What Changes

- A struck sail burns on its yard for 7 s, smokes for 6 more, and what is left is black rags on a charred yard. A mast whose sail came down in time only smokes.
- A bolt in the water throws up a column that falls back into a ring and a wisp of steam.
- Two generated sounds: canvas and rope when the sail is worked, cloth tearing when it goes. The fire crackles and the water splashes with sounds the bank already has.

## Capabilities

### Modified Capabilities

- `art-pass`: one requirement is added.
- `audio`: one requirement is added.

## Impact

`palo_ardiendo.png`, `rayo_en_el_mar.png`, a fourth frame of `raft_sail.png`, `sail_cloth.wav` and `sail_rip.wav` (own work); `crossing_strike_look.gd` (new, a node of `crossing.tscn`), `sail_point.gd`, `sea_lightning.gd` (when the mast was struck, kept by every peer from the message it already gets), `world_sounds.gd`, two numbers in `lightning_tuning.tres`. When bolts fall, where, whom they strike and what the sail loses are the same. `capture_crossing_gameplay` gains `--sights`, `--storm` and `--fisherman`, and `capture_islands` gains `--parajes`. Tests in `test_el_palo_arde.gd` (one offline player).
