# No crabs from a nest under the sea

## Why
Played as a beginner, alone, in Spanish and in English side by side (2026-12-23). On the last bar, after the last tide had taken all the sand, the HUD read "¡Ahí vienen los cangrejos!" ("Here come the crabs!") over open water, for as long as the warning lasts, with the crabs drawn on the sea. The night's raid asked for the hour and for a living player, and never for ground to come out of.

## What changes
- **A nest under water sends nothing out.** The night's raid waits until the nest stands dry again, and goes on from there.
- **A wave the sea reaches is over.** Raiders still gathered are gone with the warning; those already out are called home and dig in where they stand.
- Nothing changes while the tide finds the nest a dry cell: it moves there with its crabs, as before.

## Impact
- Specs: `creatures-ai` (one added).
- Code: `RaidDirector`. Nothing new is sent: the clients read the raiders, as before.
