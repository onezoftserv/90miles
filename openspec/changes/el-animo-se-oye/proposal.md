## Why

Two things the HUD and the island already show were silent: animals bolting before a threat (la desbandada), which is a warning and so matters most when the player is looking elsewhere, and Ánimo moving, which has no cue while Salud and Sed do.

## What Changes

- A flock taking off and a sand crab digging in are heard near them, from their side. A flock is one sound, not five.
- Ánimo lost at once, or sinking slowly into a lower tier, sounds a low sagging note. Ánimo won at once sounds two rising ones.
- Four generated one-shots: `wings_up`, `crab_scurry`, `morale_up`, `morale_down`.
- **Solo:** the same for one player, offline; the warning helps a lone player most, with nobody else to look out.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `audio`: ADDED "Scattering wildlife is heard" and "Ánimo is heard".

## Impact

`WildlifeCritter`/`WildlifeView` say when an animal bolts, `WorldSounds` places it; `MetersHud` sorts the Ánimo cue. Nothing on the simulation, nothing synced.
