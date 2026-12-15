# Proposal: el-temblor

## Why

A shark's 25 or the tiger's 60 lands with a flash on the screen edge and a red slice on the bar, the same feel as a crab's pinch, only bigger. Don't Starve Together shakes the camera on big impacts, so a hit that matters is felt before it is read. The owner asked for DST's animation patterns.

## What Changes

- `ScreenShake` (on every player, acting only on this peer's own camera): a health drop of 12 or more in one frame adds shake (full at 50); the camera's offset jitters up to 4 px with the square of the shake, which settles at 2 per second.
- "Reducir destellos" turns it off, like the other flashes and shakes.
- Drawing only: the camera moves, never the body.

## Solo

`test_el_temblor.gd` has exactly one player, offline.

## Calls made without the owner

1. Only on big hits to yourself, not on your own swings or other players' hits: a shake on every swing is noise.
2. 12 as the floor: the barracuda's 4 and a crab's pinch do not shake; a shark's strike does.
