# Design

## The references

- **Brogue CE** (`Recordings.c`, `loadSavedGame`): a saved game is a recording played again from its seed, and it stops when the random numbers no longer agree (`playbackOOS`). Borrowed: whether it is the same run is asked of the run itself, by its seed, not of the button. Rejected: playing it again; ours keeps what there is.
- **Shattered Pixel Dungeon** (`StartScene.java`, `GamesInProgress.java`): the title shows the kept run before it is opened. Ours does too (`la-pausa-larga`). Nothing new taken.
- **DCSS**: not consulted, because nothing here changes how a run is saved.
- **Don't Starve Together**: nothing in our notes (`docs/REFERENCE_DST.md`) on how a release is tried.

## Decisions

- **D1. Which run it is, by its seed.** `RunTrail` writes it in the log of every session. "It goes on" would also pass with a new run on the same first island.
- **D2. The X first, the button after.** A stranger closes with the X, so the run that is gone on with is one the X kept. The menu's own button comes after, on that same run.
- **D3. The pictures in a job of their own.** The machine that keeps them is Windows, and the one version of Pillow we allow by its hash is for GitHub's Linux. A job there takes the pictures and prints them. It may fail without making the Build red: whether the copy is good is what the other jobs say. Rejected: a second list of hashes for Windows.
- **D4. The friend stays in Spanish.** The first player chooses English and the friend chooses nothing, so one rehearsal sees both languages on one raft.

## What is not covered

- Sound, how smooth it runs and a browser's own warning still need a person's computer (docs/release/README.md).
