# Proposal: la-que-falta

## Why
Playing as two in real windows (2026-12-23), a plank lay on the raft's building site while the raft asked for wood. From beside it the button built, which did nothing, and the plank could only be taken from its very spot. The goal said wood was missing, and there it was.

## What Changes
- A site that waits for something the player has not got gives the press to the piece of it within reach.

## Impact
- Code: `interaction_picker.gd`, `build_site.gd`. Host and clients pick alike; no message changes.
- Alone it is the same. No difficulty number moves.
- `two_windows.gd`: stage command `where`, which only reads.
