## Why

Every run opens with three scores in eight seconds. The island's own tune begins, the patrol's march cuts it at its third second, and the tune then counts as heard. A landing says three things in one frame, two of them under a black screen, and the landing that wins says three more on top of one another. The march starts over from its first bar each time a boat comes near. And the guards' loudspeaker calls all clear over its own alarm, the wrong word at the one moment when it matters.

## What Changes

- **A landing says one thing at a time**: the vessel that lands, under the dark; the name of the new act, when it can be read; and then the level that the crossing gave. The libreta's page that the dark itself shows is read there, and no longer heard over the landing. The landing that wins has its own tune and nothing over it.
- **A calm tune is not begun just to be cut.** With a patrol boat about to come up, or about to come near on its lap, or still in port after a squall, the jukebox waits and begins as soon as the way is clear. A tune stopped in its first bars counts as not heard, so the island's own is still the first one.
- **The march and the conga go on where they were** for up to a minute. A boat that is back within seconds does not stop the march.
- **The conga eases** to half after a minute and a quarter with nothing near, and is whole again the moment something is.
- **The all-clear waits half a second**, and is not said while any boat hunts.
- **The cutter's loudhailer has three things to say** and no longer the same one five times running. These two takes are the only new sounds.

## Impact

- Specs: `audio`, and `ui-shell` for the name of the act.
- Code: `AlarmSounds`, `CornerSounds`, `RunSounds`, `GuardWord`, `DangerMusic`, `Vitrola`, their tunings, `PatrolForecast`, `EarClock` and `JourneyRow`; `AudioManager.step_loops` and one field of `SoundData` (`keeps_place_s`); `said` in the recipes of `tools/audio/sfx.py`. Nothing in the simulation, the saves or the network changes.
