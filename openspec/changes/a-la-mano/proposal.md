## Why

A newcomer played island 1 twice, in English and in Spanish, reading nothing beforehand (2026-12-22). Both runs ended in thirst with the player standing beside a coconut palm that showed no prompt. The reach is 1 tile measured from centre to centre, so of the eight cells around a thing the four corners are always out of it, and the four sides are too as soon as the player stands a pixel off centre. On screen the figure touches the palm, the driftwood or the raft and the game says nothing.

## What Changes

- The interact reach goes from 1 tile to 1.5 tiles, centre to centre: every one of the eight cells around a thing reaches it, wherever in the cell the player stands along the way in.
- The same number serves everything that already asks the picker: the prompt, held presses (still 2 px of slack), handing over, curing a teammate, benches, sites, signs and the locker.
- The iguana's sight from behind grows with it (1.25 to 1.59 tiles), so by day it still notices a hand before the hand arrives and only its noon doze lets one in.

## Impact

- Specs: `player-movement` ("Interaction", new "The interact reach").
- Code: `interaction_picker.gd` (one number), `iguana.tres`.
