# Proposal

## Why

The 2026-12-22 review measured the sound a player should hear most, their own feet. *Pisadas* plays a step every stride, but at the level that says "no patrol hears this", 18 dB down: about -39 dBFS at its loudest under beds that sit at -25. Nobody can hear it. And it is one sample, sand, on rock, mud, planks and steel alike, so the new islands feel like the same beach underfoot.

## What Changes

- Steps on land play at the level of the gait: crouched soft, walking clear, running loudest, still under a stroke that the patrol sees.
- Six new steps: rock, brush, mud, wet reef, planks, steel. Sand keeps its own. The map is data in `patrol_cue_tuning.tres`.
- One foot, then the other: every second step is a little softer and lower.
- A stroke nobody hears (a dive, fog) comes up from -18 to -9 dB, so it can be heard too.

## Capabilities

### Modified Capabilities

- `guardacostas-stealth`: "Pisadas" changes; "Steps by ground" is added.

## Impact

`patrol_cues.gd`, `patrol_cue_tuning.gd` and its data, six generated sounds in the bank, the mix and the recipe. Sound only, on each peer for its own player: no RPC, no synced property, no change to what a patrol or a creature hears. Tests in `test_los_pasos.gd` (one offline player).
