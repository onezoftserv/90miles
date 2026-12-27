## Why

Read in a run alone (seed 3609, 2026-12-23). When the norte closes the sky the player says "No sun, no water from the still". Under the same clouds the word beside the Calor bar, and beside Sed when it falls fast by day, goes on saying "al sol" / "sun". The sun still burns through those clouds, so the bars are right and the word is not. A sunstroke under them says "El sol me tumbó".

What the player says aloud when they get hot under a grey sky is written in "Keep characters fresh across runs" (`la-ultima-lectura`, `lo-que-acaba-de-pasar`), and is no part of this change.

## What Changes

- While the norte's clouds hide the sun, the word beside Sed and Calor is "resol" / "glare", the heat that comes through clouds.
- The two sunstroke lines that named the sun name the heat, which is true under any sky: "El calor me tumbó", "El calor me dio un cocotazo".
- The heat, the thirst, the clouds and every number stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "Why a meter moves", "The sun's word under a grey sky".

## Impact

- `game/scripts/ui/meter_why.gd`, `game/resources/hud_text.tres`, `game/resources/dialogue/meter_voices.tres`.
- Tests: `test_el_resol_solo.gd` (one player, offline).
