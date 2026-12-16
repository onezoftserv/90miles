# Proposal: el-generador-suena

## Why

`el-apagon` built the resort's generator and left "the generator's hum and cough (the sound pass)" as its follow-up: a running generator is silent, so the hotel's light comes on and goes out with no sound, and a player cannot hear from the dark that the fuel is gone.

## What Changes

- **Two generated sounds.** `generator_hum` (a 2 s loop: a low 50 Hz square chug and its octave thumping 25 times a second, a sheet-metal rattle and exhaust) and `generator_cough` (a 1.4 s one-shot: three hoarse coughs, the last falling away), recipes in `tools/audio/sounds.json`, files in `game/assets/audio/`, credited, in `sound_bank.tres` and in the mix's cue tier.
- **A generator's sounds are data.** `GeneratorData` gains a "Sounds" group: `hum_id`, `cough_id` (empty: silent). The resort's shed names both; the buoy's lamp names none. The content check reports a sound not in the bank.
- **Heard on every peer.** `WorldSounds` reads each generator's state (which every peer already hears from the host): the hum while it runs, placed by distance and side like every placed sound; the cough each time it starts or stops running. Nothing new is synced.

## Solo and party

Every peer reads its own copy of the host's state, so the same for one player or four. Solo: the one player hears it catch, hum and die.

## Not changed

The generator's rules and numbers, the lighthouse's lamp (Caridad's), the patrol (it still never hears the generator: el-apagon's non-goal).
