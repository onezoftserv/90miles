## Why

Read in a run alone (seed 3609, 2026-12-23). When the norte closes the sky the player says "No sun, no water from the still". Half a minute later, under the same clouds, the heat goes on climbing and their body says "What a sun! It's cooking me alive", then sunstroke. Both are true of the game (the grey sky takes the sun from the still and the rack, and leaves the heat as it was), but nothing says so, and the two lines read like a fault.

## What Changes

- While the norte's clouds hide the sun, whoever gets hot says it is the glare: "Nublao, y me cocino igual: eso es el resol. Un techo, o al agua." / "Clouds, and I'm still cooking: the glare goes right through. A roof, or into the water."
- Three ways where there is shade, three where there is none, three at sea.
- The heat, the clouds, the still and every number stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "A palm is no roof", "Heat under a grey sky".

## Impact

- `game/scenes/ui/meter_voices.gd` (`_where_key`), `game/resources/dialogue/meter_voices.tres`.
- Tests: `test_el_resol_solo.gd` (one player, offline).
