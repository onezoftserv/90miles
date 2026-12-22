# el-volumen design

## D1. Two numbers a sound

`peak` (unchanged): the loudest 50 ms window's RMS plus `volume_db`, matched to the tier's target within its tolerance. `held` (new): the loudest 0.4 s window's RMS, the window always 0.4 s long (silence past the end of a shorter file), stepped a quarter window at a time, plus `volume_db`. A prefix sum of squares keeps it standard-library Python and fast enough for the 29 s themes.

## D2. Ceilings

| tier | peak target | held ceiling |
| --- | --- | --- |
| alarm | -14 | -16 |
| cue | -18 | -20 |
| feedback | -20 | -23 |
| soft | -23 | -26 |

Chosen from the measured spread: the short hits and cries of each tier hold 4 to 8 dB under their peak, the long ones 0.5 to 2; the ceiling sits where the long ones stop standing out but still read as long sounds.

## D3. Apply

A sound out of its peak tolerance moves to the target first (as before); then, if what it holds at that level is above the ceiling, it comes down to the ceiling, rounded down to 0.5 dB. If that pushed its peak out of tolerance, `--check` would say so; none does.

## Reference games

- **Shattered Pixel Dungeon** (`SPD-classes/.../noosa/audio/Sample.java`, `Sample.play(id, volume, pitch)`): each call site passes its own volume (for example `Hero` hits at 1, strong hits at 0.75). Rejected: levels scattered over call sites are what a mix check cannot see; ours live in one bank.
- **Brogue CE**: no audio in the game itself. Nothing to borrow.
- **DCSS** (`crawl-ref/source/noise.h`, `noisy()`): loudness is a gameplay number (how far monsters hear), not a mix. Rejected for this change; our gameplay noise is `StepNoise` and stays apart from the mix.
- **Don't Starve Together** (wiki "Options" page: separate sound effects, ambience and music volume sliders): borrowed long ago as our three buses. Nothing new borrowed; the wiki says nothing on how its sounds are levelled.
