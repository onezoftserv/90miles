## Why

In a midday squall, with the rain coming down and "Mojao" on the screen, the player went on getting hotter: Calor from 83 to 100 in the downpour, sunstroke on the beach of the shipwreck reef, and a voice telling them to get out of the sun. Thirst ran at its sun rate as well, and the sun could burn them. The weather's files already say that no sun gets through a squall, the fog or the hurricane; only the solar still read it.

## What Changes

- Under a weather that lets no sun through, nobody is in direct sun: Calor falls as in the shade, thirst runs at its resting rate, and the sun neither burns nor dries.
- The norte's grey sky stays as it was: it stops the still and the drying rack, not the meters.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `survival-meters`: direct sun needs a sky that lets the sun through.

## Impact

`meter_context.gd`, `player.gd` (one line each). The host alone moves the meters, so nothing new is sent.
