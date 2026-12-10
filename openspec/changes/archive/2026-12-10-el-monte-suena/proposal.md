# Proposal: el-monte-suena

## Why

Since la-chismosa the night is dark away from a light, and a player caught in it has nothing to steer by: the sea loop is the same level and the same place wherever they stand. The study's "El monte suena" row ("ambience tells you where the shore is in the dark") asks the ear to do what the eye cannot: the surf should come from where the water is and grow as you near it, and the inland and the lagoon should each sound like themselves.

## What Changes

- **Three place beds per peer.** `MonteAmbience` (one per peer, under the HUD beside `RunSounds`) reads the island's terrain around this peer's own player (the layout every peer already has) and sets:
  - **the surf** (`surf`): silent with no sea within 11 tiles, full within 1.5; heard from the side the sea lies on. The side is the pull of every sea tile within 12 tiles, nearer ones more: on a beach with the sea to the east it is fully right, in the middle of a small cay it is centred, and it slides as you walk.
  - **the inland bed** (`monte`: fronds in gusts and a cicada): by the share of growth (scrub, mangrove, hammock, casuarina) in the 7 × 7 tiles around the player, full at 30 %; at night it drops to 0.45 of that (the night loop already has the crickets).
  - **the lagoon** (`laguna`: two frogs over still water): by the distance to the nearest brackish tile, full within 1.5 tiles, silent at 7.
- **A panned loop.** `AudioManager.set_loop_pan(id, pan)` puts a loop on its own side bus (`Lado_<id>`, with one panner, sending to the loop's bank bus) and turns it. The surf is the only user.
- **Three generated loops**, made by `tools/audio/sfx.py` from `tools/audio/sounds.json`.
- **Numbers and terrain lists are data**: `game/resources/monte_tuning.tres`.
- **On a crossing, dead or gone: silence** from all three; `RunSounds`' sea loop is the sea there. The existing sea, wind and night loops are not changed.
- **Sound only.** It reads the terrain and the player's tile and writes nothing.

## Solo

Everything is one peer reading the ground under its own player: a solo player offline hears the same (`test_monte_ambience.gd`, exactly 1 player). No rule needs a teammate.

## Calls made without the owner (review after playing)

1. **Left and right only.** Stereo cannot say north from south; the surf's level does that part (walk and listen whether it grows).
2. **The surf has its own side bus, not the one patrol-sounds added.** That bus has one panner that every placed footstep turns; a bed sharing it would jump to the side of each step. The new bus is built the same way.
3. **The steady sea loop stays under the surf** at its island level (0.55 of -10.8 dB). If it masks the direction, lower `sea_island` in the bank.
4. **The lagoon and the inland bed are not panned.**
5. **The whole pull, not the nearest tile, sets the side**: the nearest tile flips from side to side on a narrow sandbar.
