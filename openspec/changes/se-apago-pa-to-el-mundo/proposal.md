## Why

The raft's tin stove burns down on the host, which looks twice a second whether anything about it changed and only then tells the others. Lighting it is told at once; going out was not. For up to half a second the friends' screens showed a flame on a stove that was cold, and what E offered there was what a lit one offers. The co-op check of a whole run took its two views in that half second (2026-12-27: `raft stove host false client true`, on all three clients) and failed.

## What Changes

- The stove that goes out is told in the same moment, as the one that is lit.

## Capabilities

### Modified Capabilities

- `escape-routes`: El fogón de lata.

## Impact

`game/scenes/structures/raft_stove.gd`, one test. No number moves, nothing new goes over the wire, and alone nothing changes.
