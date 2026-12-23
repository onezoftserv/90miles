## Why

The rehearsal of a release (`tools/build/stranger.py`, change `como-un-extrano`) opens the Windows zip as whoever has just downloaded it. Gone through again on 2026-12-23 with a candidate for v1, it left out two things:

- It closes the game in the middle of a run and sees, the day after, that the title offers to go on. It never presses that button, nor "Guardar y salir". The page, the guide and the ten answers all promise both.
- Its pictures are for a person to look at. The Claude that mends what they show could not see them: a cloud session cannot fetch what GitHub keeps with a run.

## What Changes

- **The day after goes on.** From the title, "Seguir el viaje" opens the run, and the log says that it is the same one. Then Esc, "Guardar y salir", and back on the title.
- **The texts are opened** in Notepad, LEAME.txt and GUIDE.txt, and a picture is kept of each.
- **The pictures go in a log too**, small, in a job of their own that never makes the Build red (`log_pictures.py`, from the Android workflow).
- **The keys are pressed on every pull request**, as the others are: `test_el_camino_del_ensayo.gd` saves the run, goes on with it and saves it again with the rehearsal's own keys, with exactly one player.
- **The credits in the zip fold** at the guide's width, and no copy names the test plugin it does not carry.

## Impact

- Specs: `build-verification` "A release is opened as a stranger would".
- Code: `tools/build/stranger.py`, `stranger_keys.json`, `.github/workflows/build.yml`, one test; `game/assets/CREDITS.md`, `tools/build/build.py`. The game does not change.
