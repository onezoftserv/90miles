# Proposal

## Why

The last items of the 2026-12-22 art review:

- **The sperm whale is a dark pipe with a heart over it.** It is the one thing on the Strait that means no harm, it comes 5 times in 100 and lifts everybody's Ánimo, and it is smaller than the raft.
- **The fog is a round window with rings on its rim.** It looks like a lens and not like weather.
- **The rain pools are three thumbprints.** They are what the rocky key has for water, and are easy to walk past.

## What Changes

- The whale is 67 px long where the raft is 48: a square head with old scars, a hump, wrinkled hide, a blow that leaves the front of its head at a slant and drifts off, and a dive that puts the head under first and the flukes last. It keeps its station 3.5 tiles off the raft's side, not 2, so no part of it lies over the deck.
- The fog comes in banks. Its edge is tongues of grey that drift over the ground; past what the player sees it is as thick as before, with the banks told apart by a little shade.
- The rain pools are six hollows across three and a half tiles, deep in the middle, with a worn lip.

## Capabilities

### Modified Capabilities

- `art-pass`: two requirements are added.
- `weather-daynight`: one requirement is added.

## Impact

`cachalote.png` and its frames, `pocetas.png`, `fog_overlay.gd` with a new `fog.gdshader`, one field on `CreatureData` (`station_off_tiles`, 2 for everyone else). The whale's effects on the raft and its riders are the same; how far each creature, patrol or player sees in fog is the same. Tests in `test_lo_que_quedaba.gd` (one offline player).
