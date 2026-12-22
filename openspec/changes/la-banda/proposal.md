## Why

Six bot runs were played with every sound written down (`tests/manual/sound_log.tscn`). Music was playing for half of each run, and nearly all of it was a handful of bars going round: the danger, patrol and boss stems last 4 seconds, the work radio 4.8, the night 8. One winning run heard the patrol stem about 55 times over, the radio about 63 times and the night figure about 45. They are played by square and triangle waves. Three themes served seven ways of ending a run: the baby's ending and the family's shared the ordinary landing's, and a run lost at sea had the one of being sent back.

The owner's tone for the whole game is "keep it a bit fun, like the cubans that laugh of their problems" (2026-12-22). A four-second loop of a low note is not that.

## What Changes

- A band: `tools/audio/band.py` synthesises 19 instruments and 26 pieces of percussion (tres, trumpet, muted trumpet, a trombone with a plunger, comparsa horn, clarinet, flute, violins, piano, marímbula, congas, bongó, timbales, bells, frying pans...). No recording is used.
- A score: `tools/audio/score/<piece>.json`, a piece a file, in notes, chords and the patterns each player knows by heart (tumbao, guajeo, martillo, cáscara, the comparsa...).
- Every tune is written again or anew, 25 seconds to a minute and a half long: the title, the danger (a street conga with frying pans), the patrol (a parade-ground march that a trombone does not take seriously), the boss (a mambo), the night, the Músico's three songs, the work radio, the contest, the wedding's party, and the two cards of the summary.
- Each ending has its own theme, seven in all, a run lost at sea included: a wake that ends as a conga.
- The danger, the patrol and the night each became a whole piece, so one of them plays at a time.
- The music ships as Ogg Vorbis in stereo; a lock file says which score each file was made from, and CI checks it with no synthesiser.

## Impact

- Specs: `audio`.
- Code: `tools/audio/` (`band.py`, `music.py`, `mix.py`, tests), `sound_bank.gd`, `sound_bank.tres`, `danger_music.gd` and its tuning. Nothing in the simulation changes.
- Size: 16 WAVs (9 MB) go, 20 Ogg files (12 MB) come.
